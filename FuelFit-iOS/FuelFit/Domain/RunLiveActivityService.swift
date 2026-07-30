import Foundation

#if canImport(ActivityKit)
import ActivityKit
#endif

@MainActor
final class RunLiveActivityService {
    #if canImport(ActivityKit)
    private var activityID: String?
    #endif

    var isActive: Bool {
        #if canImport(ActivityKit)
        return activityID != nil
        #else
        return false
        #endif
    }

    func start(mode: RunTrackingMode, distanceMeters: Double, elapsed: TimeInterval, pace: String, calories: Int) async {
        #if canImport(ActivityKit)
        guard ActivityAuthorizationInfo().areActivitiesEnabled else { return }
        await end(dismissImmediately: true)
        let attributes = FuelFitRunActivityAttributes(
            title: mode == .run ? "FuelFit Run" : "FuelFit Walk",
            mode: mode.rawValue.capitalized
        )
        let state = FuelFitRunActivityAttributes.ContentState(
            distanceKilometers: distanceMeters / 1000,
            elapsedSeconds: Int(elapsed.rounded()),
            paceText: pace,
            calories: calories,
            status: "\(mode.rawValue.capitalized) · \(calories) kcal",
            isPaused: false
        )
        do {
            let activity = try Activity.request(
                attributes: attributes,
                content: ActivityContent(state: state, staleDate: Date.now.addingTimeInterval(30)),
                pushType: nil
            )
            activityID = activity.id
        } catch {
            DiagnosticsService.capture(error, context: "Start run Live Activity")
        }
        #endif
    }

    func update(mode: RunTrackingMode, distanceMeters: Double, elapsed: TimeInterval, pace: String, calories: Int, isPaused: Bool) async {
        #if canImport(ActivityKit)
        guard let activityID else { return }
        let state = FuelFitRunActivityAttributes.ContentState(
            distanceKilometers: distanceMeters / 1000,
            elapsedSeconds: Int(elapsed.rounded()),
            paceText: pace,
            calories: calories,
            status: "\(mode.rawValue.capitalized) · \(calories) kcal" + (isPaused ? " (Paused)" : ""),
            isPaused: isPaused
        )
        let content = ActivityContent(state: state, staleDate: Date.now.addingTimeInterval(30))
        await Self.updateActivity(id: activityID, content: content)
        #endif
    }

    func end(dismissImmediately: Bool = false) async {
        #if canImport(ActivityKit)
        guard let activityID else { return }
        let dismissalPolicy: ActivityUIDismissalPolicy = dismissImmediately ? .immediate : .default
        await Self.endActivity(id: activityID, dismissalPolicy: dismissalPolicy)
        self.activityID = nil
        #endif
    }

    #if canImport(ActivityKit)
    nonisolated private static func updateActivity(
        id: String,
        content: ActivityContent<FuelFitRunActivityAttributes.ContentState>
    ) async {
        guard let activity = Activity<FuelFitRunActivityAttributes>.activities.first(where: { $0.id == id }) else { return }
        await activity.update(content)
    }

    nonisolated private static func endActivity(
        id: String,
        dismissalPolicy: ActivityUIDismissalPolicy
    ) async {
        guard let activity = Activity<FuelFitRunActivityAttributes>.activities.first(where: { $0.id == id }) else { return }
        await activity.end(nil, dismissalPolicy: dismissalPolicy)
    }
    #endif
}
