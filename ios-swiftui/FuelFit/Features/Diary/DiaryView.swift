import SwiftUI

struct DiaryView: View {
    @Environment(AppModel.self) private var appModel
    @State private var selectedDate = Date.now.startOfDay
    @State private var focusedMonth = Date.now.startOfDay
    @State private var showingAddMealType: IntakeType?
    @State private var isCalendarExpanded = false

    private let calendar = Calendar.current

    var body: some View {
        @Bindable var appModel = appModel
        let day = appModel.snapshotForDay(selectedDate)

        FuelFitFlutterScreen(bottomPadding: 120) {
            selectedDateHeader
            if isCalendarExpanded {
                calendarCard
            }
            dayInfo(day)
        }
        .navigationTitle("Diary")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Today") {
                    withAnimation(.snappy) {
                        selectedDate = Date.now.startOfDay
                        focusedMonth = Date.now.startOfDay
                        isCalendarExpanded.toggle()
                    }
                    FuelFitHaptics.selection()
                }
                .font(.headline.weight(.black))
                .foregroundStyle(FuelFitTheme.accent)
                .padding(.horizontal, 20)
                .padding(.vertical, 12)
                .background(FuelFitTheme.surface, in: Capsule())
            }
        }
        .fullScreenCover(item: $showingAddMealType) { type in
            NavigationStack {
                AddMealView(mealType: type, day: selectedDate)
            }
        }
    }

    private var selectedDateHeader: some View {
        Button {
            withAnimation(.snappy) {
                selectedDate = Date.now.startOfDay
                focusedMonth = Date.now.startOfDay
                isCalendarExpanded.toggle()
            }
            FuelFitHaptics.selection()
        } label: {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(selectedDate.isSameDay(as: .now) ? "Today" : selectedDate.formatted(.dateTime.weekday(.wide)))
                        .font(.title3.weight(.black))
                        .foregroundStyle(.primary)
                    Text(selectedDate, format: .dateTime.month(.wide).day().year())
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.secondary)
                }
                Spacer()
                Image(systemName: isCalendarExpanded ? "chevron.up" : "calendar")
                    .font(.headline.weight(.black))
                    .foregroundStyle(FuelFitTheme.accent)
                    .frame(width: 44, height: 44)
                    .background(FuelFitTheme.surface, in: Circle())
            }
            .padding(14)
            .background(FuelFitTheme.surface, in: FuelFitTheme.compactShape)
            .overlay { FuelFitTheme.compactShape.stroke(FuelFitTheme.flutterDivider, lineWidth: 1) }
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Open calendar")
    }

    private var calendarCard: some View {
        FuelFitGlassCard {
            VStack(spacing: 10) {
                HStack {
                    Button {
                        changeMonth(by: -1)
                    } label: {
                        Image(systemName: "chevron.left")
                            .frame(width: 30, height: 30)
                    }
                    .font(.system(size: 18, weight: .black))
                    .foregroundStyle(FuelFitTheme.accent)
                    .frame(width: 52, height: 52)
                    .background(FuelFitTheme.accent.opacity(0.16), in: Circle())
                    .buttonStyle(.plain)

                    Spacer()
                    Text(focusedMonth, format: .dateTime.month(.wide).year())
                        .font(.headline)
                    Spacer()

                    Button {
                        changeMonth(by: 1)
                    } label: {
                        Image(systemName: "chevron.right")
                            .frame(width: 30, height: 30)
                    }
                    .font(.system(size: 18, weight: .black))
                    .foregroundStyle(FuelFitTheme.accent)
                    .frame(width: 52, height: 52)
                    .background(FuelFitTheme.accent.opacity(0.16), in: Circle())
                    .buttonStyle(.plain)
                }

                weekdayHeader
                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 4), count: 7), spacing: 4) {
                    ForEach(monthDays, id: \.self) { date in
                        DiaryDayCell(
                            date: date,
                            isCurrentMonth: calendar.isDate(date, equalTo: focusedMonth, toGranularity: .month),
                            isSelected: calendar.isDate(date, inSameDayAs: selectedDate),
                            isToday: calendar.isDateInToday(date),
                            rating: rating(for: date)
                        ) {
                            selectedDate = date.startOfDay
                            focusedMonth = date.startOfDay
                            isCalendarExpanded = false
                            FuelFitHaptics.selection()
                        }
                    }
                }
            }
        }
    }

    private var weekdayHeader: some View {
        let symbols = calendar.shortWeekdaySymbols
        let mondayFirst = Array(symbols[1...]) + [symbols[0]]
        return HStack {
            ForEach(mondayFirst, id: \.self) { symbol in
                Text(symbol.prefix(1))
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity)
            }
        }
    }

    private func dayInfo(_ day: DaySnapshot) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(selectedDate, format: .dateTime.weekday(.wide).month(.wide).day().year())
                .font(.title2.bold())

            if day.intakes.isEmpty && day.activities.isEmpty && day.water.isEmpty {
                FuelFitPlaceholderCard(
                    title: "Nothing added",
                    message: "Meals, activities, and water for this day will appear here.",
                    symbol: "calendar.badge.plus"
                )
            } else {
                daySummaryCard(day.trackedDay)
            }

            activitySection(day.activities)
            mealSection(title: "Breakfast", type: .breakfast, items: intakes(day.intakes, matching: .breakfast))
            mealSection(title: "Lunch", type: .lunch, items: intakes(day.intakes, matching: .lunch))
            mealSection(title: "Dinner", type: .dinner, items: intakes(day.intakes, matching: .dinner))
            mealSection(title: "Snack", type: .snack, items: intakes(day.intakes, matching: .snack))
        }
    }

    private func daySummaryCard(_ tracked: TrackedDayRecord) -> some View {
        FuelFitGlassCard {
            VStack(alignment: .leading, spacing: 14) {
                HStack(alignment: .firstTextBaseline) {
                    Text("\(Int(max(0, tracked.caloriesTracked).rounded()))")
                        .font(.system(size: 42, weight: .black, design: .rounded))
                        .monospacedDigit()
                        .foregroundStyle(tracked.isInsideFlutterGoalRange ? FuelFitTheme.accent : .primary)
                    Text("/ \(Int(tracked.calorieGoal.rounded())) kcal")
                        .font(.headline)
                        .foregroundStyle(.secondary)
                }
                HStack(spacing: 10) {
                    diaryMacro("Carbs", value: tracked.carbsTracked, goal: tracked.carbsGoal)
                    diaryMacro("Fat", value: tracked.fatTracked, goal: tracked.fatGoal)
                    diaryMacro("Protein", value: tracked.proteinTracked, goal: tracked.proteinGoal)
                }
            }
        }
    }

    private func diaryMacro(_ title: String, value: Double?, goal: Double?) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(title)
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)
            Text("\(macro(value))/\(macro(goal))g")
                .font(.subheadline.bold())
                .monospacedDigit()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(10)
        .background(.primary.opacity(0.05), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
    }

    private func activitySection(_ activities: [UserActivityRecord]) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            DiarySectionHeader(title: "Activity", symbol: "figure.run", onAdd: {
                appModel.logActivity(name: "Manual workout", duration: 30, burnedKcal: METCalc.totalBurnedKcal(user: appModel.snapshot.user, mets: 6, durationMinutes: 30), met: 6, date: selectedDate)
            })
            if activities.isEmpty {
                EmptyDiaryRow(text: "No activity logged")
            } else {
                ForEach(activities) { activity in
                    HStack(spacing: 12) {
                        Image(systemName: "figure.run")
                            .frame(width: 42, height: 42)
                            .background(.primary.opacity(0.08), in: Circle())
                        VStack(alignment: .leading) {
                            Text(activity.name).font(.headline)
                            Text("\(Int(activity.duration.rounded())) min · \(activity.date.formatted(date: .omitted, time: .shortened))")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                        Spacer()
                        Text("\(Int(activity.burnedKcal.rounded())) kcal")
                            .font(.subheadline.bold())
                        Button("Delete", systemImage: "trash", role: .destructive) {
                            appModel.deleteActivity(activity.id)
                        }
                        .labelStyle(.iconOnly)
                    }
                    .padding(14)
                    .background(FuelFitTheme.surface, in: FuelFitTheme.compactShape)
                    .overlay { FuelFitTheme.compactShape.stroke(FuelFitTheme.flutterDivider, lineWidth: 1) }
                }
            }
        }
    }

    private func mealSection(title: String, type: IntakeType, items: [IntakeRecord]) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            DiarySectionHeader(title: title, symbol: type.displaySymbol) {
                showingAddMealType = type
            }
            if items.isEmpty {
                EmptyDiaryRow(text: "No \(title.lowercased()) logged")
            } else {
                ForEach(items) { intake in
                    NavigationLink {
                        MealDetailView(intake: intake)
                    } label: {
                        DiaryMealRow(intake: intake, canCopyToToday: !selectedDate.isSameDay(as: .now)) {
                            appModel.copyIntake(intake, to: .now)
                        } onDelete: {
                            appModel.deleteIntake(intake.id)
                        }
                    }
                    .buttonStyle(.plain)
                    .contextMenu {
                        if !selectedDate.isSameDay(as: .now) {
                            Button("Copy to today", action: { appModel.copyIntake(intake, to: .now) })
                        }
                        Button("Delete", role: .destructive, action: { appModel.deleteIntake(intake.id) })
                    }
                }
            }
        }
    }

    private var monthDays: [Date] {
        guard
            let monthInterval = calendar.dateInterval(of: .month, for: focusedMonth),
            let firstWeek = calendar.dateInterval(of: .weekOfMonth, for: monthInterval.start),
            let lastWeek = calendar.dateInterval(of: .weekOfMonth, for: calendar.date(byAdding: .day, value: -1, to: monthInterval.end) ?? monthInterval.end)
        else { return [] }

        var days: [Date] = []
        var cursor = firstWeek.start
        while cursor < lastWeek.end {
            days.append(cursor.startOfDay)
            cursor = calendar.date(byAdding: .day, value: 1, to: cursor) ?? cursor
            if days.count > 42 { break }
        }

        let weekdayOfFirst = calendar.component(.weekday, from: days.first ?? focusedMonth)
        if weekdayOfFirst == 1, let previousMonday = calendar.date(byAdding: .day, value: -6, to: days.first ?? focusedMonth) {
            days = (0..<6).compactMap { calendar.date(byAdding: .day, value: $0, to: previousMonday)?.startOfDay } + days
        }

        return Array(days.prefix(42))
    }

    private func rating(for date: Date) -> DiaryDayRating? {
        let snapshot = appModel.snapshotForDay(date)
        guard !snapshot.intakes.isEmpty || !snapshot.activities.isEmpty || !snapshot.water.isEmpty else { return nil }
        if snapshot.trackedDay.isInsideFlutterGoalRange { return .insideGoal }
        if snapshot.trackedDay.caloriesTracked > snapshot.trackedDay.calorieGoal { return .overGoal }
        return .underGoal
    }

    private func intakes(_ intakes: [IntakeRecord], matching type: IntakeType) -> [IntakeRecord] {
        intakes.filter { $0.type == type }.sorted { $0.dateTime > $1.dateTime }
    }

    private func macro(_ value: Double?) -> String {
        guard let value else { return "?" }
        return "\(Int(value.rounded(.down)))"
    }

    private func changeMonth(by value: Int) {
        focusedMonth = calendar.date(byAdding: .month, value: value, to: focusedMonth) ?? focusedMonth
        FuelFitHaptics.selection()
    }
}

private enum DiaryDayRating {
    case insideGoal
    case underGoal
    case overGoal

    var color: Color {
        switch self {
        case .insideGoal: return FuelFitTheme.accent
        case .underGoal: return .secondary
        case .overGoal: return .primary
        }
    }
}

private struct DiaryDayCell: View {
    let date: Date
    let isCurrentMonth: Bool
    let isSelected: Bool
    let isToday: Bool
    let rating: DiaryDayRating?
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Text("\(Calendar.current.component(.day, from: date))")
                    .font(.system(size: 14, weight: isSelected ? .black : .bold))
                    .foregroundStyle(textColor)
                    .frame(width: 34, height: 34)
                    .background(selectedBackground)
                    .overlay(dayRing)
            }
            .frame(maxWidth: .infinity, minHeight: 42)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(date.formatted(date: .complete, time: .omitted))
    }

    private var textColor: Color {
        if isSelected { return .white }
        return isCurrentMonth ? .primary : .secondary.opacity(0.55)
    }

    @ViewBuilder private var selectedBackground: some View {
        if isSelected {
            Circle().fill(FuelFitTheme.accent)
        }
    }

    @ViewBuilder private var dayRing: some View {
        if isToday && !isSelected {
            Circle().stroke(Color.black, lineWidth: 2)
        } else if rating != nil && !isSelected {
            Circle().stroke(FuelFitTheme.accent, lineWidth: 2.5)
        }
    }
}

private struct DiarySectionHeader: View {
    let title: String
    let symbol: String
    let onAdd: () -> Void

    var body: some View {
        HStack {
            Label(title, systemImage: symbol)
                .font(.headline)
            Spacer()
            Button("Add", systemImage: "plus", action: onAdd)
                .font(.subheadline.weight(.semibold))
        }
    }
}

private struct DiaryMealRow: View {
    let intake: IntakeRecord
    let canCopyToToday: Bool
    let onCopy: () -> Void
    let onDelete: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            FoodThumbnail(meal: intake.meal)
                .frame(width: 46, height: 46)
            VStack(alignment: .leading, spacing: 4) {
                Text(intake.meal.name ?? "Logged item")
                    .font(.headline)
                    .foregroundStyle(.primary)
                Text("\(Int(intake.amount.rounded())) \(intake.unit) · \(intake.dateTime.formatted(date: .omitted, time: .shortened))")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            Text("\(Int(intake.totalKcal.rounded())) kcal")
                .font(.subheadline.bold())
                .foregroundStyle(.primary)
            Menu {
                if canCopyToToday {
                    Button("Copy to today", action: onCopy)
                }
                Button("Delete", role: .destructive, action: onDelete)
            } label: {
                Image(systemName: "ellipsis")
                    .frame(width: 34, height: 34)
            }
        }
        .padding(14)
        .background(FuelFitTheme.surface, in: FuelFitTheme.compactShape)
        .overlay { FuelFitTheme.compactShape.stroke(FuelFitTheme.flutterDivider, lineWidth: 1) }
    }
}

private struct EmptyDiaryRow: View {
    let text: String

    var body: some View {
        FuelFitCardRow(title: text, subtitle: "Tap Add to create an entry", symbol: "plus.circle", trailing: nil)
    }
}
