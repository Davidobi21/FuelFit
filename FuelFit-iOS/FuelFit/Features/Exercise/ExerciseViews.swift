import Combine
import CoreLocation
import MapKit
import MediaPlayer
import SwiftUI
import UIKit

struct LogExerciseView: View {
    @Environment(\.dismiss) private var dismiss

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
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Close") { dismiss() }
            }
        }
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
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @StateObject private var tracker = RunLocationTracker()
    @StateObject private var music = WorkoutMusicController()
    @State private var liveActivityService = RunLiveActivityService()
    @State var mode: RunTrackingMode
    @State private var startDate: Date?
    @State private var elapsed: TimeInterval = 0
    @State private var timer: Timer?
    @State private var showingSummary = false
    @State private var countdown: Int?
    @State private var countdownTask: Task<Void, Never>?
    @State private var mapPosition: MapCameraPosition = .userLocation(
        followsHeading: false,
        fallback: .automatic
    )

    private var calories: Int {
        let distanceKm = tracker.distanceMeters / 1000
        if distanceKm > 0.05 {
            return Int((distanceKm * (mode == .run ? 60 : 35)).rounded())
        }
        return elapsed > 60 ? Int((elapsed / 60 * (mode == .run ? 10 : 4)).rounded()) : 0
    }

    var body: some View {
        ZStack {
            ScrollView {
                VStack(spacing: 18) {
                    Picker("Mode", selection: $mode) {
                        ForEach(RunTrackingMode.allCases) { mode in
                            Text(mode.rawValue.capitalized).tag(mode)
                        }
                    }
                    .pickerStyle(.segmented)
                    .disabled(tracker.isTracking || countdown != nil)

                    runMap
                    statsGrid
                    WorkoutMusicBar(music: music)
                    runControls
                }
                .padding(16)
                .padding(.bottom, 40)
            }
            .background(FuelFitTheme.flutterCanvas)

            if let countdown {
                RunCountdownView(value: countdown, reduceMotion: reduceMotion)
                    .transition(.opacity)
                    .zIndex(10)
            }
        }
        .navigationTitle(mode == .run ? "Run" : "Walk")
        .task {
            tracker.prepareForWorkout()
        }
        .onDisappear {
            timer?.invalidate()
            cancelCountdown()
            tracker.stopPreviewIfIdle()
        }
        .sheet(isPresented: $showingSummary) {
            WorkoutSummarySheet(
                title: mode == .run ? "Run Summary" : "Walk Summary",
                calories: calories,
                duration: elapsed,
                distanceMeters: tracker.distanceMeters,
                pace: paceString,
                points: tracker.points,
                music: music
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
        return Map(position: $mapPosition) {
            UserAnnotation()
            if coordinates.count > 1 {
                MapPolyline(coordinates: coordinates)
                    .stroke(FuelFitTheme.accent, lineWidth: 5)
            }
        }
        .mapStyle(.standard(elevation: .flat, emphasis: .muted))
        .mapControls {
            MapCompass()
            MapUserLocationButton()
        }
        .frame(height: 280)
        .clipShape(RoundedRectangle(cornerRadius: 26, style: .continuous))
        .accessibilityLabel("Workout route map showing your current location")
    }

    private var statsGrid: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
            RunStat(title: "Duration", value: formatDuration(elapsed), symbol: "timer")
            RunStat(title: "Distance", value: "\(String(format: "%.2f", tracker.distanceMeters / 1000)) km", symbol: "point.topleft.down.curvedto.point.bottomright.up")
            RunStat(title: "Pace", value: paceString, symbol: "speedometer")
            RunStat(title: "Calories", value: "\(calories)", symbol: "flame")
        }
    }

    private var runControls: some View {
        VStack(spacing: 10) {
            if let locationError = tracker.locationError {
                Label(locationError, systemImage: "location.slash")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }

            if tracker.isTracking {
                HStack(spacing: 12) {
                    Button(tracker.isPaused ? "Resume" : "Pause", systemImage: tracker.isPaused ? "play.fill" : "pause.fill") {
                        tracker.togglePause()
                        tracker.isPaused ? timer?.invalidate() : startTimer()
                        FuelFitHaptics.selection()
                        updateLiveActivity()
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(FuelFitTheme.accent)
                    .foregroundStyle(.black)
                    .frame(maxWidth: .infinity, minHeight: 58)

                    Button("End", systemImage: "stop.fill", role: .destructive) {
                        tracker.stop()
                        timer?.invalidate()
                        FuelFitHaptics.heavy()
                        Task { await liveActivityService.end() }
                        showingSummary = true
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.primary)
                    .frame(maxWidth: .infinity, minHeight: 58)
                }
            } else {
                Button {
                    beginCountdown()
                } label: {
                    Label(mode == .run ? "Run" : "Walk", systemImage: mode == .run ? "figure.run" : "figure.walk")
                        .font(.title3.weight(.bold))
                        .frame(maxWidth: .infinity, minHeight: 64)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .foregroundStyle(.black)
                .background(FuelFitTheme.accent, in: Capsule())
                .disabled(countdown != nil)
                .accessibilityHint("Starts a three second countdown")
            }
        }
        .frame(maxWidth: .infinity)
    }

    private func beginCountdown() {
        guard countdownTask == nil, !tracker.isTracking else { return }
        countdownTask = Task { @MainActor in
            for value in stride(from: 3, through: 1, by: -1) {
                guard !Task.isCancelled else { return }
                withAnimation(reduceMotion ? nil : .easeOut(duration: 0.18)) {
                    countdown = value
                }
                FuelFitHaptics.heavy()
                do {
                    try await Task<Never, Never>.sleep(for: .seconds(1))
                } catch {
                    return
                }
            }

            guard !Task.isCancelled else { return }
            withAnimation(reduceMotion ? nil : .easeOut(duration: 0.16)) {
                countdown = nil
            }
            countdownTask = nil
            startWorkout()
        }
    }

    private func startWorkout() {
        startDate = .now
        elapsed = 0
        tracker.start(mode: mode)
        startTimer()
        music.play()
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

    private func cancelCountdown() {
        countdownTask?.cancel()
        countdownTask = nil
        countdown = nil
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

private struct RunCountdownView: View {
    let value: Int
    let reduceMotion: Bool

    var body: some View {
        ZStack {
            FuelFitTheme.accent
                .ignoresSafeArea()

            Text("\(value)")
                .font(.system(size: 220, weight: .black, design: .default))
                .foregroundStyle(.black)
                .contentTransition(reduceMotion ? .identity : .numericText())
                .minimumScaleFactor(0.65)
                .padding(24)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Workout starts in \(value)")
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
    let points: [RunPointRecord]
    @ObservedObject var music: WorkoutMusicController
    let onSave: () -> Void

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 18) {
                    summaryMap
                    HStack(spacing: 8) {
                        RunSummaryMetric(value: String(format: "%.2f", distanceMeters / 1000), label: "Kilometers")
                        RunSummaryMetric(value: pace.replacingOccurrences(of: " /km", with: ""), label: "Avg. Pace")
                        RunSummaryMetric(value: formattedDuration, label: "Time")
                    }
                    HStack(spacing: 8) {
                        RunSummaryMetric(value: "\(calories)", label: "Calories")
                        RunSummaryMetric(value: "--", label: "BPM")
                    }
                    WorkoutMusicBar(music: music)
                    Button("Save Workout", action: onSave)
                        .buttonStyle(.borderedProminent)
                        .tint(FuelFitTheme.accent)
                        .foregroundStyle(.black)
                        .clipShape(Capsule())
                        .frame(maxWidth: .infinity, minHeight: 56)
                }
                .padding(16)
            }
            .scrollIndicators(.hidden)
            .background(FuelFitTheme.flutterCanvas)
            .navigationTitle(title)
        }
    }

    private var summaryMap: some View {
        let coordinates = points.map {
            CLLocationCoordinate2D(latitude: $0.latitude, longitude: $0.longitude)
        }
        return Map {
            if coordinates.count > 1 {
                MapPolyline(coordinates: coordinates)
                    .stroke(FuelFitTheme.accent, lineWidth: 6)
            }
        }
        .mapStyle(.standard(elevation: .flat, emphasis: .muted))
        .frame(height: 280)
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .allowsHitTesting(false)
        .overlay {
            if coordinates.count < 2 {
                ContentUnavailableView(
                    "Route unavailable",
                    systemImage: "map",
                    description: Text("A route appears here after GPS points are recorded.")
                )
                .background(.regularMaterial)
            }
        }
    }

    private var formattedDuration: String {
        let total = Int(duration)
        let hours = total / 3600
        let minutes = (total / 60) % 60
        let seconds = total % 60
        return hours > 0
            ? String(format: "%d:%02d:%02d", hours, minutes, seconds)
            : String(format: "%02d:%02d", minutes, seconds)
    }
}

private struct RunSummaryMetric: View {
    let value: String
    let label: String

    var body: some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.system(size: 24, weight: .bold))
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.65)
            Text(label)
                .font(.caption.weight(.medium))
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, minHeight: 72)
    }
}

private struct WorkoutMusicBar: View {
    @ObservedObject var music: WorkoutMusicController

    var body: some View {
        HStack(spacing: 14) {
            artwork

            VStack(alignment: .leading, spacing: 2) {
                Text(music.trackTitle)
                    .font(.subheadline.weight(.semibold))
                    .lineLimit(1)
                Text(music.statusText)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }

            Spacer()

            Button {
                music.togglePlayback()
            } label: {
                Image(systemName: music.isPlaying ? "pause.fill" : "play.fill")
                    .frame(width: 44, height: 44)
            }
            .buttonStyle(.plain)
            .accessibilityLabel(music.isPlaying ? "Pause Apple Music" : "Play Apple Music")

            Button {
                music.skipToNext()
            } label: {
                Image(systemName: "forward.fill")
                    .frame(width: 44, height: 44)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Next Apple Music track")
        }
        .padding(12)
        .background(FuelFitTheme.surface, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(Color.primary.opacity(0.08), lineWidth: 1)
        }
    }

    @ViewBuilder private var artwork: some View {
        if let artwork = music.artwork {
            Image(uiImage: artwork)
                .resizable()
                .scaledToFill()
                .frame(width: 48, height: 48)
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                .accessibilityLabel("Album artwork for \(music.trackTitle)")
        } else {
            Image(systemName: "music.note")
                .font(.title3.weight(.semibold))
                .frame(width: 48, height: 48)
                .background(FuelFitTheme.accent, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                .accessibilityHidden(true)
        }
    }
}

@MainActor
final class WorkoutMusicController: ObservableObject {
    @Published private(set) var isPlaying = false
    @Published private(set) var trackTitle = "Apple Music"
    @Published private(set) var statusText = "Tap play or choose a song in Music"
    @Published private(set) var artwork: UIImage?

    private let player = MPMusicPlayerController.systemMusicPlayer
    private var cancellables = Set<AnyCancellable>()

    init() {
        player.beginGeneratingPlaybackNotifications()

        let nowPlayingChanges = NotificationCenter.default.publisher(
            for: .MPMusicPlayerControllerNowPlayingItemDidChange,
            object: player
        )
        let playbackChanges = NotificationCenter.default.publisher(
            for: .MPMusicPlayerControllerPlaybackStateDidChange,
            object: player
        )

        nowPlayingChanges
            .merge(with: playbackChanges)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                self?.refreshState()
            }
            .store(in: &cancellables)

        refreshState()
    }

    deinit {
        player.endGeneratingPlaybackNotifications()
    }

    func play() {
        switch MPMediaLibrary.authorizationStatus() {
        case .authorized:
            startPlayback()
        case .notDetermined:
            MPMediaLibrary.requestAuthorization { [weak self] status in
                guard status == .authorized else {
                    Task { @MainActor in
                        self?.statusText = "Apple Music access was not allowed"
                    }
                    return
                }
                Task { @MainActor in
                    self?.startPlayback()
                }
            }
        case .denied, .restricted:
            statusText = "Allow Apple Music access in Settings"
        @unknown default:
            statusText = "Apple Music is unavailable"
        }
    }

    func togglePlayback() {
        if player.playbackState == .playing {
            player.pause()
        } else {
            play()
        }
        refreshState()
    }

    func skipToNext() {
        player.skipToNextItem()
        refreshState()
    }

    private func startPlayback() {
        player.play()
        refreshState()
    }

    private func refreshState() {
        isPlaying = player.playbackState == .playing
        let currentItem = player.nowPlayingItem
        trackTitle = currentItem?.title ?? "Apple Music"
        artwork = currentItem?.artwork?.image(at: CGSize(width: 160, height: 160))
        if currentItem == nil {
            statusText = "Choose a song in Music"
        } else {
            statusText = isPlaying
                ? (currentItem?.artist ?? "Now playing")
                : "Paused"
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
    private var pendingStart = false

    override init() {
        super.init()
        manager.delegate = self
        manager.activityType = .fitness
        manager.desiredAccuracy = kCLLocationAccuracyBest
        manager.pausesLocationUpdatesAutomatically = false
    }

    func prepareForWorkout() {
        guard CLLocationManager.locationServicesEnabled() else {
            locationError = "Location Services are turned off."
            return
        }
        switch manager.authorizationStatus {
        case .notDetermined:
            manager.requestWhenInUseAuthorization()
        case .restricted, .denied:
            locationError = "Allow location access in Settings to map your route."
            locationReady = false
        case .authorizedAlways, .authorizedWhenInUse:
            locationError = nil
            manager.startUpdatingLocation()
        @unknown default:
            locationError = "Location authorization unavailable."
        }
    }

    func start(mode: RunTrackingMode) {
        pendingStart = true
        switch manager.authorizationStatus {
        case .notDetermined:
            manager.requestWhenInUseAuthorization()
        case .restricted, .denied:
            locationError = "Location permission denied."
            locationReady = false
        case .authorizedAlways, .authorizedWhenInUse:
            beginTracking()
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

    func stopPreviewIfIdle() {
        guard !isTracking else { return }
        manager.stopUpdatingLocation()
    }

    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        if manager.authorizationStatus == .authorizedAlways || manager.authorizationStatus == .authorizedWhenInUse {
            locationReady = true
            locationError = nil
            manager.allowsBackgroundLocationUpdates = manager.authorizationStatus == .authorizedAlways
            pendingStart ? beginTracking() : manager.startUpdatingLocation()
        }
    }

    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        locationError = error.localizedDescription
        locationReady = false
    }

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard isTracking, !isPaused else {
            locationReady = locations.last != nil
            return
        }
        for location in locations {
            if let lastLocation {
                distanceMeters += max(0, location.distance(from: lastLocation))
            }
            lastLocation = location
            points.append(RunPointRecord(runId: runId, latitude: location.coordinate.latitude, longitude: location.coordinate.longitude, altitude: location.altitude, timestamp: location.timestamp))
        }
    }

    private func beginTracking() {
        pendingStart = false
        locationError = nil
        locationReady = true
        isTracking = true
        distanceMeters = 0
        points.removeAll(keepingCapacity: true)
        lastLocation = nil
        manager.allowsBackgroundLocationUpdates = manager.authorizationStatus == .authorizedAlways
        manager.startUpdatingLocation()
    }
}
