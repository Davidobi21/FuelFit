import CryptoKit
import Foundation
import OSLog
import Supabase

struct SupabaseAuthConfigurationCheck: Sendable {
    let statusCode: Int?
    let keyFingerprint: String
    let keySource: String
    let errorDescription: String?

    var logDescription: String {
        if let statusCode {
            return "HTTP \(statusCode), source \(keySource), key sha256 \(keyFingerprint)"
        }
        return "network failure, source \(keySource), key sha256 \(keyFingerprint), error \(errorDescription ?? "unknown")"
    }
}

final class SupabaseService: @unchecked Sendable {
    static let shared = SupabaseService()
    private static let logger = Logger(subsystem: "com.davidobi.fuelfit", category: "Supabase")

    let client: SupabaseClient?
    let configurationError: Error?
    private let configuration: AppConfiguration?

    private init() {
        do {
            let configuration = try AppConfiguration()
            self.configuration = configuration
            client = SupabaseClient(
                supabaseURL: configuration.supabaseURL,
                supabaseKey: configuration.supabaseKey,
                options: SupabaseClientOptions(
                    auth: .init(emitLocalSessionAsInitialSession: true)
                )
            )
            Self.logger.info(
                """
                Supabase configured: host \(configuration.supabaseURL.host ?? "unknown", privacy: .public), \
                URL source \(configuration.supabaseURLSource, privacy: .public), \
                key source \(configuration.supabaseKeySource, privacy: .public), \
                key length \(configuration.supabaseKey.count, privacy: .public), \
                key sha256 \(Self.fingerprint(configuration.supabaseKey), privacy: .public)
                """
            )
            configurationError = nil
        } catch {
            self.configuration = nil
            client = nil
            configurationError = error
            Self.logger.error("Supabase configuration failed: \(error.localizedDescription, privacy: .public)")
        }
    }

    /// Checks the same Auth gateway and exact runtime key used by SupabaseClient.
    /// It is intentionally read-only and never logs the API key itself.
    func checkAuthConfiguration() async -> SupabaseAuthConfigurationCheck {
        guard let configuration else {
            return SupabaseAuthConfigurationCheck(
                statusCode: nil,
                keyFingerprint: "unavailable",
                keySource: "unavailable",
                errorDescription: configurationError?.localizedDescription
            )
        }

        let fingerprint = Self.fingerprint(configuration.supabaseKey)
        let endpoint = configuration.supabaseURL
            .appendingPathComponent("auth")
            .appendingPathComponent("v1")
            .appendingPathComponent("settings")
        var request = URLRequest(url: endpoint)
        request.httpMethod = "GET"
        request.timeoutInterval = 15
        request.setValue(configuration.supabaseKey, forHTTPHeaderField: "apikey")
        request.setValue("Bearer \(configuration.supabaseKey)", forHTTPHeaderField: "Authorization")

        do {
            let (_, response) = try await URLSession.shared.data(for: request)
            let statusCode = (response as? HTTPURLResponse)?.statusCode
            let result = SupabaseAuthConfigurationCheck(
                statusCode: statusCode,
                keyFingerprint: fingerprint,
                keySource: configuration.supabaseKeySource,
                errorDescription: nil
            )
            Self.logger.info("Supabase Auth preflight: \(result.logDescription, privacy: .public)")
            return result
        } catch {
            let result = SupabaseAuthConfigurationCheck(
                statusCode: nil,
                keyFingerprint: fingerprint,
                keySource: configuration.supabaseKeySource,
                errorDescription: error.localizedDescription
            )
            Self.logger.error("Supabase Auth preflight: \(result.logDescription, privacy: .public)")
            return result
        }
    }

    private static func fingerprint(_ value: String) -> String {
        let digest = SHA256.hash(data: Data(value.utf8))
        return digest.prefix(5).map { String(format: "%02x", $0) }.joined()
    }
}
