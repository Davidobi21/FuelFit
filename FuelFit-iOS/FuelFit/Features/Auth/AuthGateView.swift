import SwiftUI

struct AuthGateView: View {
    @Environment(AuthenticationStore.self) private var authStore
    @Environment(AppModel.self) private var appModel

    var body: some View {
        Group {
            if !appModel.hasCompletedOnboarding {
                FlutterMatchedOnboardingView()
            } else {
                switch authStore.state {
                case .loading:
                    ProgressView("Restoring your session…")
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                case .signedOut, .signedIn:
                    RootTabView()
                case let .configurationError(message):
                    ContentUnavailableView {
                        Label("Set up Supabase", systemImage: "wrench.and.screwdriver")
                    } description: {
                        Text(message)
                    } actions: {
                        Text("Copy Config/Secrets.xcconfig.example to Config/Secrets.xcconfig, then add the existing project URL and anon key.")
                            .multilineTextAlignment(.center)
                    }
                    .padding()
                }
            }
        }
        .onChange(of: authStore.state) { _, state in
            if case .signedIn = state {
                Task {
                    await appModel.refreshSupabaseSnapshot()
                    await appModel.flushPendingSupabaseSync()
                }
            }
        }
    }
}
