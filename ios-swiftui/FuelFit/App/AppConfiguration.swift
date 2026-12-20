import Foundation

enum AppConfigurationError: LocalizedError {
    case missingValue(String)
    case invalidURL

    var errorDescription: String? {
        switch self {
        case let .missingValue(key):
            return "Missing \(key). Add it to Config/Secrets.xcconfig before running FuelFit."
        case .invalidURL:
            return "SUPABASE_PROJECT_URL is not a valid URL."
        }
    }
}

struct AppConfiguration {
    let supabaseURL: URL
    let supabaseKey: String
    let supabaseURLSource: String
    let supabaseKeySource: String
    let sentryDSN: String?

    init(bundle: Bundle = .main) throws {
        guard let urlConfiguration = Self.configurationValue(
            for: ["SupabaseProjectURL", "SupabaseURL"],
            in: bundle
        ) else {
            throw AppConfigurationError.missingValue("SUPABASE_PROJECT_URL")
        }
        guard let supabaseURL = URL(string: urlConfiguration.value),
              let scheme = supabaseURL.scheme,
              ["http", "https"].contains(scheme),
              supabaseURL.host != nil else {
            throw AppConfigurationError.invalidURL
        }
        guard let keyConfiguration = Self.configurationValue(
            for: ["SupabaseProjectAnonKey", "SupabaseAnonKey"],
            in: bundle
        ) else {
            throw AppConfigurationError.missingValue("SUPABASE_PROJECT_ANON_KEY")
        }

        self.supabaseURL = supabaseURL
        self.supabaseKey = keyConfiguration.value
        self.supabaseURLSource = urlConfiguration.key
        self.supabaseKeySource = keyConfiguration.key
        self.sentryDSN = Self.configurationValue(
            for: ["SentryDSN", "SentryDNS"],
            in: bundle
        )?.value
    }

    private static func configurationValue(
        for keys: [String],
        in bundle: Bundle
    ) -> (key: String, value: String)? {
        for key in keys {
            guard let rawValue = bundle.object(forInfoDictionaryKey: key) as? String else { continue }
            let value = normalized(rawValue)
            if !value.isEmpty && !value.contains("$(") {
                return (key, value)
            }
        }
        return nil
    }

    /// Xcode normally removes xcconfig quotes during expansion. Normalizing them
    /// here also protects Auth from copied values such as `"eyJ..."`, which
    /// Supabase correctly rejects as an invalid API key.
    private static func normalized(_ rawValue: String) -> String {
        var value = rawValue.trimmingCharacters(in: .whitespacesAndNewlines)
        while value.count >= 2 {
            let isDoubleQuoted = value.first == "\"" && value.last == "\""
            let isSingleQuoted = value.first == "'" && value.last == "'"
            guard isDoubleQuoted || isSingleQuoted else { break }
            value = String(value.dropFirst().dropLast())
                .trimmingCharacters(in: .whitespacesAndNewlines)
        }
        return value
    }
}
