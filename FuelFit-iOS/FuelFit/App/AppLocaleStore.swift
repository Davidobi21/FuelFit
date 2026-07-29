import Foundation
import Observation
import SwiftUI

enum FuelFitRegion: String, CaseIterable, Identifiable, Codable, Hashable {
    case unitedStates = "en-US"
    case unitedKingdom = "en-GB"
    case nigeria = "en-NG"

    var id: String { rawValue }

    var title: String {
        switch self {
        case .unitedStates: return "United States"
        case .unitedKingdom: return "United Kingdom"
        case .nigeria: return "Nigeria"
        }
    }

    var subtitle: String {
        switch self {
        case .unitedStates: return "English (US), imperial-friendly labels, USD"
        case .unitedKingdom: return "English (UK), metric-first labels, GBP"
        case .nigeria: return "English (Nigeria), metric-first labels, NGN"
        }
    }

    var localeIdentifier: String { rawValue }
    var locale: Locale { Locale(identifier: localeIdentifier) }

    var currencyCode: String {
        switch self {
        case .unitedStates: return "USD"
        case .unitedKingdom: return "GBP"
        case .nigeria: return "NGN"
        }
    }

    var usesImperialBodyDefaults: Bool {
        switch self {
        case .unitedStates: return true
        case .unitedKingdom, .nigeria: return false
        }
    }

    var heightUnitLabel: String { usesImperialBodyDefaults ? "ft/in" : "cm" }
    var weightUnitLabel: String { usesImperialBodyDefaults ? "lb" : "kg" }

    var foodSourceHint: String {
        switch self {
        case .unitedStates:
            return "USDA/FDC, Open Food Facts, saved foods, and barcode lookup."
        case .unitedKingdom:
            return "Open Food Facts, UK label conventions, saved foods, and barcode lookup."
        case .nigeria:
            return "Nigerian foods, Open Food Facts, saved foods, and barcode lookup."
        }
    }

    var regionalExamples: [String] {
        switch self {
        case .unitedStates:
            return ["Oatmeal", "Chicken breast", "Greek yoghurt"]
        case .unitedKingdom:
            return ["Porridge", "Chicken breast", "Beans on toast"]
        case .nigeria:
            return ["Jollof rice", "Moi moi", "Egusi soup"]
        }
    }
}

@Observable
final class AppLocaleStore {
    private let selectedRegionKey = "fuelFitSelectedRegion"

    var selectedRegion: FuelFitRegion {
        didSet {
            UserDefaults.standard.set(selectedRegion.rawValue, forKey: selectedRegionKey)
        }
    }

    init() {
        if let stored = UserDefaults.standard.string(forKey: selectedRegionKey),
           let region = FuelFitRegion(rawValue: stored) {
            selectedRegion = region
            return
        }

        let current = Locale.current.identifier.replacingOccurrences(of: "-", with: "_")
        if current.contains("NG") {
            selectedRegion = .nigeria
        } else if current.contains("GB") || current.contains("UK") {
            selectedRegion = .unitedKingdom
        } else {
            selectedRegion = .unitedStates
        }
    }

    var locale: Locale { selectedRegion.locale }
    var currencyCode: String { selectedRegion.currencyCode }

    func formattedDate(_ date: Date, dateStyle: DateFormatter.Style = .medium) -> String {
        let formatter = DateFormatter()
        formatter.locale = locale
        formatter.dateStyle = dateStyle
        formatter.timeStyle = .none
        return formatter.string(from: date)
    }

    func formattedCurrency(_ amount: Decimal) -> String {
        amount.formatted(.currency(code: currencyCode).locale(locale))
    }
}
