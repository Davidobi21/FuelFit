import ActivityKit
import SwiftUI
import WidgetKit

private let fuelFitAccent = Color(red: 0.13, green: 0.45, blue: 0.22)

@main
struct FuelFitLiveActivityBundle: WidgetBundle {
    var body: some Widget {
        FuelFitRunLiveActivity()
    }
}

struct FuelFitRunLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: FuelFitRunActivityAttributes.self) { context in
            FuelFitRunLiveActivityView(context: context)
                .activityBackgroundTint(.white)
                .activitySystemActionForegroundColor(.black)
        } dynamicIsland: { context in
            DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    Text(context.state.distanceKilometers, format: .number.precision(.fractionLength(2)))
                        .font(.headline.monospacedDigit())
                }
                DynamicIslandExpandedRegion(.trailing) {
                    Text(context.state.paceText)
                        .font(.headline.monospacedDigit())
                }
                DynamicIslandExpandedRegion(.bottom) {
                    Text(context.state.status)
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(context.state.isPaused ? .secondary : fuelFitAccent)
                }
            } compactLeading: {
                Image(systemName: context.attributes.mode.lowercased() == "walk" ? "figure.walk" : "figure.run")
            } compactTrailing: {
                Text(context.state.distanceKilometers, format: .number.precision(.fractionLength(1)))
                    .monospacedDigit()
            } minimal: {
                Image(systemName: "figure.run")
            }
            .keylineTint(fuelFitAccent)
        }
        .widgetURL(URL(string: "com.noble.fuelfit://run-workout"))
    }
}

private struct FuelFitRunLiveActivityView: View {
    let context: ActivityViewContext<FuelFitRunActivityAttributes>

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: context.attributes.mode.lowercased() == "walk" ? "figure.walk.circle.fill" : "figure.run.circle.fill")
                .font(.title)
                .foregroundStyle(.black)
            VStack(alignment: .leading, spacing: 4) {
                Text(context.attributes.title)
                    .font(.headline)
                    .foregroundStyle(.black)
                Text(context.state.status)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(context.state.isPaused ? .secondary : fuelFitAccent)
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 4) {
                Text("\(context.state.distanceKilometers, specifier: "%.2f") km")
                    .font(.headline.monospacedDigit())
                    .foregroundStyle(.black)
                Text("\(Self.duration(context.state.elapsedSeconds)) · \(context.state.paceText)")
                    .font(.caption.monospacedDigit())
                    .foregroundStyle(.secondary)
            }
        }
        .padding(16)
    }

    private static func duration(_ seconds: Int) -> String {
        let hours = seconds / 3600
        let minutes = (seconds / 60) % 60
        let secs = seconds % 60
        return hours > 0
            ? "\(hours):\(String(format: "%02d", minutes)):\(String(format: "%02d", secs))"
            : "\(minutes):\(String(format: "%02d", secs))"
    }
}
