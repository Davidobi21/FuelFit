import SwiftUI

enum FuelFitTheme {
    // FuelFit iOS keeps the native iOS feel, but the rhythm is copied from
    // Flutter: white cards, black text, black pill CTAs, and restrained green
    // only for selected/active states.
    static let brand = Color.black
    static let accent = Color(red: 0.18, green: 0.49, blue: 0.20) // Flutter 0xFF2E7D32
    static let accentBright = Color(red: 0.41, green: 1.00, blue: 0.54) // Flutter 0xFF69FF89
    static let canvas = Color.white
    static let flutterCanvas = Color.white
    static let flutterCard = Color.white
    static let flutterMuted = Color(uiColor: .tertiarySystemFill)
    static let flutterDivider = Color.primary.opacity(0.10)

    static let screenInset: CGFloat = 16
    static let sectionSpacing: CGFloat = 16
    static let cardPadding: CGFloat = 18
    static let compactCardPadding: CGFloat = 12
    static let pillHeight: CGFloat = 50
    static let cardRadius: CGFloat = 24
    static let compactRadius: CGFloat = 18
    static let sheetRadius: CGFloat = 28

    static let cardShape = RoundedRectangle(cornerRadius: cardRadius, style: .continuous)
    static let compactShape = RoundedRectangle(cornerRadius: compactRadius, style: .continuous)
    static let pillShape = Capsule(style: .continuous)

    static func screenBackground(_ colorScheme: ColorScheme) -> Color {
        Color.white
    }

    static func selectedSurface(_ colorScheme: ColorScheme) -> Color {
        Color(red: 0.875, green: 0.961, blue: 0.875)
    }
}

struct FuelFitGlassCard<Content: View>: View {
    let content: Content
    var padding: CGFloat

    init(padding: CGFloat = FuelFitTheme.cardPadding, @ViewBuilder content: () -> Content) {
        self.padding = padding
        self.content = content()
    }

    var body: some View {
        content
            .padding(padding)
            .background(Color.white, in: FuelFitTheme.cardShape)
            .overlay {
                FuelFitTheme.cardShape
                    .stroke(Color.black.opacity(0.045), lineWidth: 1)
            }
            .shadow(color: Color.black.opacity(0.055), radius: 18, x: 0, y: 10)
    }
}

struct FuelFitFlutterScreen<Content: View>: View {
    @Environment(\.colorScheme) private var colorScheme
    let bottomPadding: CGFloat
    let content: Content

    init(bottomPadding: CGFloat = 104, @ViewBuilder content: () -> Content) {
        self.bottomPadding = bottomPadding
        self.content = content()
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: FuelFitTheme.sectionSpacing) {
                content
            }
            .padding(.horizontal, FuelFitTheme.screenInset)
            .padding(.bottom, bottomPadding)
        }
        .background(
            LinearGradient(
                colors: [
                    Color.white,
                    FuelFitTheme.accent.opacity(0.04),
                    Color.white
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
        )
        .environment(\.colorScheme, .light)
    }
}

struct FuelFitPrimaryPillButtonStyle: ButtonStyle {
    var isProminent = true

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.body.weight(.semibold))
            .foregroundStyle(isProminent ? Color.white : Color.black)
            .frame(maxWidth: .infinity, minHeight: FuelFitTheme.pillHeight)
            .background(isProminent ? Color.black : Color.black.opacity(0.06), in: FuelFitTheme.pillShape)
            .opacity(configuration.isPressed ? 0.78 : 1)
            .animation(.easeOut(duration: 0.16), value: configuration.isPressed)
    }
}

struct FuelFitCardRow: View {
    let title: String
    let subtitle: String
    let symbol: String
    var trailing: String?
    var isSelected = false

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: symbol)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(isSelected ? FuelFitTheme.accent : .black)
                .frame(width: 36, height: 36)
                .background((isSelected ? FuelFitTheme.accent.opacity(0.16) : Color.black.opacity(0.07)), in: Circle())

            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.black)
                if !subtitle.isEmpty {
                    Text(subtitle)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                }
            }

            Spacer()

            if let trailing {
                Text(trailing)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.secondary)
                    .monospacedDigit()
            }

            Image(systemName: isSelected ? "checkmark.circle.fill" : "chevron.right")
                .font(.subheadline.weight(.bold))
                .foregroundStyle(isSelected ? FuelFitTheme.accent : Color.black.opacity(0.22))
        }
        .frame(maxWidth: .infinity, minHeight: 50, alignment: .leading)
        .padding(FuelFitTheme.compactCardPadding)
        .background(Color.white, in: FuelFitTheme.compactShape)
        .overlay {
            FuelFitTheme.compactShape
                .stroke(isSelected ? FuelFitTheme.accent.opacity(0.45) : FuelFitTheme.flutterDivider, lineWidth: 1)
        }
        .contentShape(FuelFitTheme.compactShape)
    }
}

struct FuelFitSectionHeader: View {
    let title: String
    var subtitle: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.title3.weight(.semibold))
                .foregroundStyle(.primary)
            if let subtitle {
                Text(subtitle)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
        .accessibilityAddTraits(.isHeader)
    }
}

struct FuelFitPlaceholderCard: View {
    let title: String
    let message: String
    let symbol: String

    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: symbol)
                .font(.headline.weight(.semibold))
                .foregroundStyle(.secondary)
                .frame(width: 46, height: 46)
                .background(.primary.opacity(0.06), in: Circle())
            Text(title)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.primary)
            Text(message)
                .font(.caption)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, minHeight: 112)
        .padding(FuelFitTheme.cardPadding)
        .background(Color.white, in: FuelFitTheme.cardShape)
        .shadow(color: Color.black.opacity(0.045), radius: 16, x: 0, y: 8)
        .overlay {
            FuelFitTheme.cardShape
                .stroke(FuelFitTheme.flutterDivider, lineWidth: 1)
        }
    }
}

struct FuelFitStatTile: View {
    let title: String
    let value: String
    let caption: String
    let symbol: String
    var isAccent = false

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Image(systemName: symbol)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(isAccent ? FuelFitTheme.accent : .primary)
                .frame(width: 30, height: 30)
                .background((isAccent ? FuelFitTheme.accent.opacity(0.14) : Color.primary.opacity(0.07)), in: Circle())
            Text(value)
                .font(.headline.weight(.bold))
                .monospacedDigit()
                .foregroundStyle(.primary)
            Text(title)
                .font(.caption.weight(.semibold))
                .foregroundStyle(.primary)
            Text(caption)
                .font(.caption2)
                .foregroundStyle(.secondary)
                .lineLimit(2)
        }
        .frame(maxWidth: .infinity, minHeight: 106, alignment: .leading)
        .padding(FuelFitTheme.compactCardPadding)
        .background(Color.white, in: FuelFitTheme.compactShape)
        .overlay {
            FuelFitTheme.compactShape
                .stroke(FuelFitTheme.flutterDivider, lineWidth: 1)
        }
    }
}
