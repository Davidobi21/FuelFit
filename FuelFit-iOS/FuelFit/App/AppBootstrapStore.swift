import Foundation
import Observation

/// The native launch coordinator. Feature services register their startup work
/// here as they are migrated (local database, run recovery, and telemetry).
@MainActor
@Observable
final class AppBootstrapStore {
    enum State: Equatable { case loading, ready, failed(String) }
    private(set) var state: State = .loading

    func initialize() async {
        state = .loading
        // Keep the launch sequence explicit and bounded, mirroring Flutter's
        // timeout-first bootstrap rather than presenting a blank root view.
        do {
            try await Task.sleep(nanoseconds: 250_000_000)
            _ = SupabaseService.shared
            state = .ready
        } catch {
            state = .failed("FuelFit could not finish starting. Please try again.")
        }
    }
}
