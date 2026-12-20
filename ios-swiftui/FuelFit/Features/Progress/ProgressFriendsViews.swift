import Charts
import SwiftUI

struct ProgressFeatureView: View {
    @Environment(AppModel.self) private var appModel
    @State private var profile = ProfileStore()
    @State private var range: ProgressRange = .week

    private var days: [DaySnapshot] {
        let count = range.dayCount
        return (0..<count).compactMap { offset in
            Calendar.current.date(byAdding: .day, value: -offset, to: Date.now.startOfDay)
        }
        .reversed()
        .map { appModel.snapshotForDay($0) }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    FuelFitSectionHeader(title: "Progress", subtitle: "Your streaks, weight, calories, energy, and body insights.")
                    progressHeroGrid
                    Picker("Range", selection: $range) {
                        ForEach(ProgressRange.allCases) { range in
                            Text(range.title).tag(range)
                        }
                    }
                    .pickerStyle(.segmented)

                    currentWeightCard
                    weightTrendCard
                    weightProgressCard
                    weightChangesCard
                    progressPhotosCard
                    caloriesChartCard
                    weeklyEnergyCard
                    expenditureChangesCard
                    bmiCard
                    goalInsightCard
                    historyCard
                }
                .padding(16)
                .padding(.bottom, 90)
            }
            .background(FuelFitTheme.flutterCanvas)
            .navigationTitle("Progress")
        }
    }

    private var progressHeroGrid: some View {
        HStack(spacing: 10) {
            FuelFitStatTile(
                title: "Day streak",
                value: "\(appModel.dailySummary.streakDays)",
                caption: "days in a row",
                symbol: "flame",
                isAccent: appModel.dailySummary.streakDays > 0
            )
            FuelFitStatTile(
                title: "Badges",
                value: "\(badgeCount)",
                caption: "earned so far",
                symbol: "medal",
                isAccent: badgeCount > 0
            )
        }
    }

    private var currentWeightCard: some View {
        FuelFitGlassCard {
            VStack(alignment: .leading, spacing: 12) {
                Text("Current weight")
                    .font(.headline)
                HStack(alignment: .firstTextBaseline) {
                    Text(String(format: "%.1f", profile.currentWeightKilograms ?? appModel.snapshot.user.weightKG))
                        .font(.system(size: 52, weight: .black, design: .rounded))
                        .monospacedDigit()
                    Text("kg")
                        .font(.title3.weight(.semibold))
                        .foregroundStyle(.secondary)
                }
                Text(weightDeltaText)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(weightDeltaColor)
            }
        }
    }

    private var weightTrendCard: some View {
        FuelFitGlassCard {
            VStack(alignment: .leading, spacing: 12) {
                Text("Weight trend")
                    .font(.headline)
                if profile.weightEntries.isEmpty {
                    ContentUnavailableView("No weight history", systemImage: "scalemass", description: Text("Add weight entries from Profile to see your trend."))
                        .frame(minHeight: 170)
                } else {
                    Chart(profile.weightEntries.sorted { $0.date < $1.date }) { entry in
                        LineMark(x: .value("Date", entry.date), y: .value("Weight", entry.kilograms))
                            .foregroundStyle(FuelFitTheme.accent)
                        PointMark(x: .value("Date", entry.date), y: .value("Weight", entry.kilograms))
                    }
                    .frame(height: 190)
                    Text("Latest: \(String(format: "%.1f", profile.currentWeightKilograms ?? 0)) kg")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.secondary)
                }
            }
        }
    }

    private var weightProgressCard: some View {
        let start = profile.weightEntries.sorted { $0.date < $1.date }.first?.kilograms ?? appModel.snapshot.user.weightKG
        let current = profile.currentWeightKilograms ?? appModel.snapshot.user.weightKG
        let change = current - start
        let progress = min(1, abs(change) / max(abs(start * 0.08), 1))
        return FuelFitGlassCard {
            VStack(alignment: .leading, spacing: 14) {
                Text("Weight Progress")
                    .font(.headline)
                ZStack(alignment: .leading) {
                    Capsule().fill(.primary.opacity(0.08)).frame(height: 12)
                    Capsule().fill(FuelFitTheme.accent).frame(maxWidth: .infinity).scaleEffect(x: progress, y: 1, anchor: .leading).frame(height: 12)
                }
                HStack {
                    Label(String(format: "%.1f kg start", start), systemImage: "flag")
                    Spacer()
                    Label(String(format: "%.1f kg now", current), systemImage: "scalemass")
                }
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)
            }
        }
    }

    private var weightChangesCard: some View {
        let entries = profile.weightEntries.sorted { $0.date < $1.date }
        let first = entries.first?.kilograms ?? appModel.snapshot.user.weightKG
        let last = entries.last?.kilograms ?? appModel.snapshot.user.weightKG
        return FuelFitGlassCard {
            VStack(alignment: .leading, spacing: 12) {
                Text("Weight changes")
                    .font(.headline)
                HStack(spacing: 10) {
                    FuelFitStatTile(title: "Total", value: String(format: "%+.1f", last - first), caption: "kg", symbol: "arrow.up.arrow.down")
                    FuelFitStatTile(title: "Records", value: "\(entries.count)", caption: "entries", symbol: "list.bullet.rectangle")
                }
            }
        }
    }

    private var progressPhotosCard: some View {
        FuelFitPlaceholderCard(
            title: "Progress Photos",
            message: "The Flutter card is represented here; final camera/gallery photo timeline polish needs the iPhone pass.",
            symbol: "photo.on.rectangle"
        )
    }

    private var caloriesChartCard: some View {
        FuelFitGlassCard {
            VStack(alignment: .leading, spacing: 12) {
                Text("Daily calories")
                    .font(.headline)
                Chart(days, id: \.day) { day in
                    BarMark(x: .value("Day", day.day, unit: .day), y: .value("Calories", day.trackedDay.caloriesTracked))
                        .foregroundStyle(FuelFitTheme.accent)
                    RuleMark(y: .value("Goal", day.trackedDay.calorieGoal))
                        .foregroundStyle(.secondary)
                        .lineStyle(StrokeStyle(lineWidth: 1, dash: [5]))
                }
                .frame(height: 190)
                ProgressLegend(consumed: true)
            }
        }
    }

    private var weeklyEnergyCard: some View {
        FuelFitGlassCard {
            VStack(alignment: .leading, spacing: 12) {
                Text("Weekly energy")
                    .font(.headline)
                Chart(days, id: \.day) { day in
                    AreaMark(x: .value("Day", day.day, unit: .day), y: .value("Burned", day.activities.reduce(0) { $0 + $1.burnedKcal }))
                        .foregroundStyle(FuelFitTheme.accent.opacity(0.35))
                    LineMark(x: .value("Day", day.day, unit: .day), y: .value("Burned", day.activities.reduce(0) { $0 + $1.burnedKcal }))
                        .foregroundStyle(.primary)
                }
                .frame(height: 180)
            }
        }
    }

    private var expenditureChangesCard: some View {
        let burned = days.map { $0.activities.reduce(0) { $0 + $1.burnedKcal } }
        let average = burned.isEmpty ? 0 : burned.reduce(0, +) / Double(burned.count)
        let latest = burned.last ?? 0
        return FuelFitGlassCard {
            VStack(alignment: .leading, spacing: 12) {
                Text("Expenditure changes")
                    .font(.headline)
                HStack(spacing: 10) {
                    FuelFitStatTile(title: "Average", value: "\(Int(average.rounded()))", caption: "kcal burned", symbol: "bolt.heart")
                    FuelFitStatTile(title: "Latest", value: "\(Int(latest.rounded()))", caption: "kcal burned", symbol: "figure.run")
                }
            }
        }
    }

    private var bmiCard: some View {
        let weight = profile.currentWeightKilograms ?? appModel.snapshot.user.weightKG
        let height = appModel.snapshot.user.heightCM
        let bmi = weight / pow(height / 100, 2)
        return FuelFitGlassCard {
            VStack(alignment: .leading, spacing: 16) {
                Text("Your BMI")
                    .font(.headline)
                HStack(alignment: .firstTextBaseline) {
                    Text(String(format: "%.1f", bmi))
                        .font(.system(size: 48, weight: .black, design: .rounded))
                    Text(bmiStatus(bmi).title)
                        .font(.title3.bold())
                        .foregroundStyle(bmiStatus(bmi).color)
                }
                ProgressView(value: min(max(bmi, 12), 40), total: 40)
                    .tint(bmiStatus(bmi).color)
                HStack {
                    BMILabel("Under", range: "<18.5", color: .blue)
                    BMILabel("Healthy", range: "18.5-24.9", color: FuelFitTheme.accent)
                    BMILabel("Over", range: "25-29.9", color: .orange)
                    BMILabel("Obese", range: ">30", color: .red)
                }
            }
        }
    }

    private var goalInsightCard: some View {
        let inside = days.filter { $0.trackedDay.isInsideFlutterGoalRange }.count
        return FuelFitGlassCard {
            VStack(alignment: .leading, spacing: 10) {
                Text("Goal insight")
                    .font(.headline)
                Text("\(inside) of \(days.count) days inside your calorie target range.")
                    .font(.title3.bold())
                Text("Flutter considers a day on-track when it is not more than 500 kcal over goal and not more than 1000 kcal under goal.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
    }

    private var historyCard: some View {
        FuelFitGlassCard {
            VStack(alignment: .leading, spacing: 10) {
                Text("History")
                    .font(.headline)
                ForEach(days.suffix(7), id: \.day) { day in
                    HStack {
                        Text(day.day, format: .dateTime.weekday(.abbreviated).month().day())
                        Spacer()
                        Text("\(Int(day.trackedDay.caloriesTracked.rounded())) / \(Int(day.trackedDay.calorieGoal.rounded())) kcal")
                            .font(.subheadline.monospacedDigit())
                    }
                    .padding(.vertical, 4)
                }
            }
        }
    }

    private func bmiStatus(_ bmi: Double) -> (title: String, color: Color) {
        if bmi < 18.5 { return ("Underweight", .blue) }
        if bmi < 25 { return ("Healthy", FuelFitTheme.accent) }
        if bmi < 30 { return ("Overweight", .orange) }
        return ("Obese", .red)
    }

    private var badgeCount: Int {
        var count = 0
        if appModel.dailySummary.streakDays >= 3 { count += 1 }
        if appModel.dailySummary.streakDays >= 7 { count += 1 }
        if !profile.weightEntries.isEmpty { count += 1 }
        if days.contains(where: { $0.trackedDay.isInsideFlutterGoalRange }) { count += 1 }
        return count
    }

    private var weightDeltaText: String {
        let entries = profile.weightEntries.sorted { $0.date < $1.date }
        guard let first = entries.first?.kilograms,
              let latest = entries.last?.kilograms,
              entries.count > 1 else {
            return "Add more weight entries to show change."
        }
        return String(format: "%+.1f kg since first entry", latest - first)
    }

    private var weightDeltaColor: Color {
        weightDeltaText.contains("+") ? .primary : FuelFitTheme.accent
    }
}

private enum ProgressRange: String, CaseIterable, Identifiable {
    case week
    case month
    case ninety

    var id: String { rawValue }
    var title: String {
        switch self {
        case .week: return "7D"
        case .month: return "30D"
        case .ninety: return "90D"
        }
    }
    var dayCount: Int {
        switch self {
        case .week: return 7
        case .month: return 30
        case .ninety: return 90
        }
    }
}

private struct ProgressLegend: View {
    let consumed: Bool

    var body: some View {
        HStack(spacing: 14) {
            Label("Consumed", systemImage: "square.fill")
                .foregroundStyle(FuelFitTheme.accent)
            Label("Goal", systemImage: "line.diagonal")
                .foregroundStyle(.secondary)
        }
        .font(.caption.weight(.semibold))
    }
}

private struct BMILabel: View {
    let title: String
    let range: String
    let color: Color

    init(_ title: String, range: String, color: Color) {
        self.title = title
        self.range = range
        self.color = color
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Circle().fill(color).frame(width: 8, height: 8)
            Text(title).font(.caption2.bold())
            Text(range).font(.caption2).foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct FriendsView: View {
    @Environment(AppModel.self) private var appModel
    @State private var query = ""
    @State private var backendResults: [FriendProfile] = []
    @State private var isSearching = false
    @State private var selectedProfile: FriendProfile?

    var body: some View {
        List {
            Section {
                FriendSearchField(query: $query)
                    .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16))
                    .listRowBackground(Color.clear)
            } header: {
                Text("Find people")
            } footer: {
                Text("Search FuelFit by username or name.")
            }

            if !trimmedQuery.isEmpty {
                Section("Search results") {
                    if isSearching {
                        HStack(spacing: 10) {
                            ProgressView()
                            Text("Searching FuelFit…")
                                .foregroundStyle(.secondary)
                        }
                    } else if let error = appModel.friendsErrorMessage {
                        Label(error, systemImage: "exclamationmark.triangle")
                            .foregroundStyle(.red)
                            .font(.subheadline)
                    } else if backendResults.isEmpty {
                        ContentUnavailableView(
                            "No users found",
                            systemImage: "person.crop.circle.badge.questionmark",
                            description: Text("Check the username and try again.")
                        )
                    } else {
                        ForEach(backendResults) { profile in
                            FriendRow(profile: profile) {
                                searchResultAction(for: profile)
                            }
                            .contentShape(Rectangle())
                            .onTapGesture { selectedProfile = profile }
                        }
                    }
                }
            }

            if !appModel.pendingFriendRequests().isEmpty {
                Section("Requests") {
                    ForEach(appModel.pendingFriendRequests()) { profile in
                        FriendRow(profile: profile, trailing: {
                            HStack(spacing: 8) {
                                Button("Accept") {
                                    appModel.acceptFriendRequest(profile: profile)
                                }
                                .buttonStyle(.glassProminent)
                                .tint(FuelFitTheme.accent)

                                Button("Reject", role: .destructive) {
                                    appModel.rejectFriendRequest(profile: profile)
                                }
                                .buttonStyle(.glass)
                            }
                        })
                    }
                }
            }

            Section("Friends") {
                if appModel.acceptedFriends().isEmpty {
                    ContentUnavailableView(
                        "No friends yet",
                        systemImage: "person.2",
                        description: Text("Use the search field above to find someone.")
                    )
                } else {
                    ForEach(appModel.acceptedFriends()) { profile in
                        FriendRow(profile: profile) {
                            Button("Remove", role: .destructive) {
                                appModel.removeFriend(profile: profile)
                            }
                            .buttonStyle(.glass)
                        }
                        .contentShape(Rectangle())
                        .onTapGesture { selectedProfile = profile }
                    }
                }
            }

            if !appModel.outgoingFriendRequests().isEmpty {
                Section("Sent requests") {
                    ForEach(appModel.outgoingFriendRequests()) { profile in
                        FriendRow(profile: profile) {
                            Text("Pending")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(FuelFitTheme.accent)
                        }
                    }
                }
            }
        }
        .listStyle(.insetGrouped)
        .scrollContentBackground(.hidden)
        .background(FuelFitTheme.canvas)
        .navigationTitle("Friends")
        .navigationBarTitleDisplayMode(.large)
        .toolbar(.visible, for: .navigationBar)
        .sheet(item: $selectedProfile) { profile in
            FriendProfileSheet(profile: profile)
        }
        .task {
            await appModel.refreshSupabaseSnapshot()
        }
        .task(id: query) {
            guard !trimmedQuery.isEmpty else {
                backendResults = []
                isSearching = false
                appModel.friendsErrorMessage = nil
                return
            }

            isSearching = true
            do {
                try await Task.sleep(for: .milliseconds(300))
            } catch {
                return
            }
            guard !Task.isCancelled else { return }
            backendResults = await appModel.searchBackendFriends(trimmedQuery)
            isSearching = false
        }
    }

    private var trimmedQuery: String {
        query.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    @ViewBuilder
    private func searchResultAction(for profile: FriendProfile) -> some View {
        switch appModel.friendStatus(for: profile) {
        case .some(.accepted):
            Label("Friend", systemImage: "checkmark")
                .font(.caption.weight(.semibold))
                .foregroundStyle(FuelFitTheme.accent)
        case .some(.pending):
            Text("Pending")
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)
        case .some(.rejected):
            Text("Unavailable")
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)
        case nil:
            Button("Add", systemImage: "person.badge.plus") {
                appModel.sendFriendRequest(to: profile)
            }
            .labelStyle(.titleOnly)
            .buttonStyle(.glassProminent)
            .tint(FuelFitTheme.accent)
        }
    }
}

private struct FriendSearchField: View {
    @Binding var query: String

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(.secondary)

            TextField("Search by username", text: $query)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .submitLabel(.search)

            if !query.isEmpty {
                Button {
                    query = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(.secondary)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Clear friend search")
            }
        }
        .padding(.horizontal, 15)
        .frame(minHeight: 48)
        .glassEffect(.regular.interactive(), in: Capsule())
    }
}

private struct FriendRow<Trailing: View>: View {
    let profile: FriendProfile
    let trailing: () -> Trailing

    init(profile: FriendProfile, @ViewBuilder trailing: @escaping () -> Trailing) {
        self.profile = profile
        self.trailing = trailing
    }

    var body: some View {
        HStack(spacing: 12) {
            Text(profile.displayName.prefix(2).uppercased())
                .font(.caption.bold())
                .foregroundStyle(.white)
                .frame(width: 44, height: 44)
                .background(FuelFitTheme.accent, in: Circle())
            VStack(alignment: .leading, spacing: 2) {
                Text(profile.displayName).font(.headline)
                Text("@\(profile.username) · \(profile.streakDays) day streak")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            trailing()
        }
        .padding(.vertical, 6)
    }
}

private struct FriendProfileSheet: View {
    let profile: FriendProfile

    var body: some View {
        NavigationStack {
            VStack(spacing: 18) {
                Text(profile.displayName.prefix(2).uppercased())
                    .font(.largeTitle.bold())
                    .foregroundStyle(.white)
                    .frame(width: 92, height: 92)
                    .background(FuelFitTheme.accent, in: Circle())
                Text(profile.displayName)
                    .font(.title.bold())
                Text("@\(profile.username)")
                    .foregroundStyle(.secondary)
                FuelFitGlassCard {
                    VStack(spacing: 10) {
                        HStack {
                            Text("Streak")
                            Spacer()
                            Text("\(profile.streakDays) days").font(.headline)
                        }
                        HStack {
                            Text("Calories")
                            Spacer()
                            Text(profile.sharedCalories.map { "\($0)" } ?? "Private").font(.headline)
                        }
                        HStack {
                            Text("Goal")
                            Spacer()
                            Text(profile.sharedGoal.map { "\($0)" } ?? "Private").font(.headline)
                        }
                    }
                }
                Spacer()
            }
            .padding(20)
            .navigationTitle("Profile")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}
