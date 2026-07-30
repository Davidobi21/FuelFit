import SwiftUI
import UIKit

struct DashboardView: View {
    @Environment(AppModel.self) private var appModel
    @State private var profile = ProfileStore()
    @State private var showingCalorieBreakdown = false
    @State private var showingHealthConnect = false

    var body: some View {
        @Bindable var appModel = appModel

        NavigationStack {
            FuelFitFlutterScreen {
                header
                weekCalendarStrip
                nutritionPager
                mealsSection
            }
            .toolbar(.hidden, for: .navigationBar)
            .sheet(isPresented: $showingCalorieBreakdown) {
                CalorieBreakdownSheet(summary: appModel.dailySummary)
                    .presentationDetents([.medium])
            }
            .fullScreenCover(isPresented: $showingHealthConnect) {
                HealthConnectView {
                    Task { await appModel.requestHealthKit() }
                }
            }
            .navigationDestination(isPresented: $appModel.shouldOpenRunWorkoutFromLink) {
                RunWorkoutView(mode: .run)
            }
        }
    }

    private var header: some View {
        HStack(alignment: .center, spacing: 10) {
            Text("FuelFit")
                .font(.system(size: 32, weight: .heavy))
                .foregroundStyle(.primary)
                .accessibilityAddTraits(.isHeader)
            Spacer()
            streakPill
        }
        .padding(.top, 18)
    }

    private var streakPill: some View {
        HStack(spacing: 6) {
            Image(systemName: "flame.fill")
                .foregroundStyle(.orange)
            Text("\(appModel.dailySummary.streakDays)")
                .font(.subheadline.weight(.bold))
                .monospacedDigit()
        }
        .padding(.horizontal, 13)
        .padding(.vertical, 9)
        .background(FuelFitTheme.surface, in: Capsule())
        .overlay(Capsule().stroke(Color.primary.opacity(0.07)))
        .shadow(color: Color.black.opacity(0.055), radius: 14, x: 0, y: 8)
        .accessibilityLabel("\(appModel.dailySummary.streakDays) day streak")
    }

    private var weekCalendarStrip: some View {
        let days = (-30...30).compactMap { Calendar.current.date(byAdding: .day, value: $0, to: Date.now.startOfDay) }

        return ScrollViewReader { proxy in
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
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
            .frame(height: 68)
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
        ScrollView(.horizontal) {
            LazyHStack(spacing: 0) {
                NutritionPageOne(summary: appModel.dailySummary, onCaloriesTap: { showingCalorieBreakdown = true })
                    .containerRelativeFrame(.horizontal)
                NutritionPageTwo(summary: appModel.dailySummary)
                    .containerRelativeFrame(.horizontal)
                HealthPage(
                    summary: appModel.dailySummary,
                    healthState: appModel.healthState,
                    isLoading: appModel.isHealthLoading,
                    errorMessage: appModel.healthErrorMessage,
                    onConnect: { showingHealthConnect = true },
                    onLogWater: {
                        appModel.logWater(millilitres: 250)
                        FuelFitHaptics.success()
                    },
                    onRefresh: { Task { await appModel.refreshHealthKit() } }
                )
                .containerRelativeFrame(.horizontal)
            }
            .scrollTargetLayout()
        }
        .scrollIndicators(.hidden)
        .scrollTargetBehavior(.paging)
        .frame(height: 314)
        .background(Color.clear)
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
            FuelFitSectionHeader(title: "Recently logged", subtitle: nil)
            if appModel.meals.isEmpty {
                FuelFitGlassCard {
                    VStack(spacing: 12) {
                        Image("EmptyFood")
                            .resizable()
                            .scaledToFit()
                            .frame(maxWidth: 170)
                            .frame(maxWidth: .infinity, alignment: .center)
                            .offset(x: -22)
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
        .padding(.top, 12)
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
            VStack(spacing: 5) {
                Text(weekday)
                    .font(.system(size: 11, weight: isToday || isSelected ? .bold : .medium))
                    .foregroundStyle(isToday || isSelected ? .primary : .secondary)
                    .lineLimit(1)
                ZStack {
                    if !isFuture && !isLogged && !isToday {
                        Circle()
                            .stroke(.secondary.opacity(0.38), style: StrokeStyle(lineWidth: 2, dash: [3, 4]))
                    } else {
                        Circle()
                            .stroke(ringColor, lineWidth: isToday || isSelected ? 3 : 2)
                    }
                    Text("\(Calendar.current.component(.day, from: day))")
                        .font(.system(size: 15, weight: .semibold))
                        .monospacedDigit()
                        .foregroundStyle(numberColor)
                }
                .frame(width: 34, height: 34)
                .padding(2)
            }
            .frame(width: 50, height: isSelected ? 62 : 54)
            .background(isSelected ? FuelFitTheme.surface : Color.clear, in: RoundedRectangle(cornerRadius: 19, style: .continuous))
            .shadow(color: isSelected ? Color.black.opacity(0.055) : .clear, radius: 16, x: 0, y: 8)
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
    @Environment(\.colorScheme) private var colorScheme
    let consumed: Int
    let burned: Int
    let goal: Int

    var body: some View {
        ZStack {
            Circle().stroke(FuelFitTheme.progressTrack(colorScheme), lineWidth: 11)
            Circle()
                .trim(from: 0, to: min(1, Double(consumed) / Double(max(goal, 1))))
                .stroke(FuelFitTheme.progressFill(colorScheme, light: .primary), style: StrokeStyle(lineWidth: 11, lineCap: .round))
                .rotationEffect(.degrees(-90))
            Circle()
                .trim(from: 0, to: min(1, Double(burned) / Double(max(goal, 1))))
                .stroke(FuelFitTheme.accent.opacity(0.55), style: StrokeStyle(lineWidth: 6, lineCap: .round))
                .rotationEffect(.degrees(-90))
            VStack(spacing: 2) {
                Image(systemName: "flame.fill")
                .font(.system(size: 27, weight: .semibold))
                    .foregroundStyle(.primary)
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
                .font(.headline.weight(.bold))
                .monospacedDigit()
            Text(title)
                .font(.caption.weight(.semibold))
            Text(caption)
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, minHeight: 110, alignment: .leading)
        .padding(14)
        .background(FuelFitTheme.surface, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .shadow(color: Color.black.opacity(0.045), radius: 14, x: 0, y: 8)
    }
}

private struct MacroCard: View {
    @Environment(\.colorScheme) private var colorScheme
    let title: String
    let amount: Int
    let goal: Int
    let tint: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 7) {
            Text("\(max(0, goal - amount))g")
                .font(.system(size: 19, weight: .semibold))
                .foregroundStyle(.primary)
            Text("\(title) left")
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(.secondary)
            Spacer(minLength: 0)
            ZStack {
                Circle().stroke(FuelFitTheme.progressTrack(colorScheme), lineWidth: 7)
                Circle()
                    .trim(from: 0, to: min(1, Double(amount) / Double(max(goal, 1))))
                    .stroke(FuelFitTheme.progressFill(colorScheme, light: tint), style: StrokeStyle(lineWidth: 7, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                Image(systemName: macroSymbol)
                    .font(.headline.weight(.medium))
                    .foregroundStyle(tint)
            }
            .frame(width: 54, height: 54)
            .frame(maxWidth: .infinity, alignment: .center)
        }
        .frame(maxWidth: .infinity, minHeight: 124, alignment: .leading)
        .padding(12)
        .background(FuelFitTheme.surface, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .stroke(Color.primary.opacity(0.06), lineWidth: 1)
        }
    }

    private var macroSymbol: String {
        switch title {
        case "Protein": return "fork.knife"
        case "Carbs": return "leaf.fill"
        case "Fat": return "drop.circle.fill"
        case "Fiber": return "circle.hexagongrid.fill"
        case "Sugar": return "capsule.fill"
        default: return "circle.fill"
        }
    }
}

private struct NutritionPageOne: View {
    let summary: DailySummary
    let onCaloriesTap: () -> Void

    var body: some View {
        VStack(spacing: 11) {
            Button(action: onCaloriesTap) {
                HStack(spacing: 14) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("\(max(0, summary.calorieGoal - summary.caloriesConsumed + summary.caloriesBurned))")
                            .font(.system(size: 34, weight: .heavy))
                            .foregroundStyle(.primary)
                            .monospacedDigit()
                        Text("Calories left⌄")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                    CalorieRing(consumed: summary.caloriesConsumed, burned: summary.caloriesBurned, goal: summary.calorieGoal)
                        .frame(width: 86, height: 86)
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 18)
                .frame(maxWidth: .infinity, minHeight: 122)
                .background(FuelFitTheme.surface, in: RoundedRectangle(cornerRadius: 28, style: .continuous))
                .overlay {
                    RoundedRectangle(cornerRadius: 28, style: .continuous)
                        .stroke(Color.primary.opacity(0.06), lineWidth: 1)
                }
            }
            .buttonStyle(.plain)

            HStack(spacing: 12) {
                MacroCard(title: "Protein", amount: summary.proteinGrams, goal: summary.proteinGoal, tint: Color(red: 0.86, green: 0.32, blue: 0.34))
                MacroCard(title: "Carbs", amount: summary.carbsGrams, goal: summary.carbsGoal, tint: Color(red: 0.78, green: 0.50, blue: 0.26))
                MacroCard(title: "Fat", amount: summary.fatGrams, goal: summary.fatGoal, tint: Color(red: 0.37, green: 0.58, blue: 0.86))
            }
        }
        .padding(.horizontal, 1)
        .padding(.vertical, 10)
        .background(Color.clear)
    }
}

private struct NutritionPageTwo: View {
    let summary: DailySummary

    var body: some View {
        VStack(spacing: 12) {
            HStack(spacing: 12) {
                MacroCard(title: "Fiber", amount: summary.fiberGrams, goal: max(summary.fiberGrams, 38), tint: Color(red: 0.58, green: 0.42, blue: 0.82))
                MacroCard(title: "Sugar", amount: summary.sugarGrams, goal: max(summary.sugarGrams, 58), tint: Color(red: 0.91, green: 0.39, blue: 0.59))
                NutrientMiniCard(title: "Sodium", value: "2300mg", subtitle: "Sodium left", symbol: "takeoutbag.and.cup.and.straw", tint: Color(red: 0.82, green: 0.58, blue: 0.23))
            }

            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Text("Health Score")
                        .font(.system(size: 20, weight: .semibold))
                    Spacer()
                    Text(summary.healthScore == 0 ? "N/A" : "\(summary.healthScore)")
                        .font(.system(size: 20, weight: .semibold))
                }
                Capsule()
                    .fill(Color(red: 0.94, green: 0.94, blue: 0.98))
                    .frame(height: 7)
                Text("Track a few foods to generate your health score for today. Your score reflects nutritional content and how processed your meals are.")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(.secondary)
            }
            .padding(18)
            .frame(maxWidth: .infinity, minHeight: 104)
            .background(FuelFitTheme.surface, in: RoundedRectangle(cornerRadius: 28, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 28, style: .continuous)
                    .stroke(Color.primary.opacity(0.06), lineWidth: 1)
            }
        }
        .padding(.horizontal, 1)
        .padding(.vertical, 10)
        .background(Color.clear)
    }
}

private struct NutrientMiniCard: View {
    @Environment(\.colorScheme) private var colorScheme
    let title: String
    let value: String
    let subtitle: String
    let symbol: String
    let tint: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(value)
                .font(.system(size: 20, weight: .semibold))
                .foregroundStyle(.primary)
                .minimumScaleFactor(0.72)
                .lineLimit(1)
            Text(subtitle)
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(.secondary)
            Spacer(minLength: 0)
            ZStack {
                Circle().stroke(FuelFitTheme.progressTrack(colorScheme), lineWidth: 8)
                Image(systemName: symbol)
                    .font(.headline.weight(.medium))
                    .foregroundStyle(tint)
            }
            .frame(width: 66, height: 66)
            .frame(maxWidth: .infinity, alignment: .center)
        }
        .frame(maxWidth: .infinity, minHeight: 132, alignment: .leading)
        .padding(12)
        .background(FuelFitTheme.surface, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .stroke(Color.primary.opacity(0.06), lineWidth: 1)
        }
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

private struct HealthPage: View {
    let summary: DailySummary
    let healthState: HealthKitDashboardState
    let isLoading: Bool
    let errorMessage: String?
    let onConnect: () -> Void
    let onLogWater: () -> Void
    let onRefresh: () -> Void
    @State private var didLogWater = false

    var body: some View {
        VStack(spacing: 12) {
            HStack(spacing: 12) {
                if summary.shouldShowHealthConnectionCard {
                    connectHealthCard
                } else {
                    stepsCard
                }

                burnedCard
            }

            HStack(spacing: 14) {
                Image(systemName: "drop.fill")
                    .font(.system(size: 22, weight: .medium))
                    .foregroundStyle(.blue)
                    .frame(width: 38, height: 38)
                VStack(alignment: .leading, spacing: 0) {
                Text("Water")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(.secondary)
                Text("\(summary.waterMilliliters) ml")
                        .font(.system(size: 20, weight: .heavy))
                        .foregroundStyle(.primary)
                }
                Spacer()
                Button(didLogWater ? "250 ml added" : "Log Water") {
                    onLogWater()
                    withAnimation(.easeOut(duration: 0.18)) {
                        didLogWater = true
                    }
                    Task {
                        try? await Task.sleep(for: .seconds(1.4))
                        await MainActor.run {
                            withAnimation(.easeOut(duration: 0.18)) {
                                didLogWater = false
                            }
                        }
                    }
                }
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(didLogWater ? FuelFitTheme.accent : .primary)
                .frame(width: 118, height: 46)
                .background(FuelFitTheme.surface, in: Capsule())
                .overlay(Capsule().stroke(didLogWater ? FuelFitTheme.accent.opacity(0.45) : Color.primary.opacity(0.10), lineWidth: 1.2))
            }
            .padding(.horizontal, 18)
            .frame(maxWidth: .infinity, minHeight: 62)
            .background(FuelFitTheme.surface, in: RoundedRectangle(cornerRadius: 28, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 28, style: .continuous)
                    .stroke(Color.primary.opacity(0.06), lineWidth: 1)
            }
        }
        .padding(.horizontal, 1)
        .padding(.vertical, 10)
        .background(Color.clear)
    }

    private var connectHealthCard: some View {
        VStack(spacing: 10) {
            Spacer(minLength: 0)
            Image(systemName: "heart.fill")
                .font(.system(size: 26, weight: .semibold))
                .foregroundStyle(LinearGradient(colors: [.pink, .red], startPoint: .topLeading, endPoint: .bottomTrailing))
                .frame(width: 50, height: 50)
                .background(Color.black.opacity(0.035), in: RoundedRectangle(cornerRadius: 17, style: .continuous))
            VStack(spacing: 2) {
                Text("Connect Apple Health")
                    .font(.system(size: 15, weight: .semibold))
                    .multilineTextAlignment(.center)
                Text("Track your steps")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(.secondary)
            }
            if let errorMessage {
                Text(errorMessage)
                    .font(.footnote)
                    .foregroundStyle(.red)
                    .multilineTextAlignment(.center)
            }
            Button {
                onConnect()
            } label: {
                Text(isLoading ? "Connecting..." : "Connect")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(FuelFitTheme.canvas)
                    .frame(width: 118, height: 42)
                    .background(Color.primary, in: Capsule())
            }
            .buttonStyle(.plain)
            .disabled(isLoading || healthState.authorization == .unavailable)
            Spacer(minLength: 0)
        }
        .frame(maxWidth: .infinity, minHeight: 174)
        .padding(12)
        .background(FuelFitTheme.surface, in: RoundedRectangle(cornerRadius: 28, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .stroke(Color.primary.opacity(0.06), lineWidth: 1)
        }
    }

    private var stepsCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Steps")
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(.secondary)
            HStack(alignment: .firstTextBaseline, spacing: 4) {
                Text("\(summary.healthSteps ?? 0)")
                    .font(.system(size: 26, weight: .heavy))
                Text("/10,000")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(.secondary)
            }
            Spacer()
            ZStack {
                Circle().stroke(Color(red: 0.94, green: 0.94, blue: 0.98), lineWidth: 10)
                Circle()
                    .trim(from: 0, to: min(1, Double(summary.healthSteps ?? 0) / 10_000))
                    .stroke(Color.primary, style: StrokeStyle(lineWidth: 10, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                Image(systemName: "figure.walk")
                    .font(.system(size: 25, weight: .semibold))
            }
            .frame(width: 82, height: 82)
            .frame(maxWidth: .infinity, alignment: .center)
            Spacer(minLength: 0)
        }
        .frame(maxWidth: .infinity, minHeight: 174, alignment: .leading)
        .padding(14)
        .background(FuelFitTheme.surface, in: RoundedRectangle(cornerRadius: 28, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .stroke(Color.primary.opacity(0.06), lineWidth: 1)
        }
    }

    private var burnedCard: some View {
        VStack(alignment: .leading, spacing: 9) {
            Text("Calories burned")
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(.secondary)
            HStack(alignment: .firstTextBaseline, spacing: 4) {
                Text("\(summary.activeEnergy ?? summary.caloriesBurned)")
                    .font(.system(size: 26, weight: .semibold))
                Text("cal")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(.secondary)
            }
            HealthBurnRow(symbol: "figure.walk", title: "Steps", calories: summary.activeEnergy ?? 0)
            HealthBurnRow(symbol: "heart.fill", title: "Running", calories: healthState.recentWorkouts.first?.calories ?? 0)
            HealthBurnRow(symbol: "heart.fill", title: "Running", calories: healthState.recentWorkouts.dropFirst().first?.calories ?? 0)
            Spacer(minLength: 0)
        }
        .frame(maxWidth: .infinity, minHeight: 174, alignment: .leading)
        .padding(14)
        .background(FuelFitTheme.surface, in: RoundedRectangle(cornerRadius: 28, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .stroke(Color.primary.opacity(0.06), lineWidth: 1)
        }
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

private struct HealthBurnRow: View {
    let symbol: String
    let title: String
    let calories: Int

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: symbol)
                .font(.headline.weight(.medium))
                .foregroundStyle(symbol == "heart.fill" ? .pink : .primary)
                .frame(width: 26)
            VStack(alignment: .leading, spacing: 0) {
                Text(title)
                    .font(.system(size: 15, weight: .semibold))
                Text("\(calories) cal")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(.secondary)
            }
        }
    }
}

private struct HealthConnectView: View {
    @Environment(\.dismiss) private var dismiss
    let onConnect: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Button {
                dismiss()
            } label: {
                Image(systemName: "arrow.left")
                    .font(.system(size: 24, weight: .black))
                    .foregroundStyle(.primary)
                    .frame(width: 66, height: 66)
                    .background(FuelFitTheme.surface, in: Circle())
                    .shadow(color: .black.opacity(0.06), radius: 14, x: 0, y: 8)
            }
            .buttonStyle(.plain)
            .padding(.top, 46)
            .padding(.leading, 30)

            Spacer(minLength: 24)

            Image("WalkingHealth")
                .resizable()
                .scaledToFit()
                .frame(maxWidth: 560)
                .frame(maxWidth: .infinity)
                .padding(.horizontal, 30)
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 14) {
                Text("Sync to Apple Health")
                    .font(.system(size: 43, weight: .black))
                    .foregroundStyle(.primary)
                    .minimumScaleFactor(0.7)
                Text("Sync calories, macros and daily activity from FuelFit to Apple Health.")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.horizontal, 30)
            .padding(.top, 28)

            Spacer()

            Button {
                onConnect()
                dismiss()
            } label: {
                Text("Connect")
                    .font(.system(size: 22, weight: .black))
                    .foregroundStyle(FuelFitTheme.canvas)
                    .frame(maxWidth: .infinity, minHeight: 76)
                    .background(Color.primary, in: Capsule())
            }
            .buttonStyle(.plain)
            .padding(.horizontal, 30)
            .padding(.bottom, 38)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(FuelFitTheme.canvas.ignoresSafeArea())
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
        .background(FuelFitTheme.surface, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .shadow(color: Color.black.opacity(0.045), radius: 14, x: 0, y: 8)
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
