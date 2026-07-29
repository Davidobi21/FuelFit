import Foundation

enum FuelFitAppTheme: String, Codable, Sendable {
    case light
    case dark
    case system
}

enum FuelFitGender: String, Codable, Sendable {
    case male
    case female
}

enum FuelFitWeightGoal: String, Codable, Sendable {
    case loseWeight
    case maintainWeight
    case gainWeight
}

enum FuelFitPAL: String, Codable, Sendable {
    case sedentary
    case lowActive
    case active
    case veryActive
}

enum IntakeType: String, Codable, CaseIterable, Sendable {
    case breakfast
    case lunch
    case dinner
    case snack
    case activity
}

enum MealSource: String, Codable, Sendable {
    case unknown
    case custom
    case off
    case fdc
    case nigerianFoods
}

struct FuelFitConfig: Codable, Equatable, Sendable {
    var hasAcceptedDisclaimer = false
    var hasAcceptedPolicy = false
    var hasAcceptedSendAnonymousData = false
    var selectedAppTheme: FuelFitAppTheme = .light
    var usesImperialUnits = false
    var userKcalAdjustment: Double?
    var userCarbGoalPct: Double?
    var userProteinGoalPct: Double?
    var userFatGoalPct: Double?
}

struct FuelFitUser: Codable, Equatable, Sendable {
    var gender: FuelFitGender
    var age: Double
    var heightCM: Double
    var weightKG: Double
    var goal: FuelFitWeightGoal
    var pal: FuelFitPAL

    static let standard = FuelFitUser(gender: .male, age: 30, heightCM: 178, weightKG: 80, goal: .maintainWeight, pal: .active)
}

struct MealNutriments: Codable, Hashable, Sendable {
    var energyKcal100: Double? = nil
    var carbohydrates100: Double? = nil
    var fat100: Double? = nil
    var proteins100: Double? = nil
    var sugars100: Double? = nil
    var saturatedFat100: Double? = nil
    var fiber100: Double? = nil

    var energyPerUnit: Double { (energyKcal100 ?? 0) / 100 }
    var carbohydratesPerUnit: Double { (carbohydrates100 ?? 0) / 100 }
    var fatPerUnit: Double { (fat100 ?? 0) / 100 }
    var proteinsPerUnit: Double { (proteins100 ?? 0) / 100 }
}

struct FuelFitMeal: Codable, Identifiable, Hashable, Sendable {
    var id: UUID
    var code: String?
    var name: String?
    var brands: String? = nil
    var thumbnailImageUrl: String? = nil
    var mainImageUrl: String? = nil
    var url: String? = nil
    var mealQuantity: String? = nil
    var mealUnit: String? = nil
    var servingQuantity: Double? = nil
    var servingUnit: String? = nil
    var servingSize: String? = nil
    var source: MealSource
    var nutriments: MealNutriments

    static func quick(name: String, calories: Double, protein: Double, carbs: Double, fat: Double) -> FuelFitMeal {
        FuelFitMeal(
            id: UUID(),
            code: UUID().uuidString,
            name: name,
            mealQuantity: "100",
            mealUnit: "g",
            servingQuantity: 100,
            servingUnit: "g",
            servingSize: "100 g",
            source: .custom,
            nutriments: MealNutriments(energyKcal100: calories, carbohydrates100: carbs, fat100: fat, proteins100: protein, sugars100: nil, saturatedFat100: nil, fiber100: nil)
        )
    }
}

struct IntakeRecord: Codable, Identifiable, Hashable, Sendable {
    var id: UUID
    var unit: String
    var amount: Double
    var type: IntakeType
    var meal: FuelFitMeal
    var dateTime: Date

    var totalKcal: Double { amount * meal.nutriments.energyPerUnit }
    var totalCarbsGram: Double { amount * meal.nutriments.carbohydratesPerUnit }
    var totalFatsGram: Double { amount * meal.nutriments.fatPerUnit }
    var totalProteinsGram: Double { amount * meal.nutriments.proteinsPerUnit }
}

struct UserActivityRecord: Codable, Identifiable, Hashable, Sendable {
    var id: UUID
    var duration: Double
    var burnedKcal: Double
    var date: Date
    var name: String
    var met: Double
}

struct PhysicalActivity: Codable, Identifiable, Hashable, Sendable {
    var id: UUID
    var name: String
    var category: String
    var met: Double
    var description: String
    var symbol: String
}

enum RunTrackingMode: String, Codable, CaseIterable, Identifiable, Sendable {
    case run
    case walk

    var id: String { rawValue }
}

struct RunPointRecord: Codable, Identifiable, Hashable, Sendable {
    var id = UUID()
    var runId: UUID
    var latitude: Double
    var longitude: Double
    var altitude: Double?
    var timestamp: Date
}

struct RunSessionRecord: Codable, Identifiable, Hashable, Sendable {
    var id: UUID
    var mode: RunTrackingMode
    var startedAt: Date
    var endedAt: Date?
    var durationSeconds: TimeInterval
    var distanceMeters: Double
    var calories: Int
    var paceSecondsPerKm: Double?
    var isSyncedToHealth: Bool
    var syncError: String?
}

struct FriendProfile: Codable, Identifiable, Hashable, Sendable {
    var id: UUID
    var displayName: String
    var username: String
    var avatarURL: String?
    var streakDays: Int
    var sharedCalories: Int?
    var sharedGoal: Int?
}

struct FriendRelationship: Codable, Identifiable, Hashable, Sendable {
    enum Status: String, Codable, Sendable {
        case pending
        case accepted
        case rejected
    }

    var id: UUID
    var userId: UUID
    var friendUserId: UUID
    var status: Status
    var createdAt: Date
}

struct TrackedDayRecord: Codable, Identifiable, Hashable, Sendable {
    static let maxKcalDifferenceOverGoal = 500.0
    static let maxKcalDifferenceUnderGoal = 1000.0

    var id: Date { day.startOfDay }
    var day: Date
    var calorieGoal: Double
    var caloriesTracked: Double
    var carbsGoal: Double?
    var carbsTracked: Double?
    var fatGoal: Double?
    var fatTracked: Double?
    var proteinGoal: Double?
    var proteinTracked: Double?

    var isInsideFlutterGoalRange: Bool {
        let difference = calorieGoal - caloriesTracked
        if calorieGoal < caloriesTracked {
            return abs(difference) < Self.maxKcalDifferenceOverGoal
        }
        return difference < Self.maxKcalDifferenceUnderGoal
    }
}

struct WaterIntakeRecord: Codable, Identifiable, Hashable, Sendable {
    var id: UUID
    var userId: String
    var amountFlOz: Double
    var loggedAt: Date
    var loggedDate: Date

    var amountMl: Double { UnitCalc.flOzToMl(amountFlOz) }
    var amountCups: Double { amountFlOz / 8 }
}

struct FuelFitLocalSnapshot: Codable, Sendable {
    var schemaVersion = 1
    var config = FuelFitConfig()
    var user = FuelFitUser.standard
    var intakes: [IntakeRecord] = []
    var customFoods: [FuelFitMeal] = []
    var savedMeals: [FuelFitMeal] = []
    var savedFoods: [FuelFitMeal] = []
    var activities: [UserActivityRecord] = []
    var physicalActivities: [PhysicalActivity] = PhysicalActivity.catalogue
    var runSessions: [RunSessionRecord] = []
    var runPoints: [RunPointRecord] = []
    var friends: [FriendRelationship] = []
    var friendProfiles: [FriendProfile] = FriendProfile.samples
    var trackedDays: [TrackedDayRecord] = []
    var waterIntakes: [WaterIntakeRecord] = []
    var pendingSyncEvents: [LocalSyncEvent] = []

    enum CodingKeys: String, CodingKey {
        case schemaVersion
        case config
        case user
        case intakes
        case customFoods
        case savedMeals
        case savedFoods
        case activities
        case physicalActivities
        case runSessions
        case runPoints
        case friends
        case friendProfiles
        case trackedDays
        case waterIntakes
        case pendingSyncEvents
    }

    init() { }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        schemaVersion = try container.decodeIfPresent(Int.self, forKey: .schemaVersion) ?? 1
        config = try container.decodeIfPresent(FuelFitConfig.self, forKey: .config) ?? FuelFitConfig()
        user = try container.decodeIfPresent(FuelFitUser.self, forKey: .user) ?? .standard
        intakes = try container.decodeIfPresent([IntakeRecord].self, forKey: .intakes) ?? []
        customFoods = try container.decodeIfPresent([FuelFitMeal].self, forKey: .customFoods) ?? []
        savedMeals = try container.decodeIfPresent([FuelFitMeal].self, forKey: .savedMeals) ?? []
        savedFoods = try container.decodeIfPresent([FuelFitMeal].self, forKey: .savedFoods) ?? []
        activities = try container.decodeIfPresent([UserActivityRecord].self, forKey: .activities) ?? []
        physicalActivities = try container.decodeIfPresent([PhysicalActivity].self, forKey: .physicalActivities) ?? PhysicalActivity.catalogue
        runSessions = try container.decodeIfPresent([RunSessionRecord].self, forKey: .runSessions) ?? []
        runPoints = try container.decodeIfPresent([RunPointRecord].self, forKey: .runPoints) ?? []
        friends = try container.decodeIfPresent([FriendRelationship].self, forKey: .friends) ?? []
        friendProfiles = try container.decodeIfPresent([FriendProfile].self, forKey: .friendProfiles) ?? FriendProfile.samples
        trackedDays = try container.decodeIfPresent([TrackedDayRecord].self, forKey: .trackedDays) ?? []
        waterIntakes = try container.decodeIfPresent([WaterIntakeRecord].self, forKey: .waterIntakes) ?? []
        pendingSyncEvents = try container.decodeIfPresent([LocalSyncEvent].self, forKey: .pendingSyncEvents) ?? []
    }
}

extension PhysicalActivity {
    static let catalogue: [PhysicalActivity] = [
        PhysicalActivity(id: UUID(uuidString: "50C493AF-2E9C-4B2F-9A30-101010101001")!, name: "Running", category: "Cardio", met: 9.8, description: "Outdoor or treadmill run at a steady pace.", symbol: "figure.run"),
        PhysicalActivity(id: UUID(uuidString: "50C493AF-2E9C-4B2F-9A30-101010101002")!, name: "Walking", category: "Cardio", met: 3.5, description: "Brisk walk or everyday outdoor walk.", symbol: "figure.walk"),
        PhysicalActivity(id: UUID(uuidString: "50C493AF-2E9C-4B2F-9A30-101010101003")!, name: "Cycling", category: "Cardio", met: 7.5, description: "Moderate cycling session.", symbol: "bicycle"),
        PhysicalActivity(id: UUID(uuidString: "50C493AF-2E9C-4B2F-9A30-101010101004")!, name: "Weight lifting", category: "Strength", met: 6.0, description: "Resistance training with moderate effort.", symbol: "dumbbell"),
        PhysicalActivity(id: UUID(uuidString: "50C493AF-2E9C-4B2F-9A30-101010101005")!, name: "Football", category: "Sport", met: 8.0, description: "Casual or competitive football.", symbol: "soccerball"),
        PhysicalActivity(id: UUID(uuidString: "50C493AF-2E9C-4B2F-9A30-101010101006")!, name: "Yoga", category: "Flexibility", met: 2.5, description: "Yoga, mobility, and stretching.", symbol: "figure.mind.and.body")
    ]
}

extension FriendProfile {
    static let samples: [FriendProfile] = [
        FriendProfile(id: UUID(uuidString: "8957540B-55C3-44A1-AF39-202020202001")!, displayName: "Adrii", username: "adrii", avatarURL: nil, streakDays: 5, sharedCalories: 1840, sharedGoal: 2200),
        FriendProfile(id: UUID(uuidString: "8957540B-55C3-44A1-AF39-202020202002")!, displayName: "Maya", username: "maya_moves", avatarURL: nil, streakDays: 12, sharedCalories: 2010, sharedGoal: 2100),
        FriendProfile(id: UUID(uuidString: "8957540B-55C3-44A1-AF39-202020202003")!, displayName: "Tunde", username: "tunde_fit", avatarURL: nil, streakDays: 3, sharedCalories: nil, sharedGoal: nil)
    ]
}

struct LocalSyncEvent: Codable, Identifiable, Hashable, Sendable {
    enum Operation: String, Codable, Sendable {
        case insert
        case update
        case delete
    }

    var id = UUID()
    var table: String
    var recordId: String
    var operation: Operation
    var createdAt = Date()
}

extension Date {
    var startOfDay: Date { Calendar.current.startOfDay(for: self) }

    func isSameDay(as other: Date) -> Bool {
        Calendar.current.isDate(self, inSameDayAs: other)
    }
}
