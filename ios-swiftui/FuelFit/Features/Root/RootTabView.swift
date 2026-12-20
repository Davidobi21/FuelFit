import SwiftUI
import UIKit

struct RootTabView: View {
    @Environment(AppModel.self) private var appModel
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var profile = ProfileStore()
    @State private var pendingQuickAddDestination: QuickAddDestination?
    @State private var activeQuickAddDestination: QuickAddDestination?

    private let tabWidth: CGFloat = 70
    private let tabHeight: CGFloat = 52

    var body: some View {
        ZStack(alignment: .bottom) {
            selectedContent
                .frame(maxWidth: .infinity, maxHeight: .infinity)

            GlassEffectContainer(spacing: 8) {
                HStack(alignment: .bottom, spacing: 10) {
                    customTabBar
                    quickAddButton
                }
            }
            .padding(.horizontal, 14)
            .padding(.bottom, 6)
        }
        .ignoresSafeArea(.keyboard, edges: .bottom)
        .sensoryFeedback(.selection, trigger: appModel.selectedTab)
        .sheet(isPresented: $appModel.isQuickAddPresented, onDismiss: openPendingQuickAddDestination) {
            QuickAddView { destination in
                pendingQuickAddDestination = destination
                appModel.isQuickAddPresented = false
            }
            .presentationDetents([.height(300)])
            .presentationDragIndicator(.visible)
            .presentationCornerRadius(30)
        }
        .fullScreenCover(item: $activeQuickAddDestination) { destination in
            NavigationStack {
                quickAddDestinationView(destination)
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: ProfileStore.didChangeNotification)) { _ in
            profile.reload()
        }
    }

    @ViewBuilder
    private var selectedContent: some View {
        switch appModel.selectedTab {
        case .home:
            DashboardView()
        case .diary:
            NavigationStack {
                DiaryView()
            }
        case .progress:
            ProgressFeatureView()
        case .profile:
            AccountView()
        }
    }

    private var customTabBar: some View {
        ZStack(alignment: .leading) {
            selectionLens

            HStack(spacing: 0) {
                tabButton(.home, title: "Home", symbol: "square.grid.2x2.fill")
                tabButton(.diary, title: "Diary", symbol: "calendar")
                tabButton(.progress, title: "Progress", symbol: "chart.bar.xaxis")
                profileTabButton
            }
            .zIndex(1)
        }
        .padding(5)
        .background(Color.primary.opacity(0.055), in: Capsule())
        .background(.ultraThinMaterial, in: Capsule())
        .overlay {
            Capsule()
                .stroke(Color.primary.opacity(0.12), lineWidth: 1.2)
        }
        .shadow(color: Color.black.opacity(0.16), radius: 26, x: 0, y: 14)
    }

    private var selectionLens: some View {
        Color.clear
            .frame(width: tabWidth, height: tabHeight)
            .glassEffect(
                .regular
                    .tint(FuelFitTheme.accent.opacity(0.16))
                    .interactive(),
                in: Capsule()
            )
            .offset(x: CGFloat(selectedTabIndex) * tabWidth)
            .animation(
                reduceMotion ? nil : .spring(duration: 0.42, bounce: 0.18),
                value: appModel.selectedTab
            )
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }

    private var selectedTabIndex: Int {
        switch appModel.selectedTab {
        case .home: return 0
        case .diary: return 1
        case .progress: return 2
        case .profile: return 3
        }
    }

    private func tabButton(_ tab: AppTab, title: String, symbol: String) -> some View {
        let isSelected = appModel.selectedTab == tab

        return Button {
            select(tab)
        } label: {
            VStack(spacing: 3) {
                Image(systemName: symbol)
                    .font(.system(size: 20, weight: .regular))
                Text(title)
                    .font(.system(size: 12, weight: .medium))
            }
            .foregroundStyle(isSelected ? FuelFitTheme.accent : Color.primary)
            .frame(width: tabWidth, height: tabHeight)
            .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(title)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    private var profileTabButton: some View {
        let isSelected = appModel.selectedTab == .profile

        return Button {
            select(.profile)
        } label: {
            VStack(spacing: 3) {
                profileTabIcon(isSelected: isSelected)
                    .frame(width: 24, height: 24)
                Text("Profile")
                    .font(.system(size: 12, weight: .medium))
            }
            .foregroundStyle(isSelected ? FuelFitTheme.accent : Color.primary)
            .frame(width: tabWidth, height: tabHeight)
            .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Profile")
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    @ViewBuilder
    private func profileTabIcon(isSelected: Bool) -> some View {
        if let data = profile.avatarData, let image = UIImage(data: data) {
            Image(uiImage: image)
                .resizable()
                .scaledToFill()
                .clipShape(Circle())
        } else {
            Text(profileInitials)
                .font(.system(size: 10, weight: .semibold))
                .foregroundStyle(FuelFitTheme.canvas)
                .frame(width: 24, height: 24)
                .background(isSelected ? FuelFitTheme.accent : Color.primary, in: Circle())
        }
    }

    private var profileInitials: String {
        let parts = profile.displayName.split(separator: " ")
        let letters = parts.prefix(2).compactMap(\.first).map(String.init).joined()
        return letters.isEmpty ? "P" : letters.uppercased()
    }

    private var quickAddButton: some View {
        Button {
            appModel.isQuickAddPresented = true
            FuelFitHaptics.selection()
        } label: {
            Image(systemName: "plus")
                .font(.system(size: 24, weight: .regular))
                .foregroundStyle(.white)
                .frame(width: 56, height: 56)
                .glassEffect(
                    .regular
                        .tint(FuelFitTheme.accent)
                        .interactive(),
                    in: Circle()
                )
                .shadow(
                    color: FuelFitTheme.accent.opacity(0.28),
                    radius: 18,
                    x: 0,
                    y: 10
                )
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Add food or activity")
    }

    private func select(_ tab: AppTab) {
        guard appModel.selectedTab != tab else { return }
        appModel.selectedTab = tab
    }

    private func openPendingQuickAddDestination() {
        guard let destination = pendingQuickAddDestination else { return }
        pendingQuickAddDestination = nil
        activeQuickAddDestination = destination
    }

    @ViewBuilder
    private func quickAddDestinationView(_ destination: QuickAddDestination) -> some View {
        switch destination {
        case .logFood:
            AddMealView(mealType: .lunch, day: appModel.selectedDay)
        case .barcodeScan:
            FoodScanView(mealType: .snack, day: appModel.selectedDay, initialMode: .barcode)
        case .workout:
            LogExerciseView()
        case .mealScan:
            FoodScanView(mealType: .dinner, day: appModel.selectedDay, initialMode: .food)
        }
    }
}
