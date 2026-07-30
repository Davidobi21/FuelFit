import SwiftUI

struct QuickAddView: View {
    let onSelect: (QuickAddDestination) -> Void

    var body: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
            Button {
                onSelect(.logFood)
            } label: {
                QuickAddGridCard(title: "Log Food", symbol: "magnifyingglass", tint: FuelFitTheme.accent)
            }
            .buttonStyle(.plain)

            Button {
                onSelect(.barcodeScan)
            } label: {
                QuickAddGridCard(title: "Barcode Scan", symbol: "barcode.viewfinder", tint: FuelFitTheme.accent)
            }
            .buttonStyle(.plain)

            Button {
                onSelect(.workout)
            } label: {
                QuickAddGridCard(title: "Workout", symbol: "figure.run", tint: FuelFitTheme.accent)
            }
            .buttonStyle(.plain)

            Button {
                onSelect(.mealScan)
            } label: {
                QuickAddGridCard(title: "Meal Scan", symbol: "viewfinder", tint: FuelFitTheme.accent)
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 18)
        .padding(.top, 16)
        .padding(.bottom, 18)
    }
}

enum QuickAddDestination: String, Identifiable {
    case logFood
    case barcodeScan
    case workout
    case mealScan

    var id: String { rawValue }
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
                .foregroundStyle(.primary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity, minHeight: 104)
        .background(FuelFitTheme.surface, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(Color.primary.opacity(0.07), lineWidth: 1)
        }
        .shadow(color: Color.black.opacity(0.05), radius: 14, x: 0, y: 8)
        .contentShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
    }
}
