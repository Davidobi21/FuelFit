import Foundation
import ZIPFoundation

enum ExportImportStatus: Equatable {
    case idle
    case loading(String)
    case success(String)
    case failure(String)
}

enum FuelFitExportImportService {
    static let exportZipFileName = "opennutritracker-export.zip"
    static let userActivityJsonFileName = "user_activity.json"
    static let userIntakeJsonFileName = "user_intake.json"
    static let trackedDayJsonFileName = "user_tracked_day.json"

    static func export(snapshot: FuelFitLocalSnapshot) throws -> URL {
        let folder = FileManager.default.temporaryDirectory.appending(path: "FuelFitExport-\(UUID().uuidString)", directoryHint: .isDirectory)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)

        try write(snapshot.activities.map(FlutterUserActivityDBO.init), to: folder.appending(path: userActivityJsonFileName))
        try write(snapshot.intakes.filter { $0.type != .activity }.map(FlutterIntakeDBO.init), to: folder.appending(path: userIntakeJsonFileName))
        try write(snapshot.trackedDays.map(FlutterTrackedDayDBO.init), to: folder.appending(path: trackedDayJsonFileName))

        let zipURL = FileManager.default.temporaryDirectory.appending(path: exportZipFileName)
        if FileManager.default.fileExists(atPath: zipURL.path) {
            try FileManager.default.removeItem(at: zipURL)
        }
        guard let archive = Archive(url: zipURL, accessMode: .create) else {
            throw ExportImportError.archiveCreateFailed
        }
        try archive.addEntry(with: userActivityJsonFileName, relativeTo: folder)
        try archive.addEntry(with: userIntakeJsonFileName, relativeTo: folder)
        try archive.addEntry(with: trackedDayJsonFileName, relativeTo: folder)
        return zipURL
    }

    static func importArchive(from url: URL) throws -> (intakes: [IntakeRecord], activities: [UserActivityRecord], trackedDays: [TrackedDayRecord]) {
        guard let archive = Archive(url: url, accessMode: .read) else {
            throw ExportImportError.archiveReadFailed
        }

        let activityDBOs: [FlutterUserActivityDBO] = try decode(userActivityJsonFileName, from: archive)
        let intakeDBOs: [FlutterIntakeDBO] = try decode(userIntakeJsonFileName, from: archive)
        let trackedDayDBOs: [FlutterTrackedDayDBO] = try decode(trackedDayJsonFileName, from: archive)
        let activities = activityDBOs.map(\.toRecord)
        let intakes = intakeDBOs.map(\.toRecord)
        let trackedDays = trackedDayDBOs.map(\.toRecord)
        guard activities.allSatisfy({ $0.duration >= 0 && $0.burnedKcal >= 0 }),
              intakes.allSatisfy({ $0.amount > 0 }),
              trackedDays.allSatisfy({ $0.calorieGoal > 0 }) else {
            throw ExportImportError.validationFailed
        }
        return (intakes, activities, trackedDays)
    }

    private static func write<T: Encodable>(_ value: T, to url: URL) throws {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        encoder.dateEncodingStrategy = .iso8601
        try encoder.encode(value).write(to: url)
    }

    private static func decode<T: Decodable>(_ name: String, from archive: Archive) throws -> T {
        guard let entry = archive[name] else {
            throw ExportImportError.missingFile(name)
        }
        var data = Data()
        _ = try archive.extract(entry) { chunk in
            data.append(chunk)
        }
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return try decoder.decode(T.self, from: data)
    }
}

private struct FlutterUserActivityDBO: Codable {
    var id: String
    var duration: Double
    var burnedKcal: Double
    var date: Date
    var physicalActivityDBO: FlutterPhysicalActivityDBO

    init(_ record: UserActivityRecord) {
        id = record.id.uuidString
        duration = record.duration
        burnedKcal = record.burnedKcal
        date = record.date
        physicalActivityDBO = FlutterPhysicalActivityDBO(record)
    }

    var toRecord: UserActivityRecord {
        UserActivityRecord(id: UUID(uuidString: id) ?? UUID(), duration: duration, burnedKcal: burnedKcal, date: date, name: physicalActivityDBO.specificActivity, met: physicalActivityDBO.mets)
    }
}

private struct FlutterPhysicalActivityDBO: Codable {
    var code: String
    var specificActivity: String
    var description: String
    var mets: Double
    var tags: [String]
    var type: String

    init(_ record: UserActivityRecord) {
        code = record.name.lowercased().replacingOccurrences(of: " ", with: "-")
        specificActivity = record.name
        description = record.name
        mets = record.met
        tags = [record.name]
        type = record.name.localizedCaseInsensitiveContains("run") ? "running" : "conditioningExercise"
    }
}

private struct FlutterIntakeDBO: Codable {
    var id: String
    var unit: String
    var amount: Double
    var type: String
    var meal: FlutterMealDBO
    var dateTime: Date

    init(_ record: IntakeRecord) {
        id = record.id.uuidString
        unit = record.unit
        amount = record.amount
        type = record.type.rawValue
        meal = FlutterMealDBO(record.meal)
        dateTime = record.dateTime
    }

    var toRecord: IntakeRecord {
        IntakeRecord(id: UUID(uuidString: id) ?? UUID(), unit: unit, amount: amount, type: IntakeType(rawValue: type) ?? .snack, meal: meal.toMeal, dateTime: dateTime)
    }
}

private struct FlutterMealDBO: Codable {
    var code: String?
    var name: String?
    var brands: String?
    var thumbnailImageUrl: String?
    var mainImageUrl: String?
    var url: String?
    var mealQuantity: String?
    var mealUnit: String?
    var servingQuantity: Double?
    var servingUnit: String?
    var servingSize: String?
    var source: String
    var nutriments: FlutterMealNutrimentsDBO

    init(_ meal: FuelFitMeal) {
        code = meal.code
        name = meal.name
        brands = meal.brands
        thumbnailImageUrl = meal.thumbnailImageUrl
        mainImageUrl = meal.mainImageUrl
        url = meal.url
        mealQuantity = meal.mealQuantity
        mealUnit = meal.mealUnit
        servingQuantity = meal.servingQuantity
        servingUnit = meal.servingUnit
        servingSize = meal.servingSize
        source = meal.source == .nigerianFoods ? "unknown" : meal.source.rawValue
        nutriments = FlutterMealNutrimentsDBO(meal.nutriments)
    }

    var toMeal: FuelFitMeal {
        FuelFitMeal(
            id: UUID(),
            code: code,
            name: name,
            brands: brands,
            thumbnailImageUrl: thumbnailImageUrl,
            mainImageUrl: mainImageUrl,
            url: url,
            mealQuantity: mealQuantity,
            mealUnit: mealUnit,
            servingQuantity: servingQuantity,
            servingUnit: servingUnit,
            servingSize: servingSize,
            source: MealSource(rawValue: source) ?? .unknown,
            nutriments: nutriments.toNutriments
        )
    }
}

private struct FlutterMealNutrimentsDBO: Codable {
    var energyKcal100: Double?
    var carbohydrates100: Double?
    var fat100: Double?
    var proteins100: Double?
    var sugars100: Double?
    var saturatedFat100: Double?
    var fiber100: Double?

    init(_ nutriments: MealNutriments) {
        energyKcal100 = nutriments.energyKcal100
        carbohydrates100 = nutriments.carbohydrates100
        fat100 = nutriments.fat100
        proteins100 = nutriments.proteins100
        sugars100 = nutriments.sugars100
        saturatedFat100 = nutriments.saturatedFat100
        fiber100 = nutriments.fiber100
    }

    var toNutriments: MealNutriments {
        MealNutriments(energyKcal100: energyKcal100, carbohydrates100: carbohydrates100, fat100: fat100, proteins100: proteins100, sugars100: sugars100, saturatedFat100: saturatedFat100, fiber100: fiber100)
    }
}

private struct FlutterTrackedDayDBO: Codable {
    var day: Date
    var calorieGoal: Double
    var caloriesTracked: Double
    var carbsGoal: Double?
    var carbsTracked: Double?
    var fatGoal: Double?
    var fatTracked: Double?
    var proteinGoal: Double?
    var proteinTracked: Double?

    init(_ record: TrackedDayRecord) {
        day = record.day
        calorieGoal = record.calorieGoal
        caloriesTracked = record.caloriesTracked
        carbsGoal = record.carbsGoal
        carbsTracked = record.carbsTracked
        fatGoal = record.fatGoal
        fatTracked = record.fatTracked
        proteinGoal = record.proteinGoal
        proteinTracked = record.proteinTracked
    }

    var toRecord: TrackedDayRecord {
        TrackedDayRecord(day: day, calorieGoal: calorieGoal, caloriesTracked: caloriesTracked, carbsGoal: carbsGoal, carbsTracked: carbsTracked, fatGoal: fatGoal, fatTracked: fatTracked, proteinGoal: proteinGoal, proteinTracked: proteinTracked)
    }
}

enum ExportImportError: LocalizedError {
    case archiveCreateFailed
    case archiveReadFailed
    case missingFile(String)
    case validationFailed

    var errorDescription: String? {
        switch self {
        case .archiveCreateFailed: return "Could not create export archive."
        case .archiveReadFailed: return "Could not read the selected archive."
        case .missingFile(let name): return "\(name) was not found in the archive."
        case .validationFailed: return "The archive contains invalid FuelFit records."
        }
    }
}
