import SwiftUI

enum FuelFitTheme {
    // FuelFit iOS keeps the native iOS feel, but the rhythm is copied from
    // Flutter: white cards, black text, black pill CTAs, and restrained green
    // only for selected/active states.
    static let brand = Color.primary
    static let accent = Color(red: 0.18, green: 0.49, blue: 0.20) // Flutter 0xFF2E7D32
    static let accentBright = Color(red: 0.41, green: 1.00, blue: 0.54) // Flutter 0xFF69FF89
    static let canvas = Color(uiColor: .systemBackground)
    static let flutterCanvas = Color.white
    static let flutterCard = Color(uiColor: .systemBackground)
    static let flutterMuted = Color(uiColor: .tertiarySystemFill)
    static let flutterDivider = Color.primary.opacity(0.10)

    static let screenInset: CGFloat = 16
    static let sectionSpacing: CGFloat = 18
    static let cardPadding: CGFloat = 20
    static let compactCardPadding: CGFloat = 14
    static let pillHeight: CGFloat = 54
    static let cardRadius: CGFloat = 24
    static let compactRadius: CGFloat = 18
    static let sheetRadius: CGFloat = 28

    static let cardShape = RoundedRectangle(cornerRadius: cardRadius, style: .continuous)
    static let compactShape = RoundedRectangle(cornerRadius: compactRadius, style: .continuous)
    static let pillShape = Capsule(style: .continuous)

    static func screenBackground(_ colorScheme: ColorScheme) -> Color {
        colorScheme == .dark ? Color(uiColor: .systemBackground) : Color.white
    }

    static func selectedSurface(_ colorScheme: ColorScheme) -> Color {
        colorScheme == .dark ? accent.opacity(0.22) : Color(red: 0.875, green: 0.961, blue: 0.875)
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
                    FuelFitTheme.accent.opacity(colorScheme == .dark ? 0 : 0.055),
                    Color.white
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
        )
    }
}

struct FuelFitPrimaryPillButtonStyle: ButtonStyle {
    var isProminent = true

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.body.weight(.semibold))
            .foregroundStyle(isProminent ? Color(uiColor: .systemBackground) : Color.primary)
            .frame(maxWidth: .infinity, minHeight: FuelFitTheme.pillHeight)
            .background(isProminent ? Color.primary : Color.primary.opacity(0.06), in: FuelFitTheme.pillShape)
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
                .font(.headline)
                .foregroundStyle(isSelected ? FuelFitTheme.accent : .primary)
                .frame(width: 42, height: 42)
                .background((isSelected ? FuelFitTheme.accent.opacity(0.16) : Color.primary.opacity(0.07)), in: Circle())

            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.body.weight(.semibold))
                    .foregroundStyle(.primary)
                if !subtitle.isEmpty {
                    Text(subtitle)
                        .font(.subheadline)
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
                .foregroundStyle(isSelected ? FuelFitTheme.accent : FuelFitTheme.flutterMuted)
        }
        .frame(maxWidth: .infinity, minHeight: 56, alignment: .leading)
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
                .font(.title2.bold())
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
                .font(.title2.weight(.semibold))
                .foregroundStyle(.secondary)
                .frame(width: 54, height: 54)
                .background(.primary.opacity(0.06), in: Circle())
            Text(title)
                .font(.headline)
                .foregroundStyle(.primary)
            Text(message)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, minHeight: 132)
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
                .font(.headline)
                .foregroundStyle(isAccent ? FuelFitTheme.accent : .primary)
                .frame(width: 34, height: 34)
                .background((isAccent ? FuelFitTheme.accent.opacity(0.14) : Color.primary.opacity(0.07)), in: Circle())
            Text(value)
                .font(.title3.bold())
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
        .frame(maxWidth: .infinity, minHeight: 124, alignment: .leading)
        .padding(FuelFitTheme.compactCardPadding)
        .background(Color.white, in: FuelFitTheme.compactShape)
        .overlay {
            FuelFitTheme.compactShape
                .stroke(FuelFitTheme.flutterDivider, lineWidth: 1)
        }
    }
}
