import Foundation
import HealthKit

struct HealthKitDashboardState: Equatable, Sendable {
    enum Authorization: String, Codable, Sendable {
        case unavailable
        case notConfigured
        case needsPermissions
        case configured
    }

    var authorization: Authorization = .notConfigured
    var steps = 0
    var activeEnergyKcal = 0
    var latestHeartRate: Int?
    var recentWorkouts: [HealthWorkoutSummary] = []

    var shouldShowConnectionCard: Bool {
        authorization == .unavailable || authorization == .notConfigured || authorization == .needsPermissions
    }
}

struct HealthWorkoutSummary: Identifiable, Equatable, Sendable {
    var id = UUID()
    var title: String
    var start: Date
    var duration: TimeInterval
    var distanceMeters: Double?
    var calories: Int?
}

final class HealthKitService {
    private let store = HKHealthStore()
    private let configuredKey = "healthKitDashboardConfigured"

    var isAvailable: Bool {
        HKHealthStore.isHealthDataAvailable()
    }

    func currentDashboardState() async -> HealthKitDashboardState {
        guard isAvailable else {
            return HealthKitDashboardState(authorization: .unavailable)
        }

        let status = authorizationState()
        guard status == .configured else {
            return HealthKitDashboardState(authorization: status)
        }

        async let steps = quantitySum(identifier: .stepCount, unit: .count())
        async let activeEnergy = quantitySum(identifier: .activeEnergyBurned, unit: .kilocalorie())
        async let heartRate = latestHeartRate()
        async let workouts = recentRunWalkWorkouts()
        let resolvedSteps = await steps
        let resolvedActiveEnergy = await activeEnergy
        let resolvedHeartRate = await heartRate
        let resolvedWorkouts = await workouts

        return HealthKitDashboardState(
            authorization: .configured,
            steps: Int(resolvedSteps.rounded()),
            activeEnergyKcal: Int(resolvedActiveEnergy.rounded()),
            latestHeartRate: resolvedHeartRate,
            recentWorkouts: resolvedWorkouts
        )
    }

    func requestDashboardAuthorization() async throws -> HealthKitDashboardState {
        guard isAvailable else {
            return HealthKitDashboardState(authorization: .unavailable)
        }

        let readTypes = Set([
            HKObjectType.quantityType(forIdentifier: .stepCount),
            HKObjectType.quantityType(forIdentifier: .activeEnergyBurned),
            HKObjectType.quantityType(forIdentifier: .heartRate),
            HKObjectType.workoutType(),
        ].compactMap { $0 })

        try await store.requestAuthorization(toShare: [], read: readTypes)
        UserDefaults.standard.set(true, forKey: configuredKey)
        return await currentDashboardState()
    }

    func writeWorkout(title: String, calories: Int, duration: TimeInterval, end: Date, distanceMeters: Double? = nil) async throws {
        guard isAvailable else { return }
        let type = title.localizedCaseInsensitiveContains("walk") ? HKWorkoutActivityType.walking : HKWorkoutActivityType.running
        let shareTypes: Set<HKSampleType> = [HKObjectType.workoutType()]
        try await store.requestAuthorization(toShare: shareTypes, read: [])

        let start = end.addingTimeInterval(-duration)
        let workout = HKWorkout(
            activityType: type,
            start: start,
            end: end,
            duration: duration,
            totalEnergyBurned: HKQuantity(unit: .kilocalorie(), doubleValue: Double(calories)),
            totalDistance: distanceMeters.map { HKQuantity(unit: .meter(), doubleValue: $0) },
            metadata: [HKMetadataKeyWorkoutBrandName: "FuelFit"]
        )
        try await store.save(workout)
    }

    private func authorizationState() -> HealthKitDashboardState.Authorization {
        guard UserDefaults.standard.bool(forKey: configuredKey) else {
            return .notConfigured
        }
        return .configured
    }

    private func quantitySum(identifier: HKQuantityTypeIdentifier, unit: HKUnit) async -> Double {
        guard let type = HKObjectType.quantityType(forIdentifier: identifier) else { return 0 }
        let predicate = HKQuery.predicateForSamples(withStart: Date.now.startOfDay, end: .now)

        return await withCheckedContinuation { continuation in
            let query = HKStatisticsQuery(quantityType: type, quantitySamplePredicate: predicate, options: .cumulativeSum) { _, statistics, _ in
                continuation.resume(returning: statistics?.sumQuantity()?.doubleValue(for: unit) ?? 0)
            }
            store.execute(query)
        }
    }

    private func latestHeartRate() async -> Int? {
        guard let type = HKObjectType.quantityType(forIdentifier: .heartRate) else { return nil }
        let predicate = HKQuery.predicateForSamples(withStart: Date.now.startOfDay, end: .now)
        let sort = NSSortDescriptor(key: HKSampleSortIdentifierEndDate, ascending: false)

        return await withCheckedContinuation { continuation in
            let query = HKSampleQuery(sampleType: type, predicate: predicate, limit: 1, sortDescriptors: [sort]) { _, samples, _ in
                guard let sample = samples?.first as? HKQuantitySample else {
                    continuation.resume(returning: nil)
                    return
                }
                let unit = HKUnit.count().unitDivided(by: .minute())
                continuation.resume(returning: Int(sample.quantity.doubleValue(for: unit).rounded()))
            }
            store.execute(query)
        }
    }

    private func recentRunWalkWorkouts() async -> [HealthWorkoutSummary] {
        let start = Calendar.current.date(byAdding: .day, value: -7, to: .now) ?? Date.now.addingTimeInterval(-604800)
        let predicate = HKQuery.predicateForSamples(withStart: start, end: .now)
        let sort = NSSortDescriptor(key: HKSampleSortIdentifierEndDate, ascending: false)

        return await withCheckedContinuation { continuation in
            let query = HKSampleQuery(sampleType: HKObjectType.workoutType(), predicate: predicate, limit: 6, sortDescriptors: [sort]) { _, samples, _ in
                let workouts = (samples as? [HKWorkout] ?? [])
                    .filter { $0.workoutActivityType == .running || $0.workoutActivityType == .walking }
                    .map { workout in
                        HealthWorkoutSummary(
                            title: workout.workoutActivityType == .running ? "Run" : "Walk",
                            start: workout.startDate,
                            duration: workout.duration,
                            distanceMeters: workout.totalDistance?.doubleValue(for: .meter()),
                            calories: workout.totalEnergyBurned.map { Int($0.doubleValue(for: .kilocalorie()).rounded()) }
                        )
                    }
                continuation.resume(returning: workouts)
            }
            store.execute(query)
        }
    }
}
