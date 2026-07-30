import SwiftUI
import UIKit

struct RootTabView: View {
    @Environment(AppModel.self) private var appModel
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var profile = ProfileStore()
    @State private var pendingQuickAddDestination: QuickAddDestination?
    @State private var activeQuickAddDestination: QuickAddDestination?
    @Namespace private var tabGlassNamespace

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
                GlassEffectContainer(spacing: 8) {
                    HStack(spacing: 0) {
                        RootNavButton(
                            tab: .home,
                            title: "Home",
                            symbol: "square.grid.2x2.fill",
                            glassNamespace: tabGlassNamespace,
                            reduceMotion: reduceMotion
                        )
                        RootNavButton(
                            tab: .diary,
                            title: "Diary",
                            symbol: "calendar",
                            glassNamespace: tabGlassNamespace,
                            reduceMotion: reduceMotion
                        )
                        RootNavButton(
                            tab: .progress,
                            title: "Progress",
                            symbol: "chart.bar.xaxis",
                            glassNamespace: tabGlassNamespace,
                            reduceMotion: reduceMotion
                        )
                        ProfileRootNavButton(
                            profile: profile,
                            glassNamespace: tabGlassNamespace,
                            reduceMotion: reduceMotion
                        )
                    }
                    .padding(5)
                    .background(Color.primary.opacity(0.055), in: Capsule())
                    .background(.ultraThinMaterial, in: Capsule())
                    .overlay(Capsule().stroke(Color.primary.opacity(0.12), lineWidth: 1.2))
                    .shadow(color: Color.black.opacity(0.16), radius: 26, x: 0, y: 14)
                }

                Button {
                    appModel.isQuickAddPresented = true
                    FuelFitHaptics.selection()
                } label: {
                    Image(systemName: "plus")
                        .font(.system(size: 24, weight: .regular))
                        .foregroundStyle(.white)
                        .frame(width: 56, height: 56)
                        .background(FuelFitTheme.accent, in: Circle())
                        .shadow(color: FuelFitTheme.accent.opacity(0.28), radius: 18, x: 0, y: 10)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Add")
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
            .presentationBackground(.regularMaterial)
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

private struct ProfileRootNavButton: View {
    @Environment(AppModel.self) private var appModel
    let profile: ProfileStore
    let glassNamespace: Namespace.ID
    let reduceMotion: Bool

    private var isSelected: Bool { appModel.selectedTab == .profile }

    var body: some View {
        Button {
            select(.profile)
        } label: {
            VStack(spacing: 3) {
                avatar
                    .frame(width: 24, height: 24)
                Text("Profile")
                    .font(.system(size: 12, weight: .medium))
            }
            .foregroundStyle(isSelected ? FuelFitTheme.accent : Color.primary)
            .frame(width: 70, height: 52)
            .background {
                if isSelected {
                    RootTabSelectionGlass(namespace: glassNamespace)
                }
            }
            .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    private func select(_ tab: AppTab) {
        withAnimation(reduceMotion ? nil : .spring(duration: 0.38, bounce: 0.16)) {
            appModel.selectedTab = tab
        }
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
}

private struct RootNavButton: View {
    @Environment(AppModel.self) private var appModel
    let tab: AppTab
    let title: String
    let symbol: String
    let glassNamespace: Namespace.ID
    let reduceMotion: Bool

    private var isSelected: Bool { appModel.selectedTab == tab }

    var body: some View {
        Button {
            withAnimation(reduceMotion ? nil : .spring(duration: 0.38, bounce: 0.16)) {
                appModel.selectedTab = tab
            }
        } label: {
            VStack(spacing: 3) {
                Image(systemName: symbol)
                .font(.system(size: 20, weight: .regular))
                Text(title)
                    .font(.system(size: 12, weight: .medium))
            }
            .foregroundStyle(isSelected ? FuelFitTheme.accent : Color.primary)
            .frame(width: 70, height: 52)
            .background {
                if isSelected {
                    RootTabSelectionGlass(namespace: glassNamespace)
                }
            }
            .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

private struct RootTabSelectionGlass: View {
    let namespace: Namespace.ID

    var body: some View {
        Capsule()
            .fill(FuelFitTheme.accent.opacity(0.08))
            .glassEffect(.regular.interactive(), in: Capsule())
            .glassEffectID("selected-root-tab", in: namespace)
    }
}
