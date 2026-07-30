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
        _ = SupabaseService.shared
        state = .ready
    }
}
