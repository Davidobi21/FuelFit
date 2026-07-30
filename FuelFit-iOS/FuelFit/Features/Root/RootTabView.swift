import SwiftUI
import UIKit

struct RootTabView: View {
    @Environment(AppModel.self) private var appModel
    @State private var profile = ProfileStore()

    var body: some View {
        @Bindable var appModel = appModel

        ZStack(alignment: .bottom) {
            Group {
                switch appModel.selectedTab {
                case .home:
                    DashboardView()
                case .diary:
                    NavigationStack { DiaryView() }
                case .progress:
                    ProgressFeatureView()
                case .profile:
                    AccountView()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            HStack(alignment: .bottom, spacing: 10) {
                HStack(spacing: 4) {
                    RootNavButton(tab: .home, title: "Home", symbol: "square.grid.2x2.fill")
                    RootNavButton(tab: .diary, title: "Diary", symbol: "book.pages")
                    RootNavButton(tab: .progress, title: "Progress", symbol: "chart.bar.xaxis")
                    ProfileRootNavButton(profile: profile)
                }
                .padding(6)
                .background(Color.white.opacity(0.18), in: Capsule())
                .background(.ultraThinMaterial, in: Capsule())
                .overlay(Capsule().stroke(Color.white.opacity(0.72), lineWidth: 1.4))
                .glassEffect(.regular, in: Capsule())
                .shadow(color: Color.black.opacity(0.16), radius: 26, x: 0, y: 14)

                Button {
                    appModel.isQuickAddPresented = true
                    FuelFitHaptics.selection()
                } label: {
                    Image(systemName: "plus")
                        .font(.system(size: 28, weight: .regular))
                        .foregroundStyle(.white)
                        .frame(width: 60, height: 60)
                        .background(FuelFitTheme.accent, in: Circle())
                        .shadow(color: FuelFitTheme.accent.opacity(0.28), radius: 18, x: 0, y: 10)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Add")
            }
            .padding(.horizontal, 10)
            .padding(.bottom, 16)
        }
        .ignoresSafeArea(.keyboard, edges: .bottom)
        .sensoryFeedback(.selection, trigger: appModel.selectedTab)
        .fullScreenCover(isPresented: $appModel.isQuickAddPresented) {
            QuickAddView()
        }
    }
}

private struct ProfileRootNavButton: View {
    @Environment(AppModel.self) private var appModel
    let profile: ProfileStore

    private var isSelected: Bool { appModel.selectedTab == .profile }

    var body: some View {
        Button {
            appModel.selectedTab = .profile
        } label: {
            VStack(spacing: 5) {
                avatar
                    .frame(width: 25, height: 25)
                Text("Profile")
                    .font(.system(size: 12, weight: .semibold))
            }
            .foregroundStyle(isSelected ? FuelFitTheme.accent : Color.black)
            .frame(width: 62, height: 56)
            .background(isSelected ? Color.white.opacity(0.44) : Color.clear, in: Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    @ViewBuilder private var avatar: some View {
        if let data = profile.avatarData, let image = UIImage(data: data) {
            Image(uiImage: image)
                .resizable()
                .scaledToFill()
                .clipShape(Circle())
        } else {
            Text(profileInitials)
                .font(.system(size: 10, weight: .semibold))
                .foregroundStyle(.white)
                .frame(width: 25, height: 25)
                .background(isSelected ? FuelFitTheme.accent : Color.black, in: Circle())
        }
    }

    private var profileInitials: String {
        let parts = profile.displayName.split(separator: " ")
        let letters = parts.prefix(2).compactMap(\.first).map(String.init).joined()
        return letters.isEmpty ? "P" : letters.uppercased()
    }
}

private struct RootNavButton: View {
    @Environment(AppModel.self) private var appModel
    let tab: AppTab
    let title: String
    let symbol: String

    private var isSelected: Bool { appModel.selectedTab == tab }

    var body: some View {
        Button {
            appModel.selectedTab = tab
        } label: {
            VStack(spacing: 5) {
                Image(systemName: symbol)
                .font(.system(size: 22, weight: .semibold))
                Text(title)
                    .font(.system(size: 12, weight: .semibold))
            }
            .foregroundStyle(isSelected ? FuelFitTheme.accent : Color.black)
            .frame(width: 62, height: 56)
            .background(isSelected ? Color.white.opacity(0.44) : Color.clear, in: Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
