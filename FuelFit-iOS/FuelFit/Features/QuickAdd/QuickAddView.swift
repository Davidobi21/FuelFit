import SwiftUI

struct QuickAddView: View {
    @Environment(AppModel.self) private var appModel
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        @Bindable var appModel = appModel

        NavigationStack {
            ScrollView {
                VStack(spacing: 26) {
                    HStack {
                        Spacer()
                        Button {
                            dismiss()
                        } label: {
                            Image(systemName: "xmark")
                                .font(.system(size: 22, weight: .black))
                                .foregroundStyle(.black.opacity(0.62))
                                .frame(width: 58, height: 58)
                                .background(Color.white, in: Circle())
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(.top, 20)

                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 20) {
                        NavigationLink {
                            AddMealView(mealType: .lunch, day: appModel.selectedDay)
                        } label: {
                            QuickAddGridCard(title: "Log Food", symbol: "magnifyingglass", tint: FuelFitTheme.accent)
                        }
                        .buttonStyle(.plain)

                        NavigationLink {
                            FoodScanView(mealType: .snack, day: appModel.selectedDay, initialMode: .barcode)
                        } label: {
                            QuickAddGridCard(title: "Scan", symbol: "barcode.viewfinder", tint: FuelFitTheme.accent)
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

                    VStack(spacing: 0) {
                        NavigationLink {
                            WaterLogFullPage()
                        } label: {
                            QuickAddListRow(title: "Water", symbol: "drop.fill", tint: .blue)
                        }
                        .buttonStyle(.plain)

                        Divider().padding(.leading, 92)

                        NavigationLink {
                            AccountView()
                        } label: {
                            QuickAddListRow(title: "Weight", symbol: "scalemass.fill", tint: FuelFitTheme.accent)
                        }
                        .buttonStyle(.plain)

                        Divider().padding(.leading, 92)

                        NavigationLink {
                            LogExerciseView()
                        } label: {
                            QuickAddListRow(title: "Exercise", symbol: "flame.fill", tint: .orange)
                        }
                        .buttonStyle(.plain)
                    }
                    .background(Color.white, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
                    .shadow(color: Color.black.opacity(0.055), radius: 18, x: 0, y: 10)

                    Spacer(minLength: 20)
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 30)
            }
            .background(
                LinearGradient(
                    colors: [Color.white, FuelFitTheme.accent.opacity(0.055), Color.white],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
            )
            .toolbar(.hidden, for: .navigationBar)
        }
    }
}

private struct QuickAddGridCard: View {
    let title: String
    let symbol: String
    let tint: Color

    var body: some View {
        VStack(spacing: 22) {
            Image(systemName: symbol)
                .font(.system(size: 28, weight: .black))
                .foregroundStyle(.white)
                .frame(width: 64, height: 64)
                .background(tint, in: Circle())
            Text(title)
                .font(.system(size: 27, weight: .black))
                .foregroundStyle(.black)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity, minHeight: 176)
        .background(Color.white, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
        .shadow(color: Color.black.opacity(0.04), radius: 14, x: 0, y: 8)
        .contentShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
    }
}

private struct QuickAddListRow: View {
    let title: String
    let symbol: String
    let tint: Color

    var body: some View {
        HStack(spacing: 24) {
            Image(systemName: symbol)
                .font(.system(size: 27, weight: .black))
                .foregroundStyle(tint)
                .frame(width: 44, height: 44)
            Text(title)
                .font(.system(size: 27, weight: .black))
                .foregroundStyle(.black)
            Spacer()
        }
        .frame(maxWidth: .infinity, minHeight: 86)
        .padding(.horizontal, 24)
    }
}

private struct WaterLogFullPage: View {
    @Environment(AppModel.self) private var appModel
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        FuelFitFlutterScreen {
            HStack {
                Button {
                    dismiss()
                } label: {
                    Image(systemName: "arrow.left")
                        .font(.system(size: 22, weight: .black))
                        .foregroundStyle(.black)
                        .frame(width: 58, height: 58)
                        .background(Color.white, in: Circle())
                        .shadow(color: .black.opacity(0.05), radius: 14, x: 0, y: 8)
                }
                .buttonStyle(.plain)
                Spacer()
            }

            Text("Log Water")
                .font(.system(size: 44, weight: .black))

            FuelFitGlassCard {
                VStack(spacing: 18) {
                    Text("\(appModel.dailySummary.waterMilliliters) ml")
                        .font(.system(size: 56, weight: .black))
                    Text("logged today")
                        .font(.headline)
                        .foregroundStyle(.secondary)
                    HStack(spacing: 12) {
                        waterButton("250 ml", amount: 250)
                        waterButton("500 ml", amount: 500)
                    }
                    HStack(spacing: 12) {
                        waterButton("750 ml", amount: 750)
                        waterButton("1 L", amount: 1000)
                    }
                }
            }
        }
        .toolbar(.hidden, for: .navigationBar)
    }

    private func waterButton(_ title: String, amount: Double) -> some View {
        Button(title) {
            appModel.logWater(millilitres: amount)
            FuelFitHaptics.success()
        }
        .buttonStyle(FuelFitPrimaryPillButtonStyle(isProminent: false))
    }
}
