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
                .activityBackgroundTint(.black)
                .activitySystemActionForegroundColor(fuelFitAccent)
        } dynamicIsland: { context in
            DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    VStack(alignment: .leading, spacing: 1) {
                        Text(context.state.distanceKilometers, format: .number.precision(.fractionLength(2)))
                            .font(.title3.weight(.black).monospacedDigit())
                        Text("km")
                            .font(.caption2.weight(.bold))
                            .foregroundStyle(.secondary)
                    }
                }
                DynamicIslandExpandedRegion(.trailing) {
                    VStack(alignment: .trailing, spacing: 1) {
                        Text(context.state.paceText)
                            .font(.title3.weight(.black).monospacedDigit())
                        Text("pace")
                            .font(.caption2.weight(.bold))
                            .foregroundStyle(.secondary)
                    }
                }
                DynamicIslandExpandedRegion(.bottom) {
                    Text(context.state.status)
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(context.state.isPaused ? .secondary : fuelFitAccent)
                }
            } compactLeading: {
                FuelFitLiveLogo(size: 20)
            } compactTrailing: {
                Text(context.state.distanceKilometers, format: .number.precision(.fractionLength(1)))
                    .font(.caption.weight(.black).monospacedDigit())
            } minimal: {
                FuelFitLiveLogo(size: 18)
            }
            .keylineTint(fuelFitAccent)
        }
    }
}

private struct FuelFitRunLiveActivityView: View {
    let context: ActivityViewContext<FuelFitRunActivityAttributes>

    var body: some View {
        VStack(alignment: .center, spacing: 8) {
            FuelFitLiveLogo(size: 42)

            GeometryReader { geometry in
                HStack(alignment: .center, spacing: 0) {
                    distanceMetric
                        .frame(width: geometry.size.width * 0.40)
                    liveMetric(value: Self.duration(context.state.elapsedSeconds), label: "Time")
                        .frame(width: geometry.size.width * 0.25)
                    liveMetric(
                        value: context.state.paceText.replacingOccurrences(of: " /km", with: ""),
                        label: "Avg. Pace /km"
                    )
                    .frame(width: geometry.size.width * 0.35)
                }
                .frame(width: geometry.size.width, height: geometry.size.height, alignment: .center)
            }
            .frame(height: 80)

            Text(context.state.isPaused ? "Paused · \(context.state.calories) calories burned" : "\(context.state.calories) calories burned")
                .font(.caption.weight(.semibold))
                .foregroundStyle(.white.opacity(0.68))
                .frame(maxWidth: .infinity, alignment: .center)
        }
        .frame(maxWidth: .infinity, alignment: .center)
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .activityBackgroundTint(Color.black)
        .accessibilityElement(children: .combine)
    }

    private var distanceMetric: some View {
        VStack(alignment: .center, spacing: 1) {
            Text(String(format: "%.2f", context.state.distanceKilometers))
                .font(.system(size: 60, weight: .black, design: .default))
                .foregroundStyle(fuelFitAccent)
                .monospacedDigit()
                .minimumScaleFactor(0.62)
                .lineLimit(1)
            Text("Kilometers")
                .font(.caption.weight(.bold))
                .foregroundStyle(.white.opacity(0.72))
        }
        .frame(maxWidth: .infinity, alignment: .center)
    }

    private func liveMetric(value: String, label: String) -> some View {
        VStack(alignment: .center, spacing: 1) {
            Text(value)
                .font(.system(size: 31, weight: .black, design: .default))
                .foregroundStyle(fuelFitAccent)
                .monospacedDigit()
                .minimumScaleFactor(0.58)
                .lineLimit(1)
            Text(label)
                .font(.caption.weight(.bold))
                .foregroundStyle(.white.opacity(0.72))
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity, alignment: .center)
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

private struct FuelFitLiveLogo: View {
    let size: CGFloat

    var body: some View {
        Image("BrandLogo")
            .resizable()
            .scaledToFit()
            // The source logo has generous transparent padding. Scaling inside
            // a clipped square keeps the actual mark readable in widget sizes.
            .scaleEffect(2.25)
            .frame(width: size, height: size)
            .clipped()
            .accessibilityLabel("FuelFit")
    }
}
