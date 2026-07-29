import Foundation

enum FoodScanningLookupState: Equatable {
    case idle
    case lookingUp(String)
    case found(FuelFitMeal)
    case notFound(String)
    case failed(String)
}

final class FoodScanningService {
    private let configuration: AppConfiguration?

    init(configuration: AppConfiguration? = try? AppConfiguration()) {
        self.configuration = configuration
    }

    func lookupFoodByBarcode(_ barcode: String) async -> FuelFitMeal? {
        if let remote = await lookupViaSupabaseFunction(barcode) {
            return remote
        }
        if let off = await lookupViaOpenFoodFacts(barcode) {
            return off
        }
        return FoodSearchService.sampleFoods.first { $0.code == barcode }
    }

    func getFoodById(_ id: String) async -> FuelFitMeal? {
        guard let configuration else { return nil }
        var components = URLComponents(url: configuration.supabaseURL.appending(path: "rest/v1/global_foods"), resolvingAgainstBaseURL: false)
        components?.queryItems = [
            URLQueryItem(name: "id", value: "eq.\(id)"),
            URLQueryItem(name: "select", value: "*"),
            URLQueryItem(name: "limit", value: "1")
        ]
        guard let url = components?.url else { return nil }
        var request = URLRequest(url: url)
        await applySupabaseHeaders(to: &request, configuration: configuration)

        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            guard (response as? HTTPURLResponse)?.statusCode == 200 else { return nil }
            let foods = try JSONDecoder().decode([GlobalFoodDTO].self, from: data)
            return foods.first?.toMeal()
        } catch {
            return nil
        }
    }

    func recentSyncLogs(limit: Int = 10) async -> [FoodSyncLogDTO] {
        guard let configuration else { return [] }
        var components = URLComponents(url: configuration.supabaseURL.appending(path: "rest/v1/food_sync_log"), resolvingAgainstBaseURL: false)
        components?.queryItems = [
            URLQueryItem(name: "select", value: "*"),
            URLQueryItem(name: "order", value: "started_at.desc"),
            URLQueryItem(name: "limit", value: "\(limit)")
        ]
        guard let url = components?.url else { return [] }
        var request = URLRequest(url: url)
        await applySupabaseHeaders(to: &request, configuration: configuration)

        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            guard (response as? HTTPURLResponse)?.statusCode == 200 else { return [] }
            return try JSONDecoder().decode([FoodSyncLogDTO].self, from: data)
        } catch {
            return []
        }
    }

    private func lookupViaSupabaseFunction(_ barcode: String) async -> FuelFitMeal? {
        guard let configuration else { return nil }
        var request = URLRequest(url: configuration.supabaseURL.appending(path: "functions/v1/lookup-food-barcode"))
        request.httpMethod = "POST"
        request.timeoutInterval = 10
        await applySupabaseHeaders(to: &request, configuration: configuration)
        request.httpBody = try? JSONEncoder().encode(["barcode": barcode])

        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            guard (response as? HTTPURLResponse)?.statusCode == 200 else { return nil }
            let decoded = try JSONDecoder().decode(BarcodeLookupResponseDTO.self, from: data)
            return decoded.food?.toMeal()
        } catch {
            return nil
        }
    }

    private func lookupViaOpenFoodFacts(_ barcode: String) async -> FuelFitMeal? {
        guard let url = URL(string: "https://world.openfoodfacts.org/api/v2/product/\(barcode).json") else { return nil }
        var request = URLRequest(url: url)
        request.timeoutInterval = 8
        request.setValue("FuelFit iOS - barcode lookup", forHTTPHeaderField: "User-Agent")

        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            guard (response as? HTTPURLResponse)?.statusCode == 200 else { return nil }
            let decoded = try JSONDecoder().decode(OpenFoodFactsProductResponseDTO.self, from: data)
            guard decoded.status == 1, let product = decoded.product else { return nil }
            return product.toMeal()
        } catch {
            return nil
        }
    }

    private func applySupabaseHeaders(to request: inout URLRequest, configuration: AppConfiguration) async {
        request.setValue(configuration.supabaseKey, forHTTPHeaderField: "apikey")
        let accessToken: String
        if let client = SupabaseService.shared.client,
           let session = try? await client.auth.session {
            accessToken = session.accessToken
        } else {
            accessToken = configuration.supabaseKey
        }
        request.setValue("Bearer \(accessToken)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
    }
}

struct BarcodeLookupResponseDTO: Codable {
    var success: Bool?
    var food: GlobalFoodDTO?
}

struct OpenFoodFactsProductResponseDTO: Codable {
    var status: Int?
    var product: OpenFoodFactsProductDTO?
}

struct GlobalFoodDTO: Codable {
    var id: String?
    var barcode: String?
    var name: String?
    var brand: String?
    var imageUrl: String?
    var calories: Double?
    var protein: Double?
    var carbohydrates: Double?
    var fat: Double?
    var sugar: Double?
    var fiber: Double?
    var category: String?

    enum CodingKeys: String, CodingKey {
        case id
        case barcode
        case name
        case brand
        case imageUrl = "image_url"
        case calories
        case protein
        case carbohydrates
        case fat
        case sugar
        case fiber
        case category
    }

    func toMeal() -> FuelFitMeal {
        FuelFitMeal(
            id: UUID(),
            code: barcode ?? id,
            name: name,
            brands: brand,
            thumbnailImageUrl: imageUrl,
            mainImageUrl: imageUrl,
            mealQuantity: "100",
            mealUnit: "g",
            servingQuantity: 100,
            servingUnit: "g",
            servingSize: "100 g",
            source: .fdc,
            nutriments: MealNutriments(
                energyKcal100: calories,
                carbohydrates100: carbohydrates,
                fat100: fat,
                proteins100: protein,
                sugars100: sugar,
                fiber100: fiber
            )
        )
    }
}

struct FoodSyncLogDTO: Codable, Identifiable, Hashable {
    var id: String
    var source: String?
    var status: String?
    var startedAt: Date?
    var completedAt: Date?
    var recordsSynced: Int?

    enum CodingKeys: String, CodingKey {
        case id
        case source
        case status
        case startedAt = "started_at"
        case completedAt = "completed_at"
        case recordsSynced = "records_synced"
    }
}
