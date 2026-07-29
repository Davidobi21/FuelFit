import SwiftUI

struct RootTabView: View {
    @Environment(AppModel.self) private var appModel

    var body: some View {
        @Bindable var appModel = appModel

        TabView(selection: $appModel.selectedTab) {
            Tab("Today", systemImage: "house.fill", value: .home) {
                DashboardView()
            }
            Tab("Progress", systemImage: "chart.line.uptrend.xyaxis", value: .progress) {
                ProgressFeatureView()
            }
            Tab("Friends", systemImage: "person.2.fill", value: .friends) {
                FriendsView()
            }
            Tab("Profile", systemImage: "person.crop.circle.fill", value: .profile) {
                AccountView()
            }
        }
        // On iOS 26 the system TabView adopts Liquid Glass and keeps the
        // navigation treatment platform-native. Green is reserved for the
        // selected destination and primary actions.
        .tint(FuelFitTheme.accent)
        .sensoryFeedback(.selection, trigger: appModel.selectedTab)
        .sheet(isPresented: $appModel.isQuickAddPresented) {
            QuickAddView()
                .presentationDetents([.height(470)])
                .presentationDragIndicator(.visible)
        }
    }
}
