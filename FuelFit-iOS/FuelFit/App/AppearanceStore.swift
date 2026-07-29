import SwiftUI
import Observation

@MainActor
@Observable
final class AppearanceStore {
    private static let key = "appearancePreference"
    var preference: Preference {
        didSet { UserDefaults.standard.set(preference.rawValue, forKey: Self.key) }
    }

    init() {
        preference = Preference(rawValue: UserDefaults.standard.string(forKey: Self.key) ?? "system") ?? .system
    }

    var colorScheme: ColorScheme? {
        switch preference {
        case .system: return nil
        case .light: return .light
        case .dark: return .dark
        }
    }

    enum Preference: String, CaseIterable, Identifiable { case system, light, dark; var id: String { rawValue } }
}
