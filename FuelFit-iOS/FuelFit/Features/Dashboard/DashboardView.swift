import SwiftUI
import UIKit

struct DashboardView: View {
    @Environment(AppModel.self) private var appModel
    @Environment(AppLocaleStore.self) private var localeStore
    @State private var profile = ProfileStore()
    @State private var showingCalorieBreakdown = false
    @State private var showingDiary = false

    var body: some View {
        @Bindable var appModel = appModel

        NavigationStack {
            FuelFitFlutterScreen {
                header
                weekCalendarStrip
                calorieCard
                nutritionPager
                mealsSection
            }
            .navigationTitle("Today")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Diary", systemImage: "calendar") {
                        showingDiary = true
                    }
                    .accessibilityLabel("Open diary")
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Add", systemImage: "plus") {
                        appModel.isQuickAddPresented = true
                    }
                    .accessibilityLabel("Add food, activity, or water")
                    .buttonStyle(.glassProminent)
                }
            }
            .sheet(isPresented: $showingCalorieBreakdown) {
                CalorieBreakdownSheet(summary: appModel.dailySummary)
                    .presentationDetents([.medium])
            }
            .navigationDestination(isPresented: $showingDiary) {
                DiaryView()
            }
            .navigationDestination(isPresented: $appModel.shouldOpenRunWorkoutFromLink) {
                RunWorkoutView(mode: .run)
            }
        }
    }

    private var header: some View {
        HStack(alignment: .center, spacing: 14) {
            VStack(alignment: .leading, spacing: 4) {
                Text("FuelFit")
                    .font(.title2.weight(.bold))
                    .accessibilityAddTraits(.isHeader)
                Text(appModel.selectedDay, format: .dateTime.weekday(.wide).month().day())
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(.secondary)
                Text("\(localeStore.selectedRegion.title) · \(localeStore.selectedRegion.foodSourceHint)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
            Spacer()
            streakPill
            avatar
        }
        .padding(.top, 8)
    }

    private var streakPill: some View {
        HStack(spacing: 6) {
            Image(systemName: "flame.fill")
                .foregroundStyle(.orange)
            Text("\(appModel.dailySummary.streakDays)")
                .font(.subheadline.weight(.bold))
                .monospacedDigit()
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(.regularMaterial, in: Capsule())
        .overlay(Capsule().stroke(.primary.opacity(0.08)))
        .accessibilityLabel("\(appModel.dailySummary.streakDays) day streak")
    }

    private var weekCalendarStrip: some View {
        let days = (-30...30).compactMap { Calendar.current.date(byAdding: .day, value: $0, to: Date.now.startOfDay) }

        return ScrollViewReader { proxy in
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(days, id: \.startOfDay) { day in
                        CalendarDayButton(
                            day: day,
                            isSelected: day.isSameDay(as: appModel.selectedDay),
                            isToday: day.isSameDay(as: .now),
                            isLogged: isLogged(day),
                            isFuture: day.startOfDay > Date.now.startOfDay
                        ) {
                            appModel.selectDay(day)
                        }
                        .id(day.startOfDay)
                    }
                }
                .padding(.horizontal, FuelFitTheme.screenInset)
            }
            .frame(height: 100)
            .padding(.horizontal, -FuelFitTheme.screenInset)
            .onAppear {
                proxy.scrollTo(Date.now.startOfDay, anchor: .center)
            }
        }
    }

    private func isLogged(_ day: Date) -> Bool {
        appModel.snapshot.trackedDays.contains { $0.day.isSameDay(as: day) && $0.caloriesTracked > 0 }
        || appModel.snapshot.intakes.contains { $0.dateTime.isSameDay(as: day) }
        || appModel.snapshot.activities.contains { $0.date.isSameDay(as: day) }
        || appModel.snapshot.waterIntakes.contains { $0.loggedDate.isSameDay(as: day) }
    }

    @ViewBuilder private var avatar: some View {
        if let data = profile.avatarData, let image = UIImage(data: data) {
            Image(uiImage: image)
                .resizable()
                .scaledToFill()
                .frame(width: 48, height: 48)
                .clipShape(Circle())
        } else {
            Text(profile.displayName.prefix(2).uppercased())
                .font(.subheadline.bold())
                .foregroundStyle(.white)
                .frame(width: 48, height: 48)
                .background(FuelFitTheme.accent, in: Circle())
        }
    }

    private var calorieCard: some View {
        Button { showingCalorieBreakdown = true } label: {
            FuelFitGlassCard {
                HStack(spacing: 20) {
                    CalorieRing(consumed: appModel.dailySummary.caloriesConsumed, burned: appModel.dailySummary.caloriesBurned, goal: appModel.dailySummary.calorieGoal)
                        .frame(width: 132, height: 132)
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Calories remaining")
                            .font(.headline)
                        Text("\(max(0, appModel.dailySummary.calorieGoal - appModel.dailySummary.caloriesConsumed + appModel.dailySummary.caloriesBurned))")
                            .font(.system(.title, design: .rounded).weight(.bold))
                            .contentTransition(.numericText())
                        Text("\(appModel.dailySummary.caloriesConsumed.formatted()) eaten · \(appModel.dailySummary.caloriesBurned.formatted()) burned")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    Spacer(minLength: 0)
                    Image(systemName: "chevron.right")
                        .font(.caption.bold())
                        .foregroundStyle(.tertiary)
                }
            }
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(appModel.dailySummary.caloriesConsumed) of \(appModel.dailySummary.calorieGoal) calories consumed")
    }

    private var dashboardMetrics: some View {
        HStack(spacing: 10) {
            MetricCard(title: "Streak", value: "\(appModel.dailySummary.streakDays)", caption: "days", symbol: "flame")
            MetricCard(title: "Goal", value: "\(appModel.dailySummary.calorieGoal)", caption: "kcal", symbol: "target")
            MetricCard(title: "Recent", value: "\(appModel.meals.count)", caption: "logs", symbol: "clock")
        }
    }

    private var nutritionPager: some View {
        TabView {
            NutritionPageOne(summary: appModel.dailySummary)
            WaterDashboardPage(
                summary: appModel.dailySummary,
                recentWater: Array(appModel.snapshot.waterIntakes.filter { $0.loggedDate.isSameDay(as: appModel.selectedDay) }.prefix(3)),
                onLog: { appModel.logWater(millilitres: $0) },
                onDelete: appModel.deleteWater
            )
            NutritionPageTwo(summary: appModel.dailySummary)
            HealthPage(
                summary: appModel.dailySummary,
                healthState: appModel.healthState,
                isLoading: appModel.isHealthLoading,
                errorMessage: appModel.healthErrorMessage,
                onConnect: { Task { await appModel.requestHealthKit() } },
                onRefresh: { Task { await appModel.refreshHealthKit() } }
            )
        }
        .frame(height: 334)
        .tabViewStyle(.page(indexDisplayMode: .automatic))
        .task { await appModel.refreshHealthKit() }
    }

    private var waterCard: some View {
        FuelFitGlassCard {
            VStack(alignment: .leading, spacing: 14) {
                HStack {
                    Image(systemName: "drop.fill")
                        .font(.title2)
                        .foregroundStyle(.primary)
                        .frame(width: 44, height: 44)
                        .background(.primary.opacity(0.10), in: Circle())
                    VStack(alignment: .leading) {
                        Text("Water")
                            .font(.headline)
                        Text("\(appModel.dailySummary.waterMilliliters.formatted()) / \(appModel.dailySummary.waterGoal.formatted()) ml")
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                }
                ProgressView(value: Double(appModel.dailySummary.waterMilliliters), total: Double(appModel.dailySummary.waterGoal))
                    .tint(FuelFitTheme.accent)
                HStack(spacing: 10) {
                    waterButton("250 ml", amount: 250)
                    waterButton("500 ml", amount: 500)
                    waterButton("750 ml", amount: 750)
                }
                recentWaterHistory
            }
        }
    }

    private func waterButton(_ label: String, amount: Double) -> some View {
        Button(label) { appModel.logWater(millilitres: amount) }
            .buttonStyle(FuelFitPrimaryPillButtonStyle(isProminent: false))
            .frame(maxWidth: .infinity, minHeight: 44)
            .accessibilityLabel("Log \(label) water")
    }

    private var recentWaterHistory: some View {
        let todayWater = appModel.snapshot.waterIntakes.filter { $0.loggedDate.isSameDay(as: appModel.selectedDay) }.prefix(3)
        return VStack(alignment: .leading, spacing: 6) {
            if todayWater.isEmpty {
                Text("No water logged yet today.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            } else {
                ForEach(Array(todayWater)) { item in
                    HStack {
                        Text("\(Int(item.amountMl.rounded())) ml")
                        Spacer()
                        Text(item.loggedAt, format: .dateTime.hour().minute())
                            .foregroundStyle(.secondary)
                        Button("Delete", systemImage: "trash", role: .destructive) {
                            appModel.deleteWater(item.id)
                        }
                        .labelStyle(.iconOnly)
                    }
                    .font(.footnote)
                }
            }
        }
    }

    private var mealsSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                FuelFitSectionHeader(title: "Today’s meals", subtitle: localeStore.selectedRegion.foodSourceHint)
                Spacer()
                Button("See all") { showingDiary = true }
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(FuelFitTheme.accent)
            }
            if appModel.meals.isEmpty {
                FuelFitGlassCard {
                    VStack(spacing: 12) {
                        Image("EmptyFood")
                            .resizable()
                            .scaledToFit()
                            .frame(maxWidth: 150)
                            .accessibilityHidden(true)
                        ContentUnavailableView("No meals yet", systemImage: "fork.knife", description: Text("Use the add button to log food, activity, or water."))
                    }
                }
            } else {
                ForEach(groupedMeals, id: \.0) { group, meals in
                    VStack(alignment: .leading, spacing: 8) {
                        Text(group)
                            .font(.headline)
                            .foregroundStyle(.secondary)
                        ForEach(meals) { meal in
                            MealRow(meal: meal) {
                                if let id = meal.sourceIntakeID {
                                    appModel.deleteIntake(id)
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    private var groupedMeals: [(String, [Meal])] {
        let order = ["Breakfast", "Lunch", "Dinner", "Snack", "Activity"]
        let grouped = Dictionary(grouping: appModel.meals, by: \.mealType)
        return order.compactMap { key in
            guard let items = grouped[key], !items.isEmpty else { return nil }
            return (key, items)
        }
    }
}

private struct CalendarDayButton: View {
    let day: Date
    let isSelected: Bool
    let isToday: Bool
    let isLogged: Bool
    let isFuture: Bool
    let action: () -> Void

    private var weekday: String {
        day.formatted(.dateTime.weekday(.abbreviated))
    }

    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Text(weekday)
                    .font(.caption.weight(isToday ? .bold : .medium))
                    .foregroundStyle(isToday || isSelected ? .primary : .secondary)
                    .lineLimit(1)
                ZStack {
                    if !isFuture && !isLogged && !isToday {
                        Circle()
                            .stroke(.secondary.opacity(0.38), style: StrokeStyle(lineWidth: 2, dash: [3, 4]))
                    } else {
                        Circle()
                            .stroke(ringColor, lineWidth: isToday || isSelected ? 2.5 : 2)
                    }
                    Text("\(Calendar.current.component(.day, from: day))")
                        .font(.title3.weight(.bold))
                        .monospacedDigit()
                        .foregroundStyle(numberColor)
                }
                .frame(width: 52, height: 52)
                .padding(6)
                .background(isSelected ? Color.primary.opacity(0.08) : Color.clear, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
            }
            .frame(width: 70)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(day.formatted(.dateTime.weekday(.wide).month().day()))
        .accessibilityValue(isLogged ? "Logged" : isFuture ? "Future" : "Not logged")
    }

    private var ringColor: Color {
        if isToday || isLogged { return FuelFitTheme.accent }
        return .secondary.opacity(isFuture ? 0.22 : 0.38)
    }

    private var numberColor: Color {
        if isFuture || (!isLogged && !isToday) { return .secondary.opacity(0.45) }
        return .primary
    }
}

private struct CalorieRing: View {
    let consumed: Int
    let burned: Int
    let goal: Int

    var body: some View {
        ZStack {
            Circle().stroke(.primary.opacity(0.10), lineWidth: 13)
            Circle()
                .trim(from: 0, to: min(1, Double(consumed) / Double(max(goal, 1))))
                .stroke(FuelFitTheme.brand.gradient, style: StrokeStyle(lineWidth: 13, lineCap: .round))
                .rotationEffect(.degrees(-90))
            Circle()
                .trim(from: 0, to: min(1, Double(burned) / Double(max(goal, 1))))
                .stroke(FuelFitTheme.accent.opacity(0.55), style: StrokeStyle(lineWidth: 6, lineCap: .round))
                .rotationEffect(.degrees(-90))
            VStack(spacing: 2) {
                Text(consumed.formatted())
                    .font(.title2.bold())
                Text("kcal")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
    }
}

private struct MetricCard: View {
    let title: String
    let value: String
    let caption: String
    let symbol: String

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Image(systemName: symbol)
                .font(.headline)
                .frame(width: 32, height: 32)
                .background(.primary.opacity(0.08), in: Circle())
            Text(value)
                .font(.title3.bold())
                .monospacedDigit()
            Text(title)
                .font(.caption.weight(.semibold))
            Text(caption)
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, minHeight: 128, alignment: .leading)
        .padding(14)
        .glassEffect(.regular, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
    }
}

private struct MacroCard: View {
    let title: String
    let amount: Int
    let goal: Int
    let tint: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title).font(.subheadline.weight(.semibold))
            Text("\(amount)g")
                .font(.title3.bold())
            ProgressView(value: Double(amount), total: Double(max(goal, 1)))
                .tint(tint)
            Text("of \(goal)g")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, minHeight: 112, alignment: .leading)
        .padding(12)
        .background(.primary.opacity(0.05), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
    }
}

private struct NutritionPageOne: View {
    let summary: DailySummary

    var body: some View {
        FuelFitGlassCard {
            VStack(alignment: .leading, spacing: 16) {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Calories")
                            .font(.headline)
                        Text("\(max(0, summary.calorieGoal - summary.caloriesConsumed + summary.caloriesBurned)) left")
                            .font(.system(.title2, design: .rounded).weight(.bold))
                            .monospacedDigit()
                    }
                    Spacer()
                    Text("\(summary.caloriesConsumed) / \(summary.calorieGoal)")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.secondary)
                        .monospacedDigit()
                }
                HStack(spacing: 10) {
                    MacroCard(title: "Protein", amount: summary.proteinGrams, goal: summary.proteinGoal, tint: .primary)
                    MacroCard(title: "Carbs", amount: summary.carbsGrams, goal: summary.carbsGoal, tint: .secondary)
                    MacroCard(title: "Fat", amount: summary.fatGrams, goal: summary.fatGoal, tint: .gray)
                }
            }
        }
        .padding(.horizontal, 2)
    }
}

private struct WaterDashboardPage: View {
    let summary: DailySummary
    let recentWater: [WaterIntakeRecord]
    let onLog: (Double) -> Void
    let onDelete: (UUID) -> Void

    private var progress: Double {
        Double(summary.waterMilliliters) / Double(max(summary.waterGoal, 1))
    }

    private var currentCups: Double {
        Double(summary.waterMilliliters) / 236.588
    }

    private var goalCups: Double {
        Double(summary.waterGoal) / 236.588
    }

    var body: some View {
        FuelFitGlassCard {
            VStack(alignment: .leading, spacing: 14) {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Label("Water Intake", systemImage: "drop.fill")
                            .font(.headline)
                        Text("Track your daily hydration")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                    Text("\(summary.waterMilliliters) / \(summary.waterGoal) ml")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.secondary)
                        .monospacedDigit()
                }

                HStack(spacing: 18) {
                    ZStack {
                        Circle().stroke(.primary.opacity(0.10), lineWidth: 12)
                        Circle()
                            .trim(from: 0, to: min(1, progress))
                            .stroke(progress >= 1 ? FuelFitTheme.accent : .blue, style: StrokeStyle(lineWidth: 12, lineCap: .round))
                            .rotationEffect(.degrees(-90))
                        VStack(spacing: 0) {
                            Text(currentCups, format: .number.precision(.fractionLength(1)))
                                .font(.title.bold())
                                .monospacedDigit()
                            Text("cups")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .frame(width: 120, height: 120)

                    VStack(alignment: .leading, spacing: 8) {
                        Text(progress >= 1 ? "Goal reached" : "Goal: \(goalCups.formatted(.number.precision(.fractionLength(1)))) cups")
                            .font(.subheadline.weight(.semibold))
                        HStack(spacing: 8) {
                            waterButton("1 cup", millilitres: 237)
                            waterButton("2 cups", millilitres: 473)
                        }
                        HStack(spacing: 8) {
                            waterButton("250 ml", millilitres: 250)
                            waterButton("500 ml", millilitres: 500)
                        }
                    }
                }

                if !recentWater.isEmpty {
                    HStack(spacing: 8) {
                        ForEach(recentWater) { item in
                            Button {
                                onDelete(item.id)
                            } label: {
                                Label("\(Int(item.amountMl.rounded())) ml", systemImage: "trash")
                                    .labelStyle(.titleAndIcon)
                                    .font(.caption.weight(.semibold))
                                    .lineLimit(1)
                            }
                            .buttonStyle(.bordered)
                            .tint(.primary)
                        }
                    }
                }
            }
        }
        .padding(.horizontal, 2)
    }

    private func waterButton(_ title: String, millilitres: Double) -> some View {
        Button(title) { onLog(millilitres) }
            .font(.caption.weight(.semibold))
            .buttonStyle(.bordered)
            .tint(.primary)
            .frame(maxWidth: .infinity, minHeight: 36)
    }
}

private struct NutritionPageTwo: View {
    let summary: DailySummary

    var body: some View {
        FuelFitGlassCard {
            VStack(alignment: .leading, spacing: 16) {
                Text("Nutrition")
                    .font(.headline)
                HStack(spacing: 10) {
                    SmallNutritionMetric(title: "Sugar", value: "\(summary.sugarGrams)g", symbol: "cube")
                    SmallNutritionMetric(title: "Fiber", value: "\(summary.fiberGrams)g", symbol: "leaf")
                    SmallNutritionMetric(title: "Sodium", value: "--", symbol: "takeoutbag.and.cup.and.straw")
                }
                HStack(spacing: 10) {
                    SmallNutritionMetric(title: "Health Score", value: summary.healthScore == 0 ? "--" : "\(summary.healthScore)", symbol: "heart.text.square")
                    SmallNutritionMetric(title: "Water", value: "\(summary.waterMilliliters) ml", symbol: "drop")
                }
            }
        }
        .padding(.horizontal, 2)
    }
}

private struct HealthPage: View {
    let summary: DailySummary
    let healthState: HealthKitDashboardState
    let isLoading: Bool
    let errorMessage: String?
    let onConnect: () -> Void
    let onRefresh: () -> Void

    var body: some View {
        FuelFitGlassCard {
            VStack(alignment: .leading, spacing: 14) {
                HStack {
                    Text("Apple Health")
                        .font(.headline)
                    Spacer()
                    if summary.hasHealthPermission {
                        Button("Refresh", systemImage: "arrow.clockwise", action: onRefresh)
                            .labelStyle(.iconOnly)
                            .accessibilityLabel("Refresh Apple Health data")
                    }
                }
                if summary.shouldShowHealthConnectionCard {
                    healthConnectionCard
                }
                HStack(spacing: 10) {
                    HealthMetricPage(title: "Steps", value: summary.healthSteps.map(String.init) ?? "--", caption: stepsSource, symbol: "figure.walk")
                    HealthMetricPage(title: "Burned", value: summary.activeEnergy.map { "\($0) kcal" } ?? "--", caption: caloriesSource, symbol: "bolt.heart")
                }
                HStack(spacing: 10) {
                    HealthMetricPage(title: "Heart rate", value: summary.heartRate.map { "\($0) bpm" } ?? "--", caption: heartRateSource, symbol: "heart")
                    recentRunCard
                }
            }
        }
        .padding(.horizontal, 2)
    }

    private var healthConnectionCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .top, spacing: 12) {
                Image("WalkingHealth")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 54, height: 54)
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 4) {
                    Text(healthTitle)
                        .font(.subheadline.bold())
                    Text(healthMessage)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
            if let errorMessage {
                Text(errorMessage)
                    .font(.footnote)
                    .foregroundStyle(.red)
            }
            Button {
                onConnect()
            } label: {
                HStack {
                    if isLoading {
                        ProgressView()
                    }
                    Text(isLoading ? "Connecting..." : healthButtonTitle)
                }
                .frame(maxWidth: .infinity, minHeight: 44)
            }
            .buttonStyle(.borderedProminent)
            .tint(.primary)
            .clipShape(Capsule())
            .disabled(isLoading || healthState.authorization == .unavailable)
        }
        .padding(14)
        .background(.primary.opacity(0.06), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
    }

    private var recentRunCard: some View {
        let workout = healthState.recentWorkouts.first
        return HealthMetricPage(
            title: "Recent Run",
            value: workout.map { workoutValue($0) } ?? "--",
            caption: workout.map { $0.start.formatted(date: .abbreviated, time: .omitted) } ?? "No recent run or walk.",
            symbol: workout?.title == "Walk" ? "figure.walk" : "figure.run"
        )
    }

    private var healthTitle: String {
        switch healthState.authorization {
        case .unavailable: return "Apple Health unavailable"
        case .needsPermissions: return "Update Apple Health permissions"
        case .configured: return "Apple Health connected"
        case .notConfigured: return "Connect Apple Health"
        }
    }

    private var healthMessage: String {
        switch healthState.authorization {
        case .unavailable: return "Health data is not available on this device."
        case .needsPermissions: return "Allow steps, active energy, workouts, and heart rate in Health settings."
        case .configured: return "Connected."
        case .notConfigured: return "Connect to track your steps, workouts, active energy, and heart rate."
        }
    }

    private var healthButtonTitle: String {
        healthState.authorization == .needsPermissions ? "Update" : "Connect"
    }

    private var stepsSource: String {
        summary.hasHealthPermission ? "Source: Apple Health" : "Not connected"
    }

    private var caloriesSource: String {
        summary.hasHealthPermission ? "Source: Apple Health" : "Not connected"
    }

    private var heartRateSource: String {
        summary.hasHealthPermission ? "Source: Apple Health" : "Not connected"
    }

    private func workoutValue(_ workout: HealthWorkoutSummary) -> String {
        if let distance = workout.distanceMeters, distance > 0 {
            return String(format: "%.2f km", distance / 1000)
        }
        return durationString(workout.duration)
    }

    private func durationString(_ duration: TimeInterval) -> String {
        let minutes = Int(duration / 60)
        return "\(minutes) min"
    }
}

private struct HealthMetricPage: View {
    let title: String
    let value: String
    let caption: String
    let symbol: String

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Image(systemName: symbol)
                .font(.headline)
                .frame(width: 34, height: 34)
                .background(.primary.opacity(0.08), in: Circle())
            Text(title)
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)
            Text(value)
                .font(.headline.monospacedDigit())
                .lineLimit(1)
                .minimumScaleFactor(0.7)
            Text(caption)
                .font(.caption2)
                .foregroundStyle(.secondary)
                .lineLimit(2)
        }
        .frame(maxWidth: .infinity, minHeight: 104, alignment: .leading)
        .padding(12)
        .background(.primary.opacity(0.05), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
    }
}

private struct SmallNutritionMetric: View {
    let title: String
    let value: String
    let symbol: String

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Image(systemName: symbol)
                .font(.headline)
                .frame(width: 34, height: 34)
                .background(.primary.opacity(0.08), in: Circle())
            Text(value)
                .font(.headline.monospacedDigit())
            Text(title)
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, minHeight: 98, alignment: .leading)
        .padding(12)
        .background(.primary.opacity(0.05), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
    }
}

private struct MealRow: View {
    let meal: Meal
    let onDelete: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: meal.symbol)
                .foregroundStyle(FuelFitTheme.brand)
                .frame(width: 44, height: 44)
                .background(FuelFitTheme.brand.opacity(0.12), in: Circle())
            VStack(alignment: .leading, spacing: 3) {
                Text(meal.name).font(.headline)
                Text("\(meal.mealType) · \(meal.time)")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            Text("\(meal.calories) kcal")
                .font(.subheadline.weight(.semibold))
                .monospacedDigit()
            Button("Delete", systemImage: "trash", role: .destructive, action: onDelete)
                .labelStyle(.iconOnly)
                .frame(width: 44, height: 44)
        }
        .padding(14)
        .glassEffect(.regular, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
    }
}

private struct CalorieBreakdownSheet: View {
    let summary: DailySummary

    var body: some View {
        NavigationStack {
            List {
                breakdownRow("Consumed", value: summary.caloriesConsumed, symbol: "fork.knife")
                breakdownRow("Burned", value: summary.caloriesBurned, symbol: "flame")
                breakdownRow("Net", value: summary.caloriesConsumed - summary.caloriesBurned, symbol: "equal")
                breakdownRow("Goal", value: summary.calorieGoal, symbol: "target")
                breakdownRow("Remaining", value: max(0, summary.calorieGoal - summary.caloriesConsumed + summary.caloriesBurned), symbol: "minus.circle")
            }
            .navigationTitle("Calorie breakdown")
        }
    }

    private func breakdownRow(_ title: String, value: Int, symbol: String) -> some View {
        Label {
            HStack {
                Text(title)
                Spacer()
                Text("\(value) kcal")
                    .font(.headline.monospacedDigit())
            }
        } icon: {
            Image(systemName: symbol)
        }
    }
}
