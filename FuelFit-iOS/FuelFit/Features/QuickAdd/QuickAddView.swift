import SwiftUI

struct QuickAddView: View {
    @Environment(AppModel.self) private var appModel
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        @Bindable var appModel = appModel

        NavigationStack {
            VStack(alignment: .leading, spacing: 16) {
                FuelFitSectionHeader(title: "Quick add", subtitle: "What would you like to log?")
                NavigationLink {
                    LogExerciseView()
                } label: {
                    QuickAddOptionLabel(title: "Log exercise", subtitle: "Choose run, manual, weights, or catalogue", symbol: "figure.run")
                }
                .buttonStyle(.plain)
                NavigationLink {
                    AddMealView(mealType: .snack, day: appModel.selectedDay, initialSegment: .savedFoods)
                } label: {
                    QuickAddOptionLabel(title: "Saved foods", subtitle: "Open saved foods and snacks", symbol: "bookmark")
                }
                .buttonStyle(.plain)
                NavigationLink {
                    AddMealView(mealType: .lunch, day: appModel.selectedDay)
                } label: {
                    QuickAddOptionLabel(title: "Food Database", subtitle: "Search all food sources", symbol: "magnifyingglass")
                }
                .buttonStyle(.plain)
                NavigationLink {
                    AddMealView(mealType: .breakfast, day: appModel.selectedDay)
                } label: {
                    QuickAddOptionLabel(title: "Scan food", subtitle: "Open scanner entry from food search", symbol: "barcode.viewfinder")
                }
                .buttonStyle(.plain)
                Divider()
                NavigationLink {
                    AddMealView(mealType: .dinner, day: appModel.selectedDay)
                } label: {
                    QuickAddOptionLabel(title: "Dinner", subtitle: "Search or create dinner", symbol: "moon.stars")
                }
                .buttonStyle(.plain)
                Spacer(minLength: 0)
            }
            .padding(20)
            .background(FuelFitTheme.flutterCanvas)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}

private struct QuickAddOption: View {
    let title: String
    let subtitle: String
    let symbol: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 14) {
                Image(systemName: symbol)
                    .font(.title3)
                    .frame(width: 28)
                VStack(alignment: .leading, spacing: 2) {
                    Text(title).font(.body.weight(.semibold))
                    Text(subtitle).font(.subheadline).foregroundStyle(.secondary)
                }
                Spacer()
                Image(systemName: "chevron.right").font(.caption.weight(.bold)).foregroundStyle(.tertiary)
            }
            .frame(maxWidth: .infinity, minHeight: 48, alignment: .leading)
        }
        .buttonStyle(.glass)
        .accessibilityLabel(title)
    }
}

private struct QuickAddOptionLabel: View {
    let title: String
    let subtitle: String
    let symbol: String

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: symbol)
                .font(.title3)
                .foregroundStyle(.primary)
                .frame(width: 42, height: 42)
                .background(.primary.opacity(0.08), in: Circle())
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.body.weight(.semibold))
                Text(subtitle).font(.subheadline).foregroundStyle(.secondary)
            }
            Spacer()
            Image(systemName: "chevron.right").font(.caption.weight(.bold)).foregroundStyle(.tertiary)
        }
        .padding(14)
        .frame(maxWidth: .infinity, minHeight: 64, alignment: .leading)
        .background(.regularMaterial, in: FuelFitTheme.compactShape)
        .overlay { FuelFitTheme.compactShape.stroke(FuelFitTheme.flutterDivider, lineWidth: 1) }
        .accessibilityLabel(title)
    }
}
