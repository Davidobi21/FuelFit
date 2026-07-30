import SwiftUI

struct QuickAddView: View {
    @Environment(AppModel.self) private var appModel
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        @Bindable var appModel = appModel

        NavigationStack {
            VStack(spacing: 14) {
                HStack(alignment: .center) {
                    Text("FuelFit")
                        .font(.system(size: 22, weight: .bold))
                        .foregroundStyle(.black)
                    Spacer()
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundStyle(.black.opacity(0.66))
                            .frame(width: 44, height: 44)
                            .background(Color.white.opacity(0.84), in: Circle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Close")
                }

                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                    NavigationLink {
                        AddMealView(mealType: .lunch, day: appModel.selectedDay)
                    } label: {
                        QuickAddGridCard(title: "Log Food", symbol: "magnifyingglass", tint: FuelFitTheme.accent)
                    }
                    .buttonStyle(.plain)

                    NavigationLink {
                        FoodScanView(mealType: .snack, day: appModel.selectedDay, initialMode: .barcode)
                    } label: {
                        QuickAddGridCard(title: "Barcode Scan", symbol: "barcode.viewfinder", tint: FuelFitTheme.accent)
                    }
                    .buttonStyle(.plain)

                    NavigationLink {
                        LogExerciseView()
                    } label: {
                        QuickAddGridCard(title: "Workout", symbol: "figure.run", tint: FuelFitTheme.accent)
                    }
                    .buttonStyle(.plain)

                    NavigationLink {
                        FoodScanView(mealType: .dinner, day: appModel.selectedDay, initialMode: .food)
                    } label: {
                        QuickAddGridCard(title: "Meal Scan", symbol: "viewfinder", tint: FuelFitTheme.accent)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 18)
            .padding(.top, 14)
            .padding(.bottom, 18)
            .background {
                RoundedRectangle(cornerRadius: 36, style: .continuous)
                    .fill(.ultraThinMaterial)
                    .overlay {
                        RoundedRectangle(cornerRadius: 36, style: .continuous)
                            .fill(
                                LinearGradient(
                                    colors: [Color.white.opacity(0.86), FuelFitTheme.accent.opacity(0.045)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                    }
                    .overlay {
                        RoundedRectangle(cornerRadius: 36, style: .continuous)
                            .stroke(Color.white.opacity(0.82), lineWidth: 1.2)
                    }
                    .glassEffect(.regular, in: RoundedRectangle(cornerRadius: 36, style: .continuous))
                    .shadow(color: Color.black.opacity(0.16), radius: 34, x: 0, y: 18)
            }
            .padding(.horizontal, 14)
            .padding(.bottom, 10)
            .toolbar(.hidden, for: .navigationBar)
        }
    }
}

private struct QuickAddGridCard: View {
    let title: String
    let symbol: String
    let tint: Color

    var body: some View {
        VStack(spacing: 10) {
            Image(systemName: symbol)
                .font(.system(size: 19, weight: .semibold))
                .foregroundStyle(.white)
                .frame(width: 44, height: 44)
                .background(tint, in: Circle())
            Text(title)
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(.black)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity, minHeight: 104)
        .background(Color.white.opacity(0.90), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(Color.white.opacity(0.70), lineWidth: 1)
        }
        .shadow(color: Color.black.opacity(0.05), radius: 14, x: 0, y: 8)
        .contentShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
    }
}
