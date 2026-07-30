import Foundation
import OSLog
import Supabase

final class SupabaseService: @unchecked Sendable {
    static let shared = SupabaseService()
    private static let logger = Logger(subsystem: "com.noble.fuelfit", category: "Supabase")

    let client: SupabaseClient?
    let configurationError: Error?

    private init() {
        do {
            let configuration = try AppConfiguration()
            client = SupabaseClient(
                supabaseURL: configuration.supabaseURL,
                supabaseKey: configuration.supabaseKey,
                options: SupabaseClientOptions(
                    auth: .init(emitLocalSessionAsInitialSession: true)
                )
            )
            Self.logger.info("Supabase client configured for host: \(configuration.supabaseURL.host ?? "unknown", privacy: .public), anon key length: \(configuration.supabaseKey.count, privacy: .public)")
            configurationError = nil
        } catch {
            client = nil
            configurationError = error
            Self.logger.error("Supabase configuration failed: \(error.localizedDescription, privacy: .public)")
        }
    }
}
