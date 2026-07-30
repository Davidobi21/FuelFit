import Foundation

enum AppConfigurationError: LocalizedError {
    case missingValue(String)
    case invalidURL

    var errorDescription: String? {
        switch self {
        case let .missingValue(key):
            return "Missing \(key). Add it to Config/Secrets.xcconfig before running FuelFit."
        case .invalidURL:
            return "SUPABASE_URL is not a valid URL."
        }
    }
}

struct AppConfiguration {
    let supabaseURL: URL
    let supabaseKey: String
    let sentryDSN: String?

    init(bundle: Bundle = .main) throws {
        guard let urlString = Self.configurationValue(
            for: ["SupabaseURL", "SupabaseProjectURL"],
            in: bundle
        ) else {
            throw AppConfigurationError.missingValue("SUPABASE_URL")
        }
        guard let supabaseURL = URL(string: urlString),
              let scheme = supabaseURL.scheme,
              ["http", "https"].contains(scheme),
              supabaseURL.host != nil else {
            throw AppConfigurationError.invalidURL
        }
        guard let supabaseKey = Self.configurationValue(
            for: ["SupabaseAnonKey", "SupabaseProjectAnonKey"],
            in: bundle
        ) else {
            throw AppConfigurationError.missingValue("SUPABASE_ANON_KEY")
        }

        self.supabaseURL = supabaseURL
        self.supabaseKey = supabaseKey
        self.sentryDSN = Self.configurationValue(for: ["SentryDSN", "SentryDNS"], in: bundle)
    }

    private static func configurationValue(for keys: [String], in bundle: Bundle) -> String? {
        for key in keys {
            guard let rawValue = bundle.object(forInfoDictionaryKey: key) as? String else { continue }
            let value = rawValue.trimmingCharacters(in: .whitespacesAndNewlines)
            if !value.isEmpty && !value.contains("$(") {
                return value
            }
        }
        return nil
    }
}
