import Foundation

struct DailySummary: Equatable, Sendable {
    let caloriesConsumed: Int
    let caloriesBurned: Int
    let calorieGoal: Int
    let proteinGrams: Int
    let proteinGoal: Int
    let carbsGrams: Int
    let carbsGoal: Int
    let fatGrams: Int
    let fatGoal: Int
    let waterMilliliters: Int
    let waterGoal: Int
    let sugarGrams: Int
    let fiberGrams: Int
    let healthScore: Int
    let streakDays: Int
    let healthSteps: Int?
    let activeEnergy: Int?
    let heartRate: Int?
    let hasHealthPermission: Bool
    let shouldShowHealthConnectionCard: Bool

    static let preview = DailySummary(
        caloriesConsumed: 1_240,
        caloriesBurned: 0,
        calorieGoal: 2_100,
        proteinGrams: 74,
        proteinGoal: 120,
        carbsGrams: 142,
        carbsGoal: 240,
        fatGrams: 38,
        fatGoal: 70,
        waterMilliliters: 1_250,
        waterGoal: 2_500,
        sugarGrams: 0,
        fiberGrams: 0,
        healthScore: 0,
        streakDays: 0,
        healthSteps: nil,
        activeEnergy: nil,
        heartRate: nil,
        hasHealthPermission: false,
        shouldShowHealthConnectionCard: true
    )
}

struct Meal: Identifiable, Hashable, Sendable {
    let id: UUID
    let name: String
    let mealType: String
    let calories: Int
    let time: String
    let symbol: String
    let sourceIntakeID: UUID?

    static let preview = [
        Meal(id: UUID(), name: "Oatmeal with banana", mealType: "Breakfast", calories: 430, time: "8:24 AM", symbol: "sun.max.fill", sourceIntakeID: nil),
        Meal(id: UUID(), name: "Jollof rice and chicken", mealType: "Lunch", calories: 610, time: "1:12 PM", symbol: "fork.knife", sourceIntakeID: nil),
        Meal(id: UUID(), name: "Greek yogurt", mealType: "Snack", calories: 200, time: "4:05 PM", symbol: "leaf.fill", sourceIntakeID: nil)
    ]
}
