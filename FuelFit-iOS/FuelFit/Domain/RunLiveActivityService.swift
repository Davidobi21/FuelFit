import Foundation

#if canImport(ActivityKit)
import ActivityKit
#endif

@MainActor
final class RunLiveActivityService {
    #if canImport(ActivityKit)
    private var activity: Activity<FuelFitRunActivityAttributes>?
    #endif

    var isActive: Bool {
        #if canImport(ActivityKit)
        return activity != nil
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
            activity = try Activity.request(
                attributes: attributes,
                content: ActivityContent(state: state, staleDate: Date.now.addingTimeInterval(30)),
                pushType: nil
            )
        } catch {
            DiagnosticsService.capture(error, context: "Start run Live Activity")
        }
        #endif
    }

    func update(mode: RunTrackingMode, distanceMeters: Double, elapsed: TimeInterval, pace: String, calories: Int, isPaused: Bool) async {
        #if canImport(ActivityKit)
        guard let activity else { return }
        let state = FuelFitRunActivityAttributes.ContentState(
            distanceKilometers: distanceMeters / 1000,
            elapsedSeconds: Int(elapsed.rounded()),
            paceText: pace,
            calories: calories,
            status: "\(mode.rawValue.capitalized) · \(calories) kcal" + (isPaused ? " (Paused)" : ""),
            isPaused: isPaused
        )
        await activity.update(ActivityContent(state: state, staleDate: Date.now.addingTimeInterval(30)))
        #endif
    }

    func end(dismissImmediately: Bool = false) async {
        #if canImport(ActivityKit)
        guard let activity else { return }
        await activity.end(nil, dismissalPolicy: dismissImmediately ? .immediate : .default)
        self.activity = nil
        #endif
    }
}
