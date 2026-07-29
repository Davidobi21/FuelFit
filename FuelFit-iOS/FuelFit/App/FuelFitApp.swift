import SwiftUI

@main
struct FuelFitApp: App {
    @State private var appModel = AppModel()
    @State private var authenticationStore = AuthenticationStore()
    @State private var appearanceStore = AppearanceStore()
    @State private var localeStore = AppLocaleStore()
    @State private var bootstrapStore = AppBootstrapStore()

    init() {
        DiagnosticsService.configure()
    }

    var body: some Scene {
        WindowGroup {
            Group {
                switch bootstrapStore.state {
                case .loading:
                    FuelFitSplashView()
                case .ready:
                    AuthGateView()
                case let .failed(message):
                    FuelFitErrorState(message: message) { Task { await bootstrapStore.initialize() } }
                }
            }
            .environment(appModel)
            .environment(authenticationStore)
            .environment(appearanceStore)
            .environment(localeStore)
            .environment(\.locale, localeStore.locale)
            .preferredColorScheme(appearanceStore.colorScheme)
            .task { await bootstrapStore.initialize() }
            .onOpenURL { url in
                appModel.handleDeepLink(url)
                SupabaseService.shared.client?.auth.handle(url)
            }
        }
    }
}
