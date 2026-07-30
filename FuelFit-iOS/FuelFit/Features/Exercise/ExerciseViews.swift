import CoreLocation
import MapKit
import SwiftUI

struct LogExerciseView: View {
    var body: some View {
        FuelFitFlutterScreen(bottomPadding: 40) {
            FuelFitSectionHeader(title: "Log Exercise", subtitle: "Choose the same exercise paths from the Flutter app.")
            NavigationLink {
                RunWorkoutView(mode: .run)
            } label: {
                ExerciseChooserRow(title: "Run or Walk", subtitle: "GPS route, pace, calories, and Apple Health save", symbol: "figure.run")
            }
            NavigationLink {
                DescribeWorkoutView()
            } label: {
                ExerciseChooserRow(title: "Describe workout", subtitle: "Write your workout in text", symbol: "text.bubble")
            }
            NavigationLink {
                ManualCaloriesView()
            } label: {
                ExerciseChooserRow(title: "Manual calories", subtitle: "Enter exactly how many calories you burned", symbol: "flame")
            }
            NavigationLink {
                WeightLiftingView()
            } label: {
                ExerciseChooserRow(title: "Weight lifting", subtitle: "Duration and intensity estimate", symbol: "dumbbell")
            }
            NavigationLink {
                AddActivityView(day: .now)
            } label: {
                ExerciseChooserRow(title: "Activity catalogue", subtitle: "Search MET activities", symbol: "list.bullet.rectangle")
            }
        }
        .navigationTitle("Log Exercise")
        .navigationBarTitleDisplayMode(.inline)
    }
}

private struct ExerciseChooserRow: View {
    let title: String
    let subtitle: String
    let symbol: String

    var body: some View {
        FuelFitCardRow(title: title, subtitle: subtitle, symbol: symbol)
    }
}

struct AddActivityView: View {
    @Environment(AppModel.self) private var appModel
    let day: Date
    @State private var searchText = ""

    var body: some View {
        FuelFitFlutterScreen(bottomPadding: 40) {
            FuelFitSectionHeader(title: "Add Activity", subtitle: "Search by activity name or choose from recent.")
            searchField
            if !appModel.recentActivities().isEmpty {
                activityGroup("Recent", appModel.recentActivities())
            }
            activityGroup("Activities", appModel.activities(matching: searchText))
        }
        .navigationTitle("Add Activity")
        .navigationBarTitleDisplayMode(.inline)
    }

    private var searchField: some View {
        HStack(spacing: 14) {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(.secondary)
            TextField("Search activities", text: $searchText)
                .textInputAutocapitalization(.never)
        }
        .padding(14)
        .background(.regularMaterial, in: Capsule())
    }

    private func activityGroup(_ title: String, _ activities: [PhysicalActivity]) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title)
                .font(.headline)
                .foregroundStyle(.secondary)
                .padding(.horizontal, 4)
            if activities.isEmpty {
                FuelFitPlaceholderCard(title: "No activities found", message: "Try another search term.", symbol: "figure.run")
            } else {
                ForEach(activities) { activity in
                    NavigationLink {
                        ActivityDetailView(activity: activity, day: day)
                    } label: {
                        ActivityCard(activity: activity)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }
}

private struct ActivityCard: View {
    let activity: PhysicalActivity

    var body: some View {
        FuelFitCardRow(
            title: activity.name,
            subtitle: "\(activity.category) · MET \(String(format: "%.1f", activity.met))",
            symbol: activity.symbol
        )
    }
}

struct ActivityDetailView: View {
    @Environment(AppModel.self) private var appModel
    @Environment(\.dismiss) private var dismiss
    let activity: PhysicalActivity
    let day: Date

    @State private var duration = 30.0

    private var calories: Double {
        METCalc.totalBurnedKcal(user: appModel.snapshot.user, mets: activity.met, durationMinutes: duration)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                FuelFitGlassCard {
                    VStack(alignment: .leading, spacing: 10) {
                        Image(systemName: activity.symbol)
                            .font(.largeTitle)
                        Text(activity.name)
                            .font(.largeTitle.bold())
                        Text(activity.description)
                            .foregroundStyle(.secondary)
                        Text("MET \(String(format: "%.1f", activity.met))")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(FuelFitTheme.accent)
                    }
                }

                FuelFitGlassCard {
                    VStack(alignment: .leading, spacing: 14) {
                        Text("Duration")
                            .font(.headline)
                        Stepper("\(Int(duration)) minutes", value: $duration, in: 1...360, step: 5)
                        Text("\(Int(calories.rounded())) kcal")
                            .font(.system(.largeTitle, design: .rounded).weight(.black))
                            .monospacedDigit()
                    }
                }
            }
            .padding(16)
            .padding(.bottom, 90)
        }
        .background(FuelFitTheme.flutterCanvas)
        .navigationTitle("Activity")
        .safeAreaInset(edge: .bottom) {
            Button {
                appModel.logPhysicalActivity(activity, durationMinutes: duration, date: day)
                FuelFitHaptics.success()
                dismiss()
            } label: {
                Text("Log Activity")
                    .frame(maxWidth: .infinity, minHeight: 54)
            }
            .buttonStyle(FuelFitPrimaryPillButtonStyle())
            .padding()
            .background(.regularMaterial)
        }
    }
}

struct ManualCaloriesView: View {
    @Environment(AppModel.self) private var appModel
    @Environment(\.dismiss) private var dismiss
    @State private var calories = ""

    var body: some View {
        Form {
            Section {
                TextField("Calories burned", text: $calories)
                    .keyboardType(.numberPad)
            } header: {
                Text("Enter calories burned")
            } footer: {
                Text("Enter exactly how many calories you burned during your workout.")
            }
        }
        .navigationTitle("Manual")
        .safeAreaInset(edge: .bottom) {
            workoutSaveButton(title: "Continue", disabled: Int(calories) == nil || (Int(calories) ?? 0) <= 0) {
                Task {
                    await appModel.logWorkoutSummary(type: "Manual", calories: Int(calories) ?? 0, durationMinutes: 30)
                    FuelFitHaptics.success()
                    dismiss()
                }
            }
        }
    }
}

struct DescribeWorkoutView: View {
    @Environment(AppModel.self) private var appModel
    @Environment(\.dismiss) private var dismiss
    @State private var description = ""
    @State private var calories = "100"

    var body: some View {
        Form {
            Section("Describe your workout") {
                TextEditor(text: $description)
                    .frame(minHeight: 140)
                TextField("Estimated calories burned", text: $calories)
                    .keyboardType(.numberPad)
            }
        }
        .navigationTitle("Describe")
        .safeAreaInset(edge: .bottom) {
            workoutSaveButton(title: "Save Workout", disabled: description.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty) {
                Task {
                    await appModel.logWorkoutSummary(type: description, calories: Int(calories) ?? 100, durationMinutes: 30)
                    FuelFitHaptics.success()
                    dismiss()
                }
            }
        }
    }
}

struct WeightLiftingView: View {
    @Environment(AppModel.self) private var appModel
    @Environment(\.dismiss) private var dismiss
    @State private var duration = 30
    @State private var intensity = 1

    private let intensities = ["High", "Medium", "Low"]
    private var calories: Int {
        let perMinute = [8.0, 6.0, 3.0][intensity]
        return Int((Double(duration) * perMinute).rounded())
    }

    var body: some View {
        Form {
            Section("Weight lifting") {
                Picker("Intensity", selection: $intensity) {
                    ForEach(0..<intensities.count, id: \.self) { index in
                        Text(intensities[index]).tag(index)
                    }
                }
                .pickerStyle(.segmented)
                Stepper("\(duration) minutes", value: $duration, in: 5...180, step: 5)
                Text("\(calories) Cals")
                    .font(.largeTitle.bold())
                    .monospacedDigit()
            }
        }
        .navigationTitle("Weight lifting")
        .safeAreaInset(edge: .bottom) {
            workoutSaveButton(title: "Save Workout") {
                Task {
                    await appModel.logWorkoutSummary(type: "Weight lifting", calories: calories, durationMinutes: duration)
                    FuelFitHaptics.success()
                    dismiss()
                }
            }
        }
    }
}

struct RunWorkoutView: View {
    @Environment(AppModel.self) private var appModel
    @Environment(\.dismiss) private var dismiss
    @StateObject private var tracker = RunLocationTracker()
    @State private var liveActivityService = RunLiveActivityService()
    @State var mode: RunTrackingMode
    @State private var startDate: Date?
    @State private var elapsed: TimeInterval = 0
    @State private var timer: Timer?
    @State private var showingSummary = false

    private var calories: Int {
        let distanceKm = tracker.distanceMeters / 1000
        if distanceKm > 0.05 {
            return Int((distanceKm * (mode == .run ? 60 : 35)).rounded())
        }
        return elapsed > 60 ? Int((elapsed / 60 * (mode == .run ? 10 : 4)).rounded()) : 0
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 18) {
                Picker("Mode", selection: $mode) {
                    ForEach(RunTrackingMode.allCases) { mode in
                        Text(mode.rawValue.capitalized).tag(mode)
                    }
                }
                .pickerStyle(.segmented)

                runMap
                statsGrid
                healthImportCard
                runControls
            }
            .padding(16)
            .padding(.bottom, 40)
        }
        .background(FuelFitTheme.flutterCanvas)
        .navigationTitle(mode == .run ? "Run" : "Walk")
        .onDisappear { timer?.invalidate() }
        .sheet(isPresented: $showingSummary) {
            WorkoutSummarySheet(
                title: mode == .run ? "Run Summary" : "Walk Summary",
                calories: calories,
                duration: elapsed,
                distanceMeters: tracker.distanceMeters,
                pace: paceString
            ) {
                Task {
                    let session = RunSessionRecord(
                        id: tracker.runId,
                        mode: mode,
                        startedAt: startDate ?? .now,
                        endedAt: .now,
                        durationSeconds: elapsed,
                        distanceMeters: tracker.distanceMeters,
                        calories: calories,
                        paceSecondsPerKm: paceSecondsPerKm,
                        isSyncedToHealth: true,
                        syncError: nil
                    )
                    appModel.saveRunSession(session, points: tracker.points)
                    await appModel.writeWorkoutToHealth(type: mode == .run ? "Run" : "Walk", calories: calories, durationMinutes: max(1, Int(elapsed / 60)), end: .now)
                    appModel.logActivity(name: mode == .run ? "Run" : "Walk", duration: max(1, elapsed / 60), burnedKcal: Double(calories), met: mode == .run ? 9.8 : 3.5)
                    FuelFitHaptics.medium()
                    FuelFitHaptics.success()
                    dismiss()
                }
            }
        }
    }

    private var runMap: some View {
        let coordinates = tracker.points.map { CLLocationCoordinate2D(latitude: $0.latitude, longitude: $0.longitude) }
        return Map {
            if coordinates.count > 1 {
                MapPolyline(coordinates: coordinates)
                    .stroke(FuelFitTheme.accent, lineWidth: 5)
            }
        }
        .frame(height: 280)
        .clipShape(RoundedRectangle(cornerRadius: 26, style: .continuous))
        .overlay(alignment: .bottomLeading) {
            Text(tracker.locationError ?? (tracker.locationReady ? "GPS ready" : "Enable Location Services to track your route."))
                .font(.caption.weight(.semibold))
                .padding(10)
                .background(.regularMaterial, in: Capsule())
                .padding(12)
        }
    }

    private var statsGrid: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
            RunStat(title: "Duration", value: formatDuration(elapsed), symbol: "timer")
            RunStat(title: "Distance", value: "\(String(format: "%.2f", tracker.distanceMeters / 1000)) km", symbol: "point.topleft.down.curvedto.point.bottomright.up")
            RunStat(title: "Pace", value: paceString, symbol: "speedometer")
            RunStat(title: "Calories", value: "\(calories)", symbol: "flame")
        }
    }

    private var healthImportCard: some View {
        FuelFitGlassCard {
            VStack(alignment: .leading, spacing: 10) {
                Text("Synced from Apple Health")
                    .font(.headline)
                Text("Connect Apple Health to read recent runs and walks from other apps, then save FuelFit workouts back when you finish.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Button("Connect / Refresh") {
                    Task { await appModel.requestHealthKit() }
                }
                .buttonStyle(.bordered)
                .tint(.primary)
            }
        }
    }

    private var runControls: some View {
        HStack(spacing: 12) {
            if tracker.isTracking {
                Button(tracker.isPaused ? "Resume" : "Pause", systemImage: tracker.isPaused ? "play.fill" : "pause.fill") {
                    tracker.togglePause()
                    tracker.isPaused ? timer?.invalidate() : startTimer()
                    FuelFitHaptics.selection()
                    updateLiveActivity()
                }
                .buttonStyle(.bordered)
                .tint(.primary)
                Button("End", systemImage: "stop.fill", role: .destructive) {
                    tracker.stop()
                    timer?.invalidate()
                    FuelFitHaptics.heavy()
                    Task { await liveActivityService.end() }
                    showingSummary = true
                }
                .buttonStyle(.borderedProminent)
                .tint(.primary)
            } else {
                Button("Start", systemImage: "play.fill") {
                    startDate = .now
                    elapsed = 0
                    tracker.start(mode: mode)
                    startTimer()
                    FuelFitHaptics.heavy()
                    Task {
                        await liveActivityService.start(
                            mode: mode,
                            distanceMeters: tracker.distanceMeters,
                            elapsed: elapsed,
                            pace: paceString,
                            calories: calories
                        )
                    }
                }
                .buttonStyle(.borderedProminent)
                .tint(.primary)
            }
        }
        .frame(maxWidth: .infinity)
    }

    private var paceSecondsPerKm: Double? {
        let km = tracker.distanceMeters / 1000
        guard km > 0 else { return nil }
        return elapsed / km
    }

    private var paceString: String {
        guard let paceSecondsPerKm else { return "--" }
        return formatDuration(paceSecondsPerKm) + " /km"
    }

    private func startTimer() {
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { _ in
            Task { @MainActor in
                elapsed += 1
                updateLiveActivity()
            }
        }
    }

    private func updateLiveActivity() {
        Task {
            await liveActivityService.update(
                mode: mode,
                distanceMeters: tracker.distanceMeters,
                elapsed: elapsed,
                pace: paceString,
                calories: calories,
                isPaused: tracker.isPaused
            )
        }
    }

    private func formatDuration(_ seconds: TimeInterval) -> String {
        let total = Int(seconds)
        let hours = total / 3600
        let minutes = (total / 60) % 60
        let secs = total % 60
        return hours > 0 ? "\(hours):\(String(format: "%02d", minutes)):\(String(format: "%02d", secs))" : "\(minutes):\(String(format: "%02d", secs))"
    }
}

private struct RunStat: View {
    let title: String
    let value: String
    let symbol: String

    var body: some View {
        FuelFitGlassCard {
            VStack(alignment: .leading, spacing: 8) {
                Image(systemName: symbol)
                Text(value).font(.title2.bold()).monospacedDigit()
                Text(title).font(.caption.weight(.semibold)).foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

private struct WorkoutSummarySheet: View {
    let title: String
    let calories: Int
    let duration: TimeInterval
    let distanceMeters: Double
    let pace: String
    let onSave: () -> Void

    var body: some View {
        NavigationStack {
            VStack(spacing: 18) {
                Text("Your workout burned")
                    .font(.headline)
                    .foregroundStyle(.secondary)
                Text("\(calories) Cals")
                    .font(.system(size: 52, weight: .black, design: .rounded))
                RunStat(title: "Distance", value: "\(String(format: "%.2f", distanceMeters / 1000)) km", symbol: "point.topleft.down.curvedto.point.bottomright.up")
                RunStat(title: "Pace", value: pace, symbol: "speedometer")
                Button("Save Workout", action: onSave)
                    .buttonStyle(.borderedProminent)
                    .tint(.primary)
                    .clipShape(Capsule())
                    .frame(minHeight: 54)
            }
            .padding(20)
            .navigationTitle(title)
        }
    }
}

@MainActor
private func workoutSaveButton(title: String, disabled: Bool = false, action: @escaping () -> Void) -> some View {
    Button(action: action) {
        Text(title)
            .frame(maxWidth: .infinity, minHeight: 52)
    }
    .disabled(disabled)
    .buttonStyle(.borderedProminent)
    .tint(.primary)
    .clipShape(Capsule())
    .padding()
    .background(.regularMaterial)
}

final class RunLocationTracker: NSObject, ObservableObject, CLLocationManagerDelegate {
    @Published var isTracking = false
    @Published var isPaused = false
    @Published var locationReady = false
    @Published var locationError: String?
    @Published var distanceMeters = 0.0
    @Published var points: [RunPointRecord] = []

    let runId = UUID()
    private let manager = CLLocationManager()
    private var lastLocation: CLLocation?

    override init() {
        super.init()
        manager.delegate = self
        manager.activityType = .fitness
        manager.desiredAccuracy = kCLLocationAccuracyBest
        manager.pausesLocationUpdatesAutomatically = false
    }

    func start(mode: RunTrackingMode) {
        switch manager.authorizationStatus {
        case .notDetermined:
            manager.requestWhenInUseAuthorization()
        case .restricted, .denied:
            locationError = "Location permission denied."
            locationReady = false
        case .authorizedAlways, .authorizedWhenInUse:
            locationError = nil
            locationReady = true
            isTracking = true
            manager.allowsBackgroundLocationUpdates = manager.authorizationStatus == .authorizedAlways
            if manager.authorizationStatus == .authorizedWhenInUse {
                manager.requestAlwaysAuthorization()
            }
            manager.startUpdatingLocation()
        @unknown default:
            locationError = "Location authorization unavailable."
        }
    }

    func togglePause() {
        isPaused.toggle()
        isPaused ? manager.stopUpdatingLocation() : manager.startUpdatingLocation()
    }

    func stop() {
        isTracking = false
        isPaused = false
        manager.stopUpdatingLocation()
    }

    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        if manager.authorizationStatus == .authorizedAlways || manager.authorizationStatus == .authorizedWhenInUse {
            locationReady = true
            locationError = nil
            manager.allowsBackgroundLocationUpdates = manager.authorizationStatus == .authorizedAlways
            if manager.authorizationStatus == .authorizedWhenInUse {
                manager.requestAlwaysAuthorization()
            }
            if isTracking { manager.startUpdatingLocation() }
        }
    }

    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        locationError = error.localizedDescription
        locationReady = false
    }

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard isTracking, !isPaused else { return }
        for location in locations {
            if let lastLocation {
                distanceMeters += max(0, location.distance(from: lastLocation))
            }
            lastLocation = location
            points.append(RunPointRecord(runId: runId, latitude: location.coordinate.latitude, longitude: location.coordinate.longitude, altitude: location.altitude, timestamp: location.timestamp))
        }
    }
}
