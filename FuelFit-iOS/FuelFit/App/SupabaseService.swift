import Foundation
import Supabase

final class SupabaseService: @unchecked Sendable {
    static let shared = SupabaseService()

    let client: SupabaseClient?
    let configurationError: Error?

    private init() {
        do {
            let configuration = try AppConfiguration()
            client = SupabaseClient(
                supabaseURL: configuration.supabaseURL,
                supabaseKey: configuration.supabaseKey
            )
            configurationError = nil
        } catch {
            client = nil
            configurationError = error
        }
    }
}
