import Foundation
import Observation

@MainActor
@Observable
final class AppModel {
    private static let onboardingCompletedKey = "hasCompletedOnboarding"
    private static let onboardingDraftKey = "onboardingDraft"
    private let localDataStore = LocalDataStore()
    private let healthKitService = HealthKitService()
    private let supabaseBackendSyncService = SupabaseBackendSyncService()
    private let friendsSupabaseService = FriendsSupabaseService()

    var selectedTab: AppTab = .home
    var isQuickAddPresented = false
    var shouldOpenRunWorkoutFromLink = false
    var dailySummary = DailySummary.empty
    var meals: [Meal] = []
    var snapshot = FuelFitLocalSnapshot()
    var healthState = HealthKitDashboardState()
    var isHealthLoading = false
    var healthErrorMessage: String?
    var selectedDay = Date.now.startOfDay
    var hasCompletedOnboarding = UserDefaults.standard.bool(forKey: onboardingCompletedKey)
    var isSupabaseSyncing = false
    var supabaseSyncErrorMessage: String?
    var friendsErrorMessage: String?
    private var currentFriendUserID: UUID?

    init() {
        snapshot = localDataStore.load()
        recalculateToday()
        Task {
            await FoodSearchService.prefetchLandingSuggestions()
            await refreshSupabaseSnapshot()
            await refreshHealthKit()
            await flushPendingSupabaseSync()
        }
    }

    func handleDeepLink(_ url: URL) {
        guard url.scheme == "com.davidobi.fuelfit" else { return }
        if url.host == "run-workout" || url.path == "/run-workout" {
            selectedTab = .home
            shouldOpenRunWorkoutFromLink = true
        }
    }

    func saveOnboardingDraft(_ draft: OnboardingDraft) {
        guard let data = try? JSONEncoder().encode(draft) else { return }
        UserDefaults.standard.set(data, forKey: Self.onboardingDraftKey)
        snapshot.user = FuelFitUser(
            gender: draft.gender.localizedCaseInsensitiveContains("female") ? .female : .male,
            age: Self.age(from: draft.birthday),
            heightCM: draft.heightCentimetres,
            weightKG: draft.weightKilograms,
            goal: Self.weightGoal(from: draft.goal),
            pal: Self.pal(from: draft.activity)
        )
        persist()
    }

    func replaceImportedData(intakes: [IntakeRecord], activities: [UserActivityRecord], trackedDays: [TrackedDayRecord]) {
        snapshot.intakes = intakes
        snapshot.activities = activities
        snapshot.trackedDays = trackedDays
        queueSync(table: "logged_items", recordId: "bulk-import", operation: .update)
        queueSync(table: "user_activities", recordId: "bulk-import", operation: .update)
        queueSync(table: "tracked_days", recordId: "bulk-import", operation: .update)
        persist()
    }

    func updateCalculationSettings(kcalAdjustment: Double?, carbsPct: Double, proteinPct: Double, fatPct: Double) {
        snapshot.config.userKcalAdjustment = kcalAdjustment
        snapshot.config.userCarbGoalPct = carbsPct / 100
        snapshot.config.userProteinGoalPct = proteinPct / 100
        snapshot.config.userFatGoalPct = fatPct / 100
        queueSync(table: "config", recordId: "local", operation: .update)
        persist()
    }

    func updatePrivacy(sendAnonymousData: Bool) {
        snapshot.config.hasAcceptedSendAnonymousData = sendAnonymousData
        queueSync(table: "config", recordId: "local", operation: .update)
        persist()
    }

    func deleteAllTrackingData() {
        snapshot.intakes.removeAll()
        snapshot.activities.removeAll()
        snapshot.trackedDays.removeAll()
        snapshot.waterIntakes.removeAll()
        snapshot.runSessions.removeAll()
        snapshot.runPoints.removeAll()
        queueSync(table: "logged_items", recordId: "delete-all", operation: .delete)
        queueSync(table: "user_activities", recordId: "delete-all", operation: .delete)
        queueSync(table: "tracked_days", recordId: "delete-all", operation: .delete)
        queueSync(table: "water_intake", recordId: "delete-all", operation: .delete)
        queueSync(table: "run_sessions", recordId: "delete-all", operation: .delete)
        persist()
    }

    func completeOnboarding() {
        hasCompletedOnboarding = true
        UserDefaults.standard.set(true, forKey: Self.onboardingCompletedKey)
        queueSync(table: "user_daily_goals", recordId: "current", operation: .update)
        persist()
    }

    func logQuickMeal(type: IntakeType) {
        let meal: FuelFitMeal
        switch type {
        case .breakfast:
            meal = .quick(name: "Quick breakfast", calories: 350, protein: 18, carbs: 42, fat: 12)
        case .lunch:
            meal = .quick(name: "Quick lunch", calories: 550, protein: 32, carbs: 58, fat: 19)
        case .dinner:
            meal = .quick(name: "Quick dinner", calories: 620, protein: 38, carbs: 50, fat: 25)
        case .snack:
            meal = .quick(name: "Quick snack", calories: 180, protein: 8, carbs: 22, fat: 7)
        case .activity:
            logActivity(name: "Manual workout", duration: 30, burnedKcal: METCalc.totalBurnedKcal(user: snapshot.user, mets: 6, durationMinutes: 30), met: 6)
            return
        }
        let intake = IntakeRecord(id: UUID(), unit: meal.mealUnit ?? "g", amount: 100, type: type, meal: meal, dateTime: .now)
        snapshot.intakes.insert(intake, at: 0)
        queueSync(table: "logged_items", recordId: intake.id.uuidString, operation: .insert)
        persist()
    }

    func logMeal(_ meal: FuelFitMeal, type: IntakeType, amount: Double = 100, unit: String? = nil, date: Date = .now) {
        let intake = IntakeRecord(
            id: UUID(),
            unit: unit ?? meal.mealUnit ?? "g",
            amount: max(1, amount),
            type: type,
            meal: meal,
            dateTime: date
        )
        snapshot.intakes.insert(intake, at: 0)
        queueSync(table: "logged_items", recordId: intake.id.uuidString, operation: .insert)
        persist()
    }

    func updateIntake(_ intake: IntakeRecord) {
        guard let index = snapshot.intakes.firstIndex(where: { $0.id == intake.id }) else { return }
        snapshot.intakes[index] = intake
        queueSync(table: "logged_items", recordId: intake.id.uuidString, operation: .update)
        persist()
    }

    func copyIntake(_ intake: IntakeRecord, to day: Date = .now, type: IntakeType? = nil) {
        var copied = intake
        copied.id = UUID()
        copied.type = type ?? intake.type
        copied.dateTime = Calendar.current.date(
            bySettingHour: Calendar.current.component(.hour, from: Date.now),
            minute: Calendar.current.component(.minute, from: Date.now),
            second: 0,
            of: day.startOfDay
        ) ?? day.startOfDay
        snapshot.intakes.insert(copied, at: 0)
        queueSync(table: "logged_items", recordId: copied.id.uuidString, operation: .insert)
        persist()
    }

    func deleteIntake(_ id: UUID) {
        snapshot.intakes.removeAll { $0.id == id }
        queueSync(table: "logged_items", recordId: id.uuidString, operation: .delete)
        persist()
    }

    func logWater(millilitres: Double) {
        guard millilitres.isFinite, millilitres > 0 else { return }
        let record = WaterIntakeRecord(
            id: UUID(),
            userId: "local",
            amountFlOz: UnitCalc.mlToFlOz(millilitres),
            loggedAt: .now,
            loggedDate: selectedDay.startOfDay
        )
        snapshot.waterIntakes.insert(record, at: 0)
        queueSync(table: "water_intake", recordId: record.id.uuidString, operation: .insert)
        persist()
    }

    func deleteWater(_ id: UUID) {
        snapshot.waterIntakes.removeAll { $0.id == id }
        queueSync(table: "water_intake", recordId: id.uuidString, operation: .delete)
        persist()
    }

    func updateWater(_ record: WaterIntakeRecord) {
        guard let index = snapshot.waterIntakes.firstIndex(where: { $0.id == record.id }) else { return }
        snapshot.waterIntakes[index] = record
        queueSync(table: "water_intake", recordId: record.id.uuidString, operation: .update)
        persist()
    }

    func logActivity(name: String, duration: Double, burnedKcal: Double, met: Double, date: Date = .now) {
        let activity = UserActivityRecord(id: UUID(), duration: duration, burnedKcal: burnedKcal, date: date, name: name, met: met)
        snapshot.activities.insert(activity, at: 0)
        queueSync(table: "user_activities", recordId: activity.id.uuidString, operation: .insert)
        persist()
    }

    func flushPendingSupabaseSync() async {
        guard !isSupabaseSyncing, !snapshot.pendingSyncEvents.isEmpty else { return }
        isSupabaseSyncing = true
        supabaseSyncErrorMessage = nil
        defer { isSupabaseSyncing = false }

        do {
            let completed = try await supabaseBackendSyncService.push(snapshot: snapshot, events: snapshot.pendingSyncEvents)
            guard !completed.isEmpty else { return }
            let completedIDs = Set(completed.map(\.id))
            snapshot.pendingSyncEvents.removeAll { completedIDs.contains($0.id) }
            localDataStore.save(snapshot)
        } catch SupabaseBackendSyncError.notAuthenticated {
            // Offline-first by design: keep the queue until a session exists.
        } catch {
            supabaseSyncErrorMessage = error.localizedDescription
            DiagnosticsService.capture(error, context: "Flush pending Supabase sync")
        }
    }

    func refreshSupabaseSnapshot() async {
        guard !isSupabaseSyncing else { return }
        isSupabaseSyncing = true
        supabaseSyncErrorMessage = nil
        defer { isSupabaseSyncing = false }

        do {
            let remote = try await supabaseBackendSyncService.pull()
            merge(remote)
            persist(scheduleSync: false)
        } catch SupabaseBackendSyncError.notAuthenticated {
            // Signed-out users keep local-only behavior.
        } catch {
            supabaseSyncErrorMessage = error.localizedDescription
            DiagnosticsService.capture(error, context: "Pull Supabase snapshot")
        }
    }

    func deleteActivity(_ id: UUID) {
        snapshot.activities.removeAll { $0.id == id }
        queueSync(table: "user_activities", recordId: id.uuidString, operation: .delete)
        persist()
    }

    func updateActivity(_ activity: UserActivityRecord) {
        guard let index = snapshot.activities.firstIndex(where: { $0.id == activity.id }) else { return }
        snapshot.activities[index] = activity
        queueSync(table: "user_activities", recordId: activity.id.uuidString, operation: .update)
        persist()
    }

    func activities(matching query: String) -> [PhysicalActivity] {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return snapshot.physicalActivities }
        return snapshot.physicalActivities.filter {
            $0.name.localizedCaseInsensitiveContains(trimmed)
            || $0.category.localizedCaseInsensitiveContains(trimmed)
            || $0.description.localizedCaseInsensitiveContains(trimmed)
        }
    }

    func recentActivities() -> [PhysicalActivity] {
        let names = snapshot.activities.sorted { $0.date > $1.date }.map(\.name)
        return names.compactMap { name in
            snapshot.physicalActivities.first { $0.name == name }
        }
    }

    func logPhysicalActivity(_ activity: PhysicalActivity, durationMinutes: Double, date: Date = .now) {
        let burned = METCalc.totalBurnedKcal(user: snapshot.user, mets: activity.met, durationMinutes: durationMinutes)
        logActivity(name: activity.name, duration: durationMinutes, burnedKcal: burned, met: activity.met, date: date)
    }

    func logWorkoutSummary(type: String, calories: Int, durationMinutes: Int, date: Date = .now) async {
        logActivity(name: type, duration: Double(durationMinutes), burnedKcal: Double(calories), met: 0, date: date)
        await writeWorkoutToHealth(type: type, calories: calories, durationMinutes: durationMinutes, end: date)
    }

    func saveRunSession(_ session: RunSessionRecord, points: [RunPointRecord]) {
        snapshot.runSessions.removeAll { $0.id == session.id }
        snapshot.runSessions.insert(session, at: 0)
        snapshot.runPoints.removeAll { $0.runId == session.id }
        snapshot.runPoints.append(contentsOf: points)
        queueSync(table: "run_sessions", recordId: session.id.uuidString, operation: .update)
        points.forEach { queueSync(table: "run_points", recordId: $0.id.uuidString, operation: .insert) }
        persist()
    }

    func writeWorkoutToHealth(type: String, calories: Int, durationMinutes: Int, end: Date = .now) async {
        do {
            try await healthKitService.writeWorkout(
                title: type,
                calories: calories,
                duration: TimeInterval(durationMinutes * 60),
                end: end
            )
        } catch {
            healthErrorMessage = error.localizedDescription
        }
    }

    func searchBackendFriends(_ query: String) async -> [FriendProfile] {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return [] }
        friendsErrorMessage = nil
        do {
            if currentFriendUserID == nil {
                currentFriendUserID = await friendsSupabaseService.authenticatedUserID()
            }
            let remote = try await friendsSupabaseService.searchUsers(query: trimmed)
            let results = remote.filter { $0.id != currentFriendUserID }
            snapshot.friendProfiles = mergeByID(local: snapshot.friendProfiles, remote: results)
            persist()
            return results
        } catch {
            friendsErrorMessage = error.localizedDescription
            DiagnosticsService.capture(error, context: "Search Supabase friend profiles")
            return []
        }
    }

    func acceptedFriends() -> [FriendProfile] {
        let acceptedIDs = Set(
            snapshot.friends
                .filter { $0.status == .accepted }
                .compactMap { otherUserID(in: $0) }
        )
        return snapshot.friendProfiles.filter { acceptedIDs.contains($0.id) }
    }

    func pendingFriendRequests() -> [FriendProfile] {
        let pendingIDs = Set(
            snapshot.friends
                .filter {
                    $0.status == .pending
                    && (currentFriendUserID == nil || $0.friendUserId == currentFriendUserID)
                }
                .compactMap { otherUserID(in: $0) }
        )
        return snapshot.friendProfiles.filter { pendingIDs.contains($0.id) }
    }

    func outgoingFriendRequests() -> [FriendProfile] {
        let pendingIDs = Set(
            snapshot.friends
                .filter {
                    $0.status == .pending
                    && (currentFriendUserID == nil || $0.userId == currentFriendUserID)
                }
                .compactMap { otherUserID(in: $0) }
        )
        return snapshot.friendProfiles.filter { pendingIDs.contains($0.id) }
    }

    func friendStatus(for profile: FriendProfile) -> FriendRelationship.Status? {
        snapshot.friends.first {
            $0.userId == profile.id || $0.friendUserId == profile.id
        }?.status
    }

    func sendFriendRequest(to profile: FriendProfile) {
        Task {
            friendsErrorMessage = nil
            do {
                let relationship = try await friendsSupabaseService.sendFriendRequest(to: profile.id.uuidString)
                snapshot.friends.insert(relationship, at: 0)
                snapshot.friendProfiles = mergeByID(local: snapshot.friendProfiles, remote: [profile])
                persist()
            } catch {
                friendsErrorMessage = error.localizedDescription
                DiagnosticsService.capture(error, context: "Send Supabase friend request")
            }
        }
    }

    func acceptFriendRequest(profile: FriendProfile) {
        guard let index = snapshot.friends.firstIndex(where: {
            $0.userId == profile.id || $0.friendUserId == profile.id
        }) else {
            sendFriendRequest(to: profile)
            return
        }
        snapshot.friends[index].status = .accepted
        Task { _ = await friendsSupabaseService.updateFriendStatus(friendId: snapshot.friends[index].id.uuidString, status: .accepted) }
        queueSync(table: "friends", recordId: snapshot.friends[index].id.uuidString, operation: .update)
        persist()
    }

    func rejectFriendRequest(profile: FriendProfile) {
        guard let index = snapshot.friends.firstIndex(where: {
            $0.userId == profile.id || $0.friendUserId == profile.id
        }) else { return }
        snapshot.friends[index].status = .rejected
        Task { _ = await friendsSupabaseService.updateFriendStatus(friendId: snapshot.friends[index].id.uuidString, status: .rejected) }
        queueSync(table: "friends", recordId: snapshot.friends[index].id.uuidString, operation: .update)
        persist()
    }

    func removeFriend(profile: FriendProfile) {
        let removed = snapshot.friends.filter {
            $0.userId == profile.id || $0.friendUserId == profile.id
        }
        snapshot.friends.removeAll {
            $0.userId == profile.id || $0.friendUserId == profile.id
        }
        removed.forEach { relationship in
            Task { _ = await friendsSupabaseService.removeFriend(friendId: relationship.id.uuidString) }
        }
        removed.forEach { queueSync(table: "friends", recordId: $0.id.uuidString, operation: .delete) }
        persist()
    }

    func saveCustomFood(_ meal: FuelFitMeal) {
        snapshot.customFoods.removeAll { $0.id == meal.id || $0.name == meal.name }
        snapshot.customFoods.insert(meal, at: 0)
        queueSync(table: "foods", recordId: meal.id.uuidString, operation: .insert)
        persist()
    }

    func saveMealCombination(_ meal: FuelFitMeal) {
        snapshot.savedMeals.removeAll { $0.id == meal.id || $0.name == meal.name }
        snapshot.savedMeals.insert(meal, at: 0)
        queueSync(table: "meals", recordId: meal.id.uuidString, operation: .insert)
        persist()
    }

    func toggleSavedFood(_ meal: FuelFitMeal) {
        if let index = snapshot.savedFoods.firstIndex(where: { $0.id == meal.id || $0.code == meal.code }) {
            snapshot.savedFoods.remove(at: index)
        } else {
            snapshot.savedFoods.insert(meal, at: 0)
        }
        queueSync(table: "saved_foods", recordId: meal.id.uuidString, operation: .update)
        persist()
    }

    func snapshotForDay(_ day: Date) -> DaySnapshot {
        let intakes = snapshot.intakes.filter { $0.dateTime.isSameDay(as: day) }
        let activities = snapshot.activities.filter { $0.date.isSameDay(as: day) }
        let water = snapshot.waterIntakes.filter { $0.loggedDate.isSameDay(as: day) }
        let tracked = trackedDay(for: day, intakes: intakes, activities: activities)
        return DaySnapshot(day: day.startOfDay, trackedDay: tracked, intakes: intakes, activities: activities, water: water)
    }

    func refreshHealthKit() async {
        isHealthLoading = true
        healthErrorMessage = nil
        healthState = await healthKitService.currentDashboardState()
        isHealthLoading = false
        recalculateToday()
    }

    func requestHealthKit() async {
        isHealthLoading = true
        healthErrorMessage = nil
        do {
            healthState = try await healthKitService.requestDashboardAuthorization()
        } catch {
            healthErrorMessage = error.localizedDescription
        }
        isHealthLoading = false
        recalculateToday()
    }

    func selectToday() {
        selectDay(.now)
    }

    func selectDay(_ day: Date) {
        selectedDay = day.startOfDay
        recalculateToday()
    }

    private func recalculateToday() {
        let intakes = snapshot.intakes.filter { $0.dateTime.isSameDay(as: selectedDay) }
        let activities = snapshot.activities.filter { $0.date.isSameDay(as: selectedDay) }
        let water = snapshot.waterIntakes.filter { $0.loggedDate.isSameDay(as: selectedDay) }
        let caloriesConsumed = intakes.reduce(0) { $0 + $1.totalKcal }
        let healthEnergy = selectedDay.isSameDay(as: .now) ? Double(healthState.activeEnergyKcal) : 0
        let caloriesBurned = activities.reduce(0) { $0 + $1.burnedKcal } + healthEnergy
        let calorieGoal = CalorieGoalCalc.totalKcalGoal(
            user: snapshot.user,
            totalKcalActivities: caloriesBurned,
            kcalUserAdjustment: snapshot.config.userKcalAdjustment
        )
        let carbsGoal = MacroCalc.carbsGoal(totalCalories: calorieGoal, userCarbsGoal: snapshot.config.userCarbGoalPct)
        let fatsGoal = MacroCalc.fatsGoal(totalCalories: calorieGoal, userFatsGoal: snapshot.config.userFatGoalPct)
        let proteinsGoal = MacroCalc.proteinsGoal(totalCalories: calorieGoal, userProteinsGoal: snapshot.config.userProteinGoalPct)

        let tracked = TrackedDayRecord(
            day: selectedDay,
            calorieGoal: calorieGoal,
            caloriesTracked: caloriesConsumed,
            carbsGoal: carbsGoal,
            carbsTracked: intakes.reduce(0) { $0 + $1.totalCarbsGram },
            fatGoal: fatsGoal,
            fatTracked: intakes.reduce(0) { $0 + $1.totalFatsGram },
            proteinGoal: proteinsGoal,
            proteinTracked: intakes.reduce(0) { $0 + $1.totalProteinsGram }
        )
        upsertTrackedDay(tracked, queueSyncEvent: false)

        dailySummary = DailySummary(
            caloriesConsumed: Int(caloriesConsumed.rounded()),
            caloriesBurned: Int(caloriesBurned.rounded()),
            calorieGoal: Int(calorieGoal.rounded()),
            proteinGrams: Int((tracked.proteinTracked ?? 0).rounded()),
            proteinGoal: Int(proteinsGoal.rounded()),
            carbsGrams: Int((tracked.carbsTracked ?? 0).rounded()),
            carbsGoal: Int(carbsGoal.rounded()),
            fatGrams: Int((tracked.fatTracked ?? 0).rounded()),
            fatGoal: Int(fatsGoal.rounded()),
            waterMilliliters: Int(water.reduce(0) { $0 + $1.amountMl }.rounded()),
            waterGoal: snapshot.config.usesImperialUnits ? 2366 : 2500,
            sugarGrams: Int(intakes.reduce(0) { $0 + (($1.meal.nutriments.sugars100 ?? 0) / 100 * $1.amount) }.rounded()),
            fiberGrams: Int(intakes.reduce(0) { $0 + (($1.meal.nutriments.fiber100 ?? 0) / 100 * $1.amount) }.rounded()),
            healthScore: healthScore(for: intakes),
            streakDays: streakDays(),
            healthSteps: healthState.authorization == .configured ? healthState.steps : nil,
            activeEnergy: healthState.authorization == .configured ? healthState.activeEnergyKcal : nil,
            heartRate: healthState.authorization == .configured ? healthState.latestHeartRate : nil,
            hasHealthPermission: healthState.authorization == .configured,
            shouldShowHealthConnectionCard: healthState.shouldShowConnectionCard
        )
        meals = intakes.sorted { $0.dateTime > $1.dateTime }.map(Meal.init)
    }

    private func trackedDay(for day: Date, intakes: [IntakeRecord], activities: [UserActivityRecord]) -> TrackedDayRecord {
        let caloriesConsumed = intakes.reduce(0) { $0 + $1.totalKcal }
        let healthEnergy = day.isSameDay(as: .now) ? Double(healthState.activeEnergyKcal) : 0
        let caloriesBurned = activities.reduce(0) { $0 + $1.burnedKcal } + healthEnergy
        let calorieGoal = CalorieGoalCalc.totalKcalGoal(
            user: snapshot.user,
            totalKcalActivities: caloriesBurned,
            kcalUserAdjustment: snapshot.config.userKcalAdjustment
        )
        let carbsGoal = MacroCalc.carbsGoal(totalCalories: calorieGoal, userCarbsGoal: snapshot.config.userCarbGoalPct)
        let fatsGoal = MacroCalc.fatsGoal(totalCalories: calorieGoal, userFatsGoal: snapshot.config.userFatGoalPct)
        let proteinsGoal = MacroCalc.proteinsGoal(totalCalories: calorieGoal, userProteinsGoal: snapshot.config.userProteinGoalPct)

        return TrackedDayRecord(
            day: day.startOfDay,
            calorieGoal: calorieGoal,
            caloriesTracked: caloriesConsumed,
            carbsGoal: carbsGoal,
            carbsTracked: intakes.reduce(0) { $0 + $1.totalCarbsGram },
            fatGoal: fatsGoal,
            fatTracked: intakes.reduce(0) { $0 + $1.totalFatsGram },
            proteinGoal: proteinsGoal,
            proteinTracked: intakes.reduce(0) { $0 + $1.totalProteinsGram }
        )
    }

    private func persist(scheduleSync: Bool = true) {
        recalculateToday()
        if scheduleSync {
            queueDailyGoalsIfNeeded()
        }
        localDataStore.save(snapshot)
        if scheduleSync {
            Task { await flushPendingSupabaseSync() }
        }
    }

    private func upsertTrackedDay(_ tracked: TrackedDayRecord, queueSyncEvent: Bool) {
        snapshot.trackedDays.removeAll { $0.day.isSameDay(as: tracked.day) }
        snapshot.trackedDays.append(tracked)
        if queueSyncEvent {
            queueSync(table: "tracked_days", recordId: tracked.day.startOfDay.ISO8601Format(), operation: .update)
        }
    }

    private func queueSync(table: String, recordId: String, operation: LocalSyncEvent.Operation) {
        snapshot.pendingSyncEvents.append(LocalSyncEvent(table: table, recordId: recordId, operation: operation))
    }

    private func queueDailyGoalsIfNeeded() {
        let hasPending = snapshot.pendingSyncEvents.contains {
            ($0.table == "user_daily_goals" || $0.table == "tracked_days") && $0.recordId == "current"
        }
        guard !hasPending else { return }
        snapshot.pendingSyncEvents.append(LocalSyncEvent(table: "user_daily_goals", recordId: "current", operation: .update))
    }

    private func merge(_ remote: SupabaseRemoteSnapshot) {
        if let currentUserID = remote.currentUserID {
            currentFriendUserID = currentUserID
        }
        snapshot.intakes = mergeByID(local: snapshot.intakes, remote: remote.intakes)
        snapshot.activities = mergeByID(local: snapshot.activities, remote: remote.activities)
        snapshot.waterIntakes = mergeByID(local: snapshot.waterIntakes, remote: remote.waterIntakes)
        snapshot.friends = mergeByID(local: snapshot.friends, remote: remote.friends)
        if !remote.friendProfiles.isEmpty {
            snapshot.friendProfiles = mergeByID(local: snapshot.friendProfiles, remote: remote.friendProfiles)
        }
        if !remote.trackedDays.isEmpty {
            snapshot.trackedDays = mergeTrackedDays(local: snapshot.trackedDays, remote: remote.trackedDays)
        }
    }

    private func otherUserID(in relationship: FriendRelationship) -> UUID? {
        guard let currentFriendUserID else {
            return relationship.friendUserId
        }
        if relationship.userId == currentFriendUserID {
            return relationship.friendUserId
        }
        if relationship.friendUserId == currentFriendUserID {
            return relationship.userId
        }
        return nil
    }

    private func mergeByID<T: Identifiable & Hashable>(local: [T], remote: [T]) -> [T] where T.ID: Hashable {
        var merged: [T.ID: T] = Dictionary(uniqueKeysWithValues: remote.map { ($0.id, $0) })
        for item in local {
            merged[item.id] = item
        }
        return Array(merged.values)
    }

    private func mergeTrackedDays(local: [TrackedDayRecord], remote: [TrackedDayRecord]) -> [TrackedDayRecord] {
        var merged: [Date: TrackedDayRecord] = Dictionary(uniqueKeysWithValues: remote.map { ($0.day.startOfDay, $0) })
        for item in local {
            merged[item.day.startOfDay] = item
        }
        return Array(merged.values)
    }

    private func streakDays() -> Int {
        var count = 0
        var day = Date.now.startOfDay
        while snapshot.trackedDays.contains(where: { $0.day.isSameDay(as: day) && $0.isInsideFlutterGoalRange }) {
            count += 1
            guard let previous = Calendar.current.date(byAdding: .day, value: -1, to: day) else { break }
            day = previous
        }
        return count
    }

    private func healthScore(for intakes: [IntakeRecord]) -> Int {
        guard !intakes.isEmpty else { return 0 }
        let totalCalories = intakes.reduce(0) { $0 + $1.totalKcal }
        guard totalCalories > 0 else { return 0 }
        let fiber = intakes.reduce(0) { $0 + (($1.meal.nutriments.fiber100 ?? 0) / 100 * $1.amount) }
        let sugar = intakes.reduce(0) { $0 + (($1.meal.nutriments.sugars100 ?? 0) / 100 * $1.amount) }
        let saturatedFat = intakes.reduce(0) { $0 + (($1.meal.nutriments.saturatedFat100 ?? 0) / 100 * $1.amount) }
        let base = 70 + min(20, fiber * 2) - min(25, sugar / 2) - min(15, saturatedFat)
        return Int(max(0, min(100, base)).rounded())
    }

    private static func age(from birthday: Date) -> Double {
        Double(Calendar.current.dateComponents([.year], from: birthday, to: .now).year ?? 30)
    }

    private static func weightGoal(from value: String) -> FuelFitWeightGoal {
        if value.localizedCaseInsensitiveContains("lose") { return .loseWeight }
        if value.localizedCaseInsensitiveContains("gain") { return .gainWeight }
        return .maintainWeight
    }

    private static func pal(from value: String) -> FuelFitPAL {
        if value.localizedCaseInsensitiveContains("very") { return .veryActive }
        if value.localizedCaseInsensitiveContains("sedentary") { return .sedentary }
        if value.localizedCaseInsensitiveContains("low") { return .lowActive }
        return .active
    }
}

struct DaySnapshot: Hashable {
    var day: Date
    var trackedDay: TrackedDayRecord
    var intakes: [IntakeRecord]
    var activities: [UserActivityRecord]
    var water: [WaterIntakeRecord]
}

struct OnboardingDraft: Codable {
    let gender: String
    let birthday: Date
    let usesMetric: Bool
    let heightCentimetres: Double
    let weightKilograms: Double
    let workouts: String
    let activity: String
    let goal: String
    let targetWeight: Int?
    let pace: String?
    let acceptsDataCollection: Bool
}

enum AppTab: Hashable {
    case home
    case diary
    case progress
    case profile
}

private extension Meal {
    init(_ intake: IntakeRecord) {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        id = UUID()
        name = intake.meal.name ?? "Logged item"
        mealType = intake.type.title
        calories = Int(intake.totalKcal.rounded())
        time = formatter.string(from: intake.dateTime)
        symbol = intake.type.symbol
        sourceIntakeID = intake.id
    }
}

private extension IntakeType {
    var title: String {
        switch self {
        case .breakfast: return "Breakfast"
        case .lunch: return "Lunch"
        case .dinner: return "Dinner"
        case .snack: return "Snack"
        case .activity: return "Activity"
        }
    }

    var symbol: String {
        switch self {
        case .breakfast: return "sunrise"
        case .lunch: return "sun.max"
        case .dinner: return "moon.stars"
        case .snack: return "leaf"
        case .activity: return "figure.run"
        }
    }
}
