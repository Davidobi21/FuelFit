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
        guard let urlString = bundle.object(forInfoDictionaryKey: "SupabaseURL") as? String,
              !urlString.isEmpty,
              !urlString.contains("$("),
              let supabaseURL = URL(string: urlString) else {
            throw AppConfigurationError.invalidURL
        }
        guard let supabaseKey = bundle.object(forInfoDictionaryKey: "SupabaseAnonKey") as? String,
              !supabaseKey.isEmpty,
              !supabaseKey.contains("$(") else {
            throw AppConfigurationError.missingValue("SUPABASE_ANON_KEY")
        }

        let sentryDSN = bundle.object(forInfoDictionaryKey: "SentryDSN") as? String
        self.supabaseURL = supabaseURL
        self.supabaseKey = supabaseKey
        self.sentryDSN = sentryDSN.flatMap { value in
            value.isEmpty || value.contains("$(") ? nil : value
        }
    }
}
