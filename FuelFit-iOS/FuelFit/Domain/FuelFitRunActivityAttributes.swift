import Foundation

#if canImport(ActivityKit)
import ActivityKit

struct FuelFitRunActivityAttributes: ActivityAttributes {
    public struct ContentState: Codable, Hashable, Sendable {
        var distanceKilometers: Double
        var elapsedSeconds: Int
        var paceText: String
        var calories: Int
        var status: String
        var isPaused: Bool
    }

    var title: String
    var mode: String
}
#endif
