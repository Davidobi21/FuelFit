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
    }
}

private struct FuelFitRunLiveActivityView: View {
    let context: ActivityViewContext<FuelFitRunActivityAttributes>

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                HStack(spacing: 8) {
                    Image(systemName: "leaf.fill")
                        .font(.headline.weight(.black))
                        .foregroundStyle(.white)
                        .frame(width: 30, height: 30)
                        .background(fuelFitAccent, in: Circle())
                    Text(context.attributes.title)
                        .font(.headline.weight(.black))
                        .foregroundStyle(.black)
                }
                Spacer()
                Text(context.state.isPaused ? "Paused" : context.attributes.mode)
                    .font(.caption.weight(.black))
                    .foregroundStyle(.black.opacity(0.65))
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(fuelFitAccent.opacity(0.14), in: Capsule())
            }

            HStack(alignment: .firstTextBaseline, spacing: 18) {
                liveMetric(value: String(format: "%.2f", context.state.distanceKilometers), label: "Kilometers")
                liveMetric(value: Self.duration(context.state.elapsedSeconds), label: "Time")
                liveMetric(value: context.state.paceText, label: "Avg. Pace")
            }

            Capsule()
                .fill(fuelFitAccent.opacity(0.32))
                .frame(height: 4)

            Text("\(context.state.calories) calories burned")
                .font(.caption.weight(.semibold))
                .foregroundStyle(.black.opacity(0.55))
                .frame(maxWidth: .infinity, alignment: .center)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 18)
        .activityBackgroundTint(Color.white)
    }

    private func liveMetric(value: String, label: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(value)
                .font(.system(size: 28, weight: .black, design: .rounded))
                .foregroundStyle(fuelFitAccent)
                .monospacedDigit()
                .minimumScaleFactor(0.68)
                .lineLimit(1)
            Text(label)
                .font(.caption.weight(.black))
                .foregroundStyle(.black.opacity(0.55))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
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
