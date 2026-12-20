import Foundation
import Supabase

struct SupabaseRemoteSnapshot: Sendable {
    var currentUserID: UUID?
    var intakes: [IntakeRecord] = []
    var activities: [UserActivityRecord] = []
    var trackedDays: [TrackedDayRecord] = []
    var waterIntakes: [WaterIntakeRecord] = []
    var friends: [FriendRelationship] = []
    var friendProfiles: [FriendProfile] = []
}

enum SupabaseBackendSyncError: Error {
    case notConfigured
    case notAuthenticated
    case badResponse(Int, String)
}

actor SupabaseBackendSyncService {
    private let client: SupabaseClient?
    private let configuration: AppConfiguration?
    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()

    init(service: SupabaseService = .shared, configuration: AppConfiguration? = try? AppConfiguration()) {
        self.client = service.client
        self.configuration = configuration
        encoder.dateEncodingStrategy = .iso8601
        decoder.dateDecodingStrategy = .custom(Self.decodeFlexibleDate)
    }

    func push(snapshot: FuelFitLocalSnapshot, events: [LocalSyncEvent]) async throws -> [LocalSyncEvent] {
        guard !events.isEmpty else { return [] }
        let context = try await context()
        var completed: [LocalSyncEvent] = []

        for event in events.sorted(by: { $0.createdAt < $1.createdAt }) {
            do {
                try await push(event: event, snapshot: snapshot, context: context)
                completed.append(event)
            } catch {
                DiagnosticsService.capture(error, context: "Supabase sync \(event.table).\(event.operation.rawValue)")
                break
            }
        }

        return completed
    }

    func pull() async throws -> SupabaseRemoteSnapshot {
        let context = try await context()
        async let loggedItems = requestArray(LoggedItemDTO.self, table: "logged_items", query: [
            URLQueryItem(name: "select", value: "*"),
            URLQueryItem(name: "user_id", value: "eq.\(context.userId)"),
            URLQueryItem(name: "order", value: "logged_at.desc")
        ], context: context)
        async let water = requestArray(WaterIntakeDTO.self, table: "water_intake", query: [
            URLQueryItem(name: "select", value: "*"),
            URLQueryItem(name: "user_id", value: "eq.\(context.userId)"),
            URLQueryItem(name: "order", value: "logged_at.desc")
        ], context: context)
        async let goals = requestArray(UserDailyGoalsDTO.self, table: "user_daily_goals", query: [
            URLQueryItem(name: "select", value: "*"),
            URLQueryItem(name: "user_id", value: "eq.\(context.userId)"),
            URLQueryItem(name: "limit", value: "1")
        ], context: context)
        async let friends = requestArray(FriendRelationshipDTO.self, table: "friends", query: [
            URLQueryItem(name: "select", value: "*"),
            URLQueryItem(name: "or", value: "(user_id.eq.\(context.userId),friend_user_id.eq.\(context.userId))")
        ], context: context)
        async let profiles = requestArray(UserProfileDTO.self, table: "user_profiles", query: [
            URLQueryItem(name: "select", value: "*"),
            URLQueryItem(name: "limit", value: "100")
        ], context: context)

        let itemDTOs = try await loggedItems
        let waterDTOs = try await water
        let goalDTOs = try await goals
        let friendDTOs = try await friends
        let profileDTOs = try await profiles
        var remote = SupabaseRemoteSnapshot()
        remote.currentUserID = UUID(uuidString: context.userId)
        remote.intakes = itemDTOs.compactMap(\.toIntakeRecord)
        remote.activities = itemDTOs.compactMap(\.toActivityRecord)
        remote.waterIntakes = waterDTOs.map(\.toWaterIntakeRecord)
        remote.trackedDays = goalDTOs.map(\.toTrackedDayRecord)
        remote.friends = friendDTOs.compactMap(\.toFriendRelationship)
        remote.friendProfiles = profileDTOs.map(\.toFriendProfile)
        return remote
    }

    func upsertUserProfile(firstName: String?, lastName: String?, username: String?, avatarURL: String?) async throws {
        let context = try await context()
        try await upsert(
            UserProfileUpsertDTO(
                id: context.userId,
                firstName: firstName,
                lastName: lastName,
                username: username,
                avatarUrl: avatarURL
            ),
            table: "user_profiles",
            onConflict: "id",
            context: context
        )
    }

    private func push(event: LocalSyncEvent, snapshot: FuelFitLocalSnapshot, context: SupabaseRESTContext) async throws {
        switch (event.table, event.operation) {
        case ("logged_items", .insert), ("logged_items", .update):
            if event.recordId == "bulk-import" {
                try await delete(table: "logged_items", filters: [URLQueryItem(name: "user_id", value: "eq.\(context.userId)")], context: context)
                for intake in snapshot.intakes {
                    try await upsert(LoggedItemDTO(intake: intake, userId: context.userId), table: "logged_items", onConflict: "id", context: context)
                }
                for activity in snapshot.activities {
                    try await upsert(LoggedItemDTO(activity: activity, userId: context.userId), table: "logged_items", onConflict: "id", context: context)
                }
            } else if let intake = snapshot.intakes.first(where: { $0.id.uuidString == event.recordId }) {
                try await upsert(LoggedItemDTO(intake: intake, userId: context.userId), table: "logged_items", onConflict: "id", context: context)
            } else if let activity = snapshot.activities.first(where: { $0.id.uuidString == event.recordId }) {
                try await upsert(LoggedItemDTO(activity: activity, userId: context.userId), table: "logged_items", onConflict: "id", context: context)
            }
        case ("logged_items", .delete):
            if event.recordId == "delete-all" {
                try await delete(table: "logged_items", filters: [URLQueryItem(name: "user_id", value: "eq.\(context.userId)")], context: context)
            } else {
                try await delete(table: "logged_items", filters: [URLQueryItem(name: "id", value: "eq.\(event.recordId)"), URLQueryItem(name: "user_id", value: "eq.\(context.userId)")], context: context)
            }

        case ("user_activities", .insert), ("user_activities", .update):
            if event.recordId == "bulk-import" {
                try await delete(table: "logged_items", filters: [URLQueryItem(name: "user_id", value: "eq.\(context.userId)"), URLQueryItem(name: "item_type", value: "eq.workout")], context: context)
                for activity in snapshot.activities {
                    try await upsert(LoggedItemDTO(activity: activity, userId: context.userId), table: "logged_items", onConflict: "id", context: context)
                }
            } else if let activity = snapshot.activities.first(where: { $0.id.uuidString == event.recordId }) {
                try await upsert(LoggedItemDTO(activity: activity, userId: context.userId), table: "logged_items", onConflict: "id", context: context)
            }
        case ("user_activities", .delete):
            if event.recordId == "delete-all" {
                try await delete(table: "logged_items", filters: [URLQueryItem(name: "user_id", value: "eq.\(context.userId)"), URLQueryItem(name: "item_type", value: "eq.workout")], context: context)
            } else {
                try await delete(table: "logged_items", filters: [URLQueryItem(name: "id", value: "eq.\(event.recordId)"), URLQueryItem(name: "user_id", value: "eq.\(context.userId)")], context: context)
            }

        case ("tracked_days", .insert), ("tracked_days", .update), ("user_daily_goals", .insert), ("user_daily_goals", .update):
            let today = snapshot.trackedDays.sorted { $0.day > $1.day }.first ?? currentTrackedDay(from: snapshot)
            try await upsert(UserDailyGoalsDTO(tracked: today, userId: context.userId), table: "user_daily_goals", onConflict: "user_id", context: context)

        case ("water_intake", .insert), ("water_intake", .update):
            if let water = snapshot.waterIntakes.first(where: { $0.id.uuidString == event.recordId }) {
                try await upsert(WaterIntakeDTO(record: water, userId: context.userId), table: "water_intake", onConflict: "id", context: context)
            }
        case ("water_intake", .delete):
            if event.recordId == "delete-all" {
                try await delete(table: "water_intake", filters: [URLQueryItem(name: "user_id", value: "eq.\(context.userId)")], context: context)
            } else {
                try await delete(table: "water_intake", filters: [URLQueryItem(name: "id", value: "eq.\(event.recordId)"), URLQueryItem(name: "user_id", value: "eq.\(context.userId)")], context: context)
            }

        case ("run_sessions", .insert), ("run_sessions", .update):
            if let session = snapshot.runSessions.first(where: { $0.id.uuidString == event.recordId }) {
                try await upsert(RunSessionDTO(session: session, userId: context.userId), table: "run_sessions", onConflict: "run_id", context: context)
            }
        case ("run_sessions", .delete):
            if event.recordId == "delete-all" {
                try await delete(table: "run_sessions", filters: [URLQueryItem(name: "user_id", value: "eq.\(context.userId)")], context: context)
                try await delete(table: "run_points", filters: [URLQueryItem(name: "user_id", value: "eq.\(context.userId)")], context: context)
            } else {
                try await delete(table: "run_sessions", filters: [URLQueryItem(name: "run_id", value: "eq.\(event.recordId)"), URLQueryItem(name: "user_id", value: "eq.\(context.userId)")], context: context)
            }

        case ("run_points", .insert), ("run_points", .update):
            if let point = snapshot.runPoints.first(where: { $0.id.uuidString == event.recordId }) {
                try await upsert(RunPointDTO(point: point, userId: context.userId), table: "run_points", onConflict: "id", context: context)
            }
        case ("run_points", .delete):
            try await delete(table: "run_points", filters: [URLQueryItem(name: "id", value: "eq.\(event.recordId)"), URLQueryItem(name: "user_id", value: "eq.\(context.userId)")], context: context)

        case ("friends", .insert), ("friends", .update):
            if let friend = snapshot.friends.first(where: { $0.id.uuidString == event.recordId }) {
                try await upsert(FriendRelationshipDTO(relationship: friend, userId: context.userId), table: "friends", onConflict: "id", context: context)
            }
        case ("friends", .delete):
            try await delete(table: "friends", filters: [URLQueryItem(name: "id", value: "eq.\(event.recordId)")], context: context)

        default:
            break
        }
    }

    private func requestArray<T: Decodable>(_ type: T.Type, table: String, query: [URLQueryItem], context: SupabaseRESTContext) async throws -> [T] {
        let request = try request(table: table, method: "GET", query: query, context: context)
        let data = try await data(for: request)
        return try decoder.decode([T].self, from: data)
    }

    private func upsert<T: Encodable>(_ value: T, table: String, onConflict: String, context: SupabaseRESTContext) async throws {
        let body = try encoder.encode(value)
        let request = try request(
            table: table,
            method: "POST",
            query: [URLQueryItem(name: "on_conflict", value: onConflict)],
            body: body,
            prefer: "resolution=merge-duplicates,return=minimal",
            context: context
        )
        _ = try await data(for: request)
    }

    private func delete(table: String, filters: [URLQueryItem], context: SupabaseRESTContext) async throws {
        let request = try request(table: table, method: "DELETE", query: filters, prefer: "return=minimal", context: context)
        _ = try await data(for: request)
    }

    private func request(table: String, method: String, query: [URLQueryItem] = [], body: Data? = nil, prefer: String? = nil, context: SupabaseRESTContext) throws -> URLRequest {
        guard let configuration else { throw SupabaseBackendSyncError.notConfigured }
        var components = URLComponents(url: configuration.supabaseURL.appending(path: "rest/v1/\(table)"), resolvingAgainstBaseURL: false)
        components?.queryItems = query.isEmpty ? nil : query
        guard let url = components?.url else { throw SupabaseBackendSyncError.notConfigured }
        var request = URLRequest(url: url)
        request.httpMethod = method
        request.httpBody = body
        request.timeoutInterval = 15
        request.setValue(configuration.supabaseKey, forHTTPHeaderField: "apikey")
        request.setValue("Bearer \(context.accessToken)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        if let prefer {
            request.setValue(prefer, forHTTPHeaderField: "Prefer")
        }
        return request
    }

    private func data(for request: URLRequest) async throws -> Data {
        let (data, response) = try await URLSession.shared.data(for: request)
        guard let status = (response as? HTTPURLResponse)?.statusCode, (200..<300).contains(status) else {
            let status = (response as? HTTPURLResponse)?.statusCode ?? -1
            throw SupabaseBackendSyncError.badResponse(status, String(data: data, encoding: .utf8) ?? "")
        }
        return data
    }

    private func context() async throws -> SupabaseRESTContext {
        guard let client else { throw SupabaseBackendSyncError.notConfigured }
        guard let session = try? await client.auth.session else {
            throw SupabaseBackendSyncError.notAuthenticated
        }
        return SupabaseRESTContext(userId: session.user.id.uuidString, accessToken: session.accessToken)
    }

    private func currentTrackedDay(from snapshot: FuelFitLocalSnapshot) -> TrackedDayRecord {
        let calorieGoal = CalorieGoalCalc.totalKcalGoal(user: snapshot.user, totalKcalActivities: 0, kcalUserAdjustment: snapshot.config.userKcalAdjustment)
        return TrackedDayRecord(
            day: .now,
            calorieGoal: calorieGoal,
            caloriesTracked: 0,
            carbsGoal: MacroCalc.carbsGoal(totalCalories: calorieGoal, userCarbsGoal: snapshot.config.userCarbGoalPct),
            carbsTracked: 0,
            fatGoal: MacroCalc.fatsGoal(totalCalories: calorieGoal, userFatsGoal: snapshot.config.userFatGoalPct),
            fatTracked: 0,
            proteinGoal: MacroCalc.proteinsGoal(totalCalories: calorieGoal, userProteinsGoal: snapshot.config.userProteinGoalPct),
            proteinTracked: 0
        )
    }

    private static func decodeFlexibleDate(_ decoder: Decoder) throws -> Date {
        let container = try decoder.singleValueContainer()
        let value = try container.decode(String.self)
        if let date = ISO8601DateFormatter().date(from: value) {
            return date
        }
        let formatter = DateFormatter()
        formatter.calendar = Calendar(identifier: .gregorian)
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyy-MM-dd"
        if let date = formatter.date(from: value) {
            return date
        }
        throw DecodingError.dataCorruptedError(in: container, debugDescription: "Invalid date \(value)")
    }
}

private struct SupabaseRESTContext {
    let userId: String
    let accessToken: String
}

private struct UserProfileUpsertDTO: Encodable {
    let id: String
    let firstName: String?
    let lastName: String?
    let username: String?
    let avatarUrl: String?

    enum CodingKeys: String, CodingKey {
        case id
        case firstName = "first_name"
        case lastName = "last_name"
        case username
        case avatarUrl = "avatar_url"
    }
}

private struct LoggedItemDTO: Codable {
    var id: String?
    var userId: String?
    var itemType: String
    var itemName: String
    var calories: Int
    var protein: Int?
    var carbs: Int?
    var fats: Int?
    var intensity: String?
    var durationMinutes: Int?
    var loggedAt: Date
    var loggedDate: Date

    enum CodingKeys: String, CodingKey {
        case id
        case userId = "user_id"
        case itemType = "item_type"
        case itemName = "item_name"
        case calories
        case protein
        case carbs
        case fats
        case intensity
        case durationMinutes = "duration_minutes"
        case loggedAt = "logged_at"
        case loggedDate = "logged_date"
    }

    init(intake: IntakeRecord, userId: String) {
        id = intake.id.uuidString
        self.userId = userId
        itemType = "food"
        itemName = intake.meal.name ?? "Logged food"
        calories = Int(intake.totalKcal.rounded())
        protein = Int(intake.totalProteinsGram.rounded())
        carbs = Int(intake.totalCarbsGram.rounded())
        fats = Int(intake.totalFatsGram.rounded())
        loggedAt = intake.dateTime
        loggedDate = intake.dateTime.startOfDay
    }

    init(activity: UserActivityRecord, userId: String) {
        id = activity.id.uuidString
        self.userId = userId
        itemType = "workout"
        itemName = activity.name
        calories = Int(activity.burnedKcal.rounded())
        intensity = activity.met >= 8 ? "high" : activity.met >= 4 ? "moderate" : "low"
        durationMinutes = Int(activity.duration.rounded())
        loggedAt = activity.date
        loggedDate = activity.date.startOfDay
    }

    var toIntakeRecord: IntakeRecord? {
        guard itemType == "food", let id = id.flatMap(UUID.init(uuidString:)) else { return nil }
        let meal = FuelFitMeal.quick(name: itemName, calories: Double(calories), protein: Double(protein ?? 0), carbs: Double(carbs ?? 0), fat: Double(fats ?? 0))
        return IntakeRecord(id: id, unit: "g", amount: 100, type: .snack, meal: meal, dateTime: loggedAt)
    }

    var toActivityRecord: UserActivityRecord? {
        guard itemType == "workout", let id = id.flatMap(UUID.init(uuidString:)) else { return nil }
        return UserActivityRecord(id: id, duration: Double(durationMinutes ?? 0), burnedKcal: Double(calories), date: loggedAt, name: itemName, met: 0)
    }
}

private struct UserDailyGoalsDTO: Codable {
    var userId: String?
    var dailyCalories: Int
    var dailyProtein: Int
    var dailyCarbs: Int
    var dailyFats: Int

    enum CodingKeys: String, CodingKey {
        case userId = "user_id"
        case dailyCalories = "daily_calories"
        case dailyProtein = "daily_protein"
        case dailyCarbs = "daily_carbs"
        case dailyFats = "daily_fats"
    }

    init(tracked: TrackedDayRecord, userId: String) {
        self.userId = userId
        dailyCalories = Int(tracked.calorieGoal.rounded())
        dailyProtein = Int((tracked.proteinGoal ?? 0).rounded())
        dailyCarbs = Int((tracked.carbsGoal ?? 0).rounded())
        dailyFats = Int((tracked.fatGoal ?? 0).rounded())
    }

    var toTrackedDayRecord: TrackedDayRecord {
        TrackedDayRecord(day: .now, calorieGoal: Double(dailyCalories), caloriesTracked: 0, carbsGoal: Double(dailyCarbs), carbsTracked: 0, fatGoal: Double(dailyFats), fatTracked: 0, proteinGoal: Double(dailyProtein), proteinTracked: 0)
    }
}

private struct WaterIntakeDTO: Codable {
    var id: String?
    var userId: String?
    var amountFlOz: Double
    var loggedAt: Date
    var loggedDate: Date

    enum CodingKeys: String, CodingKey {
        case id
        case userId = "user_id"
        case amountFlOz = "amount_fl_oz"
        case loggedAt = "logged_at"
        case loggedDate = "logged_date"
    }

    init(record: WaterIntakeRecord, userId: String) {
        id = record.id.uuidString
        self.userId = userId
        amountFlOz = record.amountFlOz
        loggedAt = record.loggedAt
        loggedDate = record.loggedDate.startOfDay
    }

    var toWaterIntakeRecord: WaterIntakeRecord {
        WaterIntakeRecord(id: id.flatMap(UUID.init(uuidString:)) ?? UUID(), userId: userId ?? "remote", amountFlOz: amountFlOz, loggedAt: loggedAt, loggedDate: loggedDate)
    }
}

private struct RunSessionDTO: Encodable {
    var runId: String
    var userId: String
    var mode: String
    var startedAt: Date
    var endedAt: Date?
    var isActive: Bool
    var elapsedSeconds: Int
    var distanceMeters: Double
    var elevationGain: Double
    var updatedAt: Date

    enum CodingKeys: String, CodingKey {
        case runId = "run_id"
        case userId = "user_id"
        case mode
        case startedAt = "started_at"
        case endedAt = "ended_at"
        case isActive = "is_active"
        case elapsedSeconds = "elapsed_seconds"
        case distanceMeters = "distance_meters"
        case elevationGain = "elevation_gain"
        case updatedAt = "updated_at"
    }

    init(session: RunSessionRecord, userId: String) {
        runId = session.id.uuidString
        self.userId = userId
        mode = session.mode.rawValue
        startedAt = session.startedAt
        endedAt = session.endedAt
        isActive = session.endedAt == nil
        elapsedSeconds = Int(session.durationSeconds.rounded())
        distanceMeters = session.distanceMeters
        elevationGain = 0
        updatedAt = .now
    }
}

private struct RunPointDTO: Encodable {
    var id: String
    var runId: String
    var userId: String
    var recordedAt: Date
    var lat: Double
    var lng: Double
    var altitude: Double?
    var distanceMeters: Double

    enum CodingKeys: String, CodingKey {
        case id
        case runId = "run_id"
        case userId = "user_id"
        case recordedAt = "recorded_at"
        case lat
        case lng
        case altitude
        case distanceMeters = "distance_meters"
    }

    init(point: RunPointRecord, userId: String) {
        id = point.id.uuidString
        runId = point.runId.uuidString
        self.userId = userId
        recordedAt = point.timestamp
        lat = point.latitude
        lng = point.longitude
        altitude = point.altitude
        distanceMeters = 0
    }
}

private struct FriendRelationshipDTO: Codable {
    var id: String?
    var userId: String
    var friendUserId: String
    var status: String
    var createdAt: Date?

    enum CodingKeys: String, CodingKey {
        case id
        case userId = "user_id"
        case friendUserId = "friend_user_id"
        case status
        case createdAt = "created_at"
    }

    init(relationship: FriendRelationship, userId: String) {
        id = relationship.id.uuidString
        self.userId = userId
        friendUserId = relationship.friendUserId.uuidString
        status = relationship.status.rawValue
        createdAt = relationship.createdAt
    }

    var toFriendRelationship: FriendRelationship? {
        guard
            let id = id.flatMap(UUID.init(uuidString:)),
            let user = UUID(uuidString: userId),
            let friend = UUID(uuidString: friendUserId),
            let status = FriendRelationship.Status(rawValue: status)
        else { return nil }
        return FriendRelationship(id: id, userId: user, friendUserId: friend, status: status, createdAt: createdAt ?? .now)
    }
}
