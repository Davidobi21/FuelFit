import Foundation
import Observation

@Observable
final class ProfileStore {
    private static let profileKey = "profileDetails"
    static let didChangeNotification = Notification.Name("FuelFitProfileDidChange")
    private let supabaseBackendSyncService = SupabaseBackendSyncService()

    var firstName = ""
    var lastName = ""
    var username = ""
    var avatarData: Data?
    var gender = "Not set"
    var goal = "Not set"
    var height = "Not set"
    var weight = "Not set"
    var activityLevel = "Not set"
    var nutritionGoals = NutritionGoals()
    var weightEntries: [WeightEntry] = []
    var nutritionEntries: [NutritionEntry] = []

    init() { load() }

    var displayName: String {
        let result = "\(firstName) \(lastName)".trimmingCharacters(in: .whitespaces)
        return result.isEmpty ? "Set up your profile" : result
    }

    var currentWeightKilograms: Double? {
        if let latest = weightEntries.sorted(by: { $0.date > $1.date }).first {
            return latest.kilograms
        }
        return Double(weight.filter { $0.isNumber || $0 == "." })
    }

    func save() {
        let record = ProfileRecord(
            firstName: firstName,
            lastName: lastName,
            username: username,
            avatarData: avatarData,
            gender: gender,
            goal: goal,
            height: height,
            weight: weight,
            activityLevel: activityLevel,
            nutritionGoals: nutritionGoals,
            weightEntries: weightEntries,
            nutritionEntries: nutritionEntries
        )
        guard let data = try? JSONEncoder().encode(record) else { return }
        UserDefaults.standard.set(data, forKey: Self.profileKey)
        NotificationCenter.default.post(name: Self.didChangeNotification, object: nil)
        let firstName = firstName.isEmpty ? nil : firstName
        let lastName = lastName.isEmpty ? nil : lastName
        let username = username.isEmpty ? nil : username
        let service = supabaseBackendSyncService
        Task {
            try? await service.upsertUserProfile(
                firstName: firstName,
                lastName: lastName,
                username: username,
                avatarURL: nil
            )
        }
    }

    func addWeightEntry(kilograms: Double, date: Date, note: String) {
        weightEntries.append(WeightEntry(date: date, kilograms: kilograms, note: note))
        weightEntries.sort { $0.date > $1.date }
        weight = "\(kilograms.formatted(.number.precision(.fractionLength(1)))) kg"
        save()
    }

    func removeWeightEntries(at offsets: IndexSet) {
        for index in offsets.sorted(by: >) {
            weightEntries.remove(at: index)
        }
        save()
    }

    func addNutritionEntry(calories: Int, protein: Int, carbs: Int, fat: Int, date: Date, note: String) {
        nutritionEntries.append(NutritionEntry(date: date, calories: calories, proteinGrams: protein, carbsGrams: carbs, fatGrams: fat, note: note))
        nutritionEntries.sort { $0.date > $1.date }
        save()
    }

    func removeNutritionEntries(at offsets: IndexSet) {
        for index in offsets.sorted(by: >) {
            nutritionEntries.remove(at: index)
        }
        save()
    }

    func entries(in range: ClosedRange<Date>) -> ProfileReportData {
        ProfileReportData(
            profileName: displayName,
            username: username,
            goal: goal,
            activityLevel: activityLevel,
            nutritionGoals: nutritionGoals,
            weightEntries: weightEntries.filter { range.contains($0.date) }.sorted { $0.date < $1.date },
            nutritionEntries: nutritionEntries.filter { range.contains($0.date) }.sorted { $0.date < $1.date }
        )
    }

    func clearLocalData() {
        UserDefaults.standard.removeObject(forKey: Self.profileKey)
        firstName = ""
        lastName = ""
        username = ""
        avatarData = nil
        gender = "Not set"
        goal = "Not set"
        height = "Not set"
        weight = "Not set"
        activityLevel = "Not set"
        nutritionGoals = NutritionGoals()
        weightEntries = []
        nutritionEntries = []
        NotificationCenter.default.post(name: Self.didChangeNotification, object: nil)
    }

    func reload() {
        guard UserDefaults.standard.data(forKey: Self.profileKey) != nil else {
            firstName = ""
            lastName = ""
            username = ""
            avatarData = nil
            gender = "Not set"
            goal = "Not set"
            height = "Not set"
            weight = "Not set"
            activityLevel = "Not set"
            nutritionGoals = NutritionGoals()
            weightEntries = []
            nutritionEntries = []
            return
        }
        load()
    }

    private func load() {
        guard let data = UserDefaults.standard.data(forKey: Self.profileKey), let record = try? JSONDecoder().decode(ProfileRecord.self, from: data) else { return }
        firstName = record.firstName
        lastName = record.lastName
        username = record.username
        avatarData = record.avatarData
        gender = record.gender
        goal = record.goal
        height = record.height
        weight = record.weight
        activityLevel = record.activityLevel
        nutritionGoals = record.nutritionGoals
        weightEntries = record.weightEntries.sorted { $0.date > $1.date }
        nutritionEntries = record.nutritionEntries.sorted { $0.date > $1.date }
    }
}

struct NutritionGoals: Codable, Equatable {
    var calories = 2200
    var proteinGrams = 160
    var carbsGrams = 240
    var fatGrams = 70
}

struct WeightEntry: Codable, Identifiable, Equatable {
    var id = UUID()
    var date: Date
    var kilograms: Double
    var note: String
}

struct NutritionEntry: Codable, Identifiable, Equatable {
    var id = UUID()
    var date: Date
    var calories: Int
    var proteinGrams: Int
    var carbsGrams: Int
    var fatGrams: Int
    var note: String
}

struct ProfileReportData {
    let profileName: String
    let username: String
    let goal: String
    let activityLevel: String
    let nutritionGoals: NutritionGoals
    let weightEntries: [WeightEntry]
    let nutritionEntries: [NutritionEntry]
}

private struct ProfileRecord: Codable {
    let firstName: String
    let lastName: String
    let username: String
    let avatarData: Data?
    let gender: String
    let goal: String
    let height: String
    let weight: String
    let activityLevel: String
    let nutritionGoals: NutritionGoals
    let weightEntries: [WeightEntry]
    let nutritionEntries: [NutritionEntry]
}
