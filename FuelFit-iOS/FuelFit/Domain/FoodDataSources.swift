import Foundation

struct FoodSearchResult: Identifiable, Hashable {
    var id: UUID { meal.id }
    var meal: FuelFitMeal
    var subtitle: String
    var sourceLabel: String
}

enum FoodSearchSegment: String, CaseIterable, Identifiable {
    case all = "All"
    case myFoods = "My foods"
    case myMeals = "My meals"
    case savedFoods = "Saved foods"

    var id: String { rawValue }
}

enum FoodSearchService {
    private static let landingCacheKey = "fuelfit.food.landing.cache.v1"
    private static let landingCacheDateKey = "fuelfit.food.landing.cache.date.v1"
    private static let landingCacheLifetime: TimeInterval = 6 * 60 * 60
    private static let landingPoolLimit = 60

    static func search(for query: String, segment: FoodSearchSegment, snapshot: FuelFitLocalSnapshot) async -> [FoodSearchResult] {
        let local = results(for: query, segment: segment, snapshot: snapshot)
        guard segment == .all, query.trimmingCharacters(in: .whitespacesAndNewlines).count >= 2 else {
            return local
        }

        do {
            let supabaseFoods = await searchSupabaseFoods(query: query)
            let remote = try await searchOpenFoodFacts(query: query)
            let combinedRemote = supabaseFoods + remote
            return merge(local + combinedRemote.map { meal in
                FoodSearchResult(meal: meal, subtitle: subtitle(for: meal), sourceLabel: "")
            })
        } catch {
            return local
        }
    }

    static func results(for query: String, segment: FoodSearchSegment, snapshot: FuelFitLocalSnapshot) -> [FoodSearchResult] {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        let localRecent = recentMeals(from: snapshot)
        let sourceMeals: [FuelFitMeal]

        switch segment {
        case .all:
            sourceMeals = snapshot.customFoods + snapshot.savedMeals + snapshot.savedFoods + localRecent
        case .myFoods:
            sourceMeals = snapshot.customFoods
        case .myMeals:
            sourceMeals = snapshot.savedMeals + localRecent
        case .savedFoods:
            sourceMeals = snapshot.savedFoods
        }

        let filtered = trimmed.isEmpty ? sourceMeals : sourceMeals.filter { meal in
            [meal.name, meal.brands, meal.code, meal.source.rawValue]
                .compactMap { $0?.localizedCaseInsensitiveContains(trimmed) }
                .contains(true)
        }

        return unique(filtered).map { meal in
            FoodSearchResult(meal: meal, subtitle: subtitle(for: meal), sourceLabel: "")
        }
    }

    private static func searchOpenFoodFacts(query: String) async throws -> [FuelFitMeal] {
        var components = URLComponents(string: "https://world.openfoodfacts.org/cgi/search.pl")!
        components.queryItems = [
            URLQueryItem(name: "search_terms", value: query),
            URLQueryItem(name: "search_simple", value: "1"),
            URLQueryItem(name: "action", value: "process"),
            URLQueryItem(name: "json", value: "1"),
            URLQueryItem(name: "page_size", value: "20")
        ]
        guard let url = components.url else { return [] }
        var request = URLRequest(url: url)
        request.timeoutInterval = 8
        request.setValue("FuelFit iOS - native food search", forHTTPHeaderField: "User-Agent")
        let (data, response) = try await URLSession.shared.data(for: request)
        guard (response as? HTTPURLResponse)?.statusCode == 200 else { return [] }
        let decoder = JSONDecoder()
        let dto = try decoder.decode(OpenFoodFactsSearchResponseDTO.self, from: data)
        return dto.products.map { $0.toMeal() }
    }

    private static func searchSupabaseFoods(query: String) async -> [FuelFitMeal] {
        guard let configuration = try? AppConfiguration() else { return [] }
        async let globalFoods = searchGlobalFoods(query: query, configuration: configuration)
        async let nigerianFoods = searchNigerianFoods(query: query, configuration: configuration)
        let resolved = await (globalFoods, nigerianFoods)
        return resolved.0 + resolved.1
    }

    private static func searchGlobalFoods(query: String, configuration: AppConfiguration) async -> [FuelFitMeal] {
        var components = URLComponents(url: configuration.supabaseURL.appending(path: "rest/v1/global_foods"), resolvingAgainstBaseURL: false)
        components?.queryItems = [
            URLQueryItem(name: "select", value: "*"),
            URLQueryItem(name: "name", value: "ilike.*\(query)*"),
            URLQueryItem(name: "limit", value: "20")
        ]
        guard let url = components?.url else { return [] }
        var request = URLRequest(url: url)
        await applySupabaseHeaders(to: &request, configuration: configuration)

        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            guard (response as? HTTPURLResponse)?.statusCode == 200 else { return [] }
            return try JSONDecoder().decode([GlobalFoodDTO].self, from: data).map { $0.toMeal() }
        } catch {
            return []
        }
    }

    private static func searchNigerianFoods(query: String, configuration: AppConfiguration) async -> [FuelFitMeal] {
        var components = URLComponents(url: configuration.supabaseURL.appending(path: "rest/v1/nigerian_foods"), resolvingAgainstBaseURL: false)
        components?.queryItems = [
            URLQueryItem(name: "select", value: "*,food_variants(id,preparation,nutrition_per_100g(*),food_portions(*))"),
            URLQueryItem(name: "name", value: "ilike.*\(query)*"),
            URLQueryItem(name: "limit", value: "20")
        ]
        guard let url = components?.url else { return [] }
        var request = URLRequest(url: url)
        await applySupabaseHeaders(to: &request, configuration: configuration)

        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            guard (response as? HTTPURLResponse)?.statusCode == 200 else { return [] }
            return try JSONDecoder().decode([SupabaseNigerianFoodDTO].self, from: data).map { $0.toMeal() }
        } catch {
            return []
        }
    }

    private static func applySupabaseHeaders(to request: inout URLRequest, configuration: AppConfiguration) async {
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

    static func defaultSuggestions(snapshot: FuelFitLocalSnapshot) -> [FoodSearchResult] {
        results(for: "", segment: .all, snapshot: snapshot)
    }

    static func landingSuggestions(snapshot: FuelFitLocalSnapshot) -> [FoodSearchResult] {
        let local = recentMeals(from: snapshot) + snapshot.savedFoods + snapshot.customFoods
        let pool = unique(local + cachedLandingMeals())
        return Array(pool.shuffled().prefix(10)).map { meal in
            FoodSearchResult(meal: meal, subtitle: subtitle(for: meal), sourceLabel: "")
        }
    }

    static func refreshLandingSuggestions(snapshot: FuelFitLocalSnapshot) async -> [FoodSearchResult] {
        await prefetchLandingSuggestions()
        return landingSuggestions(snapshot: snapshot)
    }

    static func prefetchLandingSuggestions() async {
        let defaults = UserDefaults.standard
        let cachedDate = defaults.object(forKey: landingCacheDateKey) as? Date
        let cacheIsFresh = cachedDate.map { Date.now.timeIntervalSince($0) < landingCacheLifetime } ?? false
        guard !cacheIsFresh || cachedLandingMeals().count < 10 else { return }

        let remote = await fetchLandingFoods()
        guard !remote.isEmpty else { return }
        let pool = Array(unique(remote).shuffled().prefix(landingPoolLimit))
        guard let encoded = try? JSONEncoder().encode(pool) else { return }
        defaults.set(encoded, forKey: landingCacheKey)
        defaults.set(Date.now, forKey: landingCacheDateKey)
    }

    private static func cachedLandingMeals() -> [FuelFitMeal] {
        guard let data = UserDefaults.standard.data(forKey: landingCacheKey),
              let meals = try? JSONDecoder().decode([FuelFitMeal].self, from: data) else {
            return []
        }
        return meals
    }

    private static func fetchLandingFoods() async -> [FuelFitMeal] {
        guard let configuration = try? AppConfiguration() else { return [] }
        async let globalFoods = fetchGlobalLandingFoods(configuration: configuration)
        async let nigerianFoods = fetchNigerianLandingFoods(configuration: configuration)
        let resolved = await (globalFoods, nigerianFoods)
        return resolved.0 + resolved.1
    }

    private static func fetchGlobalLandingFoods(configuration: AppConfiguration) async -> [FuelFitMeal] {
        var components = URLComponents(url: configuration.supabaseURL.appending(path: "rest/v1/global_foods"), resolvingAgainstBaseURL: false)
        components?.queryItems = [
            URLQueryItem(name: "select", value: "*"),
            URLQueryItem(name: "limit", value: "40")
        ]
        guard let url = components?.url else { return [] }
        var request = URLRequest(url: url)
        await applySupabaseHeaders(to: &request, configuration: configuration)

        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            guard (response as? HTTPURLResponse)?.statusCode == 200 else { return [] }
            return try JSONDecoder().decode([GlobalFoodDTO].self, from: data).map { $0.toMeal() }
        } catch {
            return []
        }
    }

    private static func fetchNigerianLandingFoods(configuration: AppConfiguration) async -> [FuelFitMeal] {
        var components = URLComponents(url: configuration.supabaseURL.appending(path: "rest/v1/nigerian_foods"), resolvingAgainstBaseURL: false)
        components?.queryItems = [
            URLQueryItem(name: "select", value: "*,food_variants(id,preparation,nutrition_per_100g(*),food_portions(*))"),
            URLQueryItem(name: "limit", value: "30")
        ]
        guard let url = components?.url else { return [] }
        var request = URLRequest(url: url)
        await applySupabaseHeaders(to: &request, configuration: configuration)

        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            guard (response as? HTTPURLResponse)?.statusCode == 200 else { return [] }
            return try JSONDecoder().decode([SupabaseNigerianFoodDTO].self, from: data).map { $0.toMeal() }
        } catch {
            return []
        }
    }

    private static func recentMeals(from snapshot: FuelFitLocalSnapshot) -> [FuelFitMeal] {
        unique(snapshot.intakes.sorted { $0.dateTime > $1.dateTime }.map(\.meal))
    }

    private static func unique(_ meals: [FuelFitMeal]) -> [FuelFitMeal] {
        var seen = Set<String>()
        return meals.filter { meal in
            let key = meal.code ?? meal.name ?? meal.id.uuidString
            return seen.insert(key).inserted
        }
    }

    private static func merge(_ results: [FoodSearchResult]) -> [FoodSearchResult] {
        var seen = Set<String>()
        return results.filter { result in
            let key = result.meal.code ?? result.meal.name ?? result.meal.id.uuidString
            return seen.insert(key).inserted
        }
    }

    private static func subtitle(for meal: FuelFitMeal) -> String {
        let calories = Int((meal.nutriments.energyKcal100 ?? 0).rounded())
        let protein = Int((meal.nutriments.proteins100 ?? 0).rounded())
        let unit = meal.servingSize ?? meal.mealUnit ?? "100 g"
        if let brand = meal.brands, !brand.isEmpty {
            return "\(brand) · \(calories) kcal · \(protein)g protein · \(unit)"
        }
        return "\(calories) kcal · \(protein)g protein · \(unit)"
    }

}

struct OpenFoodFactsSearchResponseDTO: Codable {
    var products: [OpenFoodFactsProductDTO]
}

struct OpenFoodFactsProductDTO: Codable {
    var code: String?
    var productName: String?
    var brands: String?
    var imageThumbUrl: String?
    var imageUrl: String?
    var url: String?
    var nutriments: OpenFoodFactsNutrimentsDTO?

    enum CodingKeys: String, CodingKey {
        case code
        case productName = "product_name"
        case brands
        case imageThumbUrl = "image_thumb_url"
        case imageUrl = "image_url"
        case url
        case nutriments
    }

    func toMeal() -> FuelFitMeal {
        FuelFitMeal(
            id: UUID(),
            code: code,
            name: productName,
            brands: brands,
            thumbnailImageUrl: imageThumbUrl,
            mainImageUrl: imageUrl,
            url: url,
            mealQuantity: "100",
            mealUnit: "g",
            servingQuantity: 100,
            servingUnit: "g",
            servingSize: "100 g",
            source: .off,
            nutriments: nutriments?.toNutriments() ?? MealNutriments()
        )
    }
}

struct OpenFoodFactsNutrimentsDTO: Codable {
    var energyKcal100g: Double?
    var carbohydrates100g: Double?
    var fat100g: Double?
    var proteins100g: Double?
    var sugars100g: Double?
    var saturatedFat100g: Double?
    var fiber100g: Double?

    enum CodingKeys: String, CodingKey {
        case energyKcal100g = "energy-kcal_100g"
        case carbohydrates100g = "carbohydrates_100g"
        case fat100g = "fat_100g"
        case proteins100g = "proteins_100g"
        case sugars100g = "sugars_100g"
        case saturatedFat100g = "saturated-fat_100g"
        case fiber100g = "fiber_100g"
    }

    func toNutriments() -> MealNutriments {
        MealNutriments(
            energyKcal100: energyKcal100g,
            carbohydrates100: carbohydrates100g,
            fat100: fat100g,
            proteins100: proteins100g,
            sugars100: sugars100g,
            saturatedFat100: saturatedFat100g,
            fiber100: fiber100g
        )
    }
}

struct FDCFoodDTO: Codable {
    var fdcId: Int?
    var description: String?
    var brandOwner: String?
    var foodNutrients: [FDCFoodNutrientDTO]?

    func toMeal() -> FuelFitMeal {
        let nutrientMap = (foodNutrients ?? []).reduce(into: [String: Double]()) { result, nutrient in
            guard let name = nutrient.nutrientName?.lowercased(), let value = nutrient.value else { return }
            result[name] = value
        }
        return FuelFitMeal(
            id: UUID(),
            code: fdcId.map(String.init),
            name: description,
            brands: brandOwner,
            mealQuantity: "100",
            mealUnit: "g",
            servingQuantity: 100,
            servingUnit: "g",
            servingSize: "100 g",
            source: .fdc,
            nutriments: MealNutriments(
                energyKcal100: nutrientMap["energy"] ?? nutrientMap["energy (atwater general factors)"],
                carbohydrates100: nutrientMap["carbohydrate, by difference"],
                fat100: nutrientMap["total lipid (fat)"],
                proteins100: nutrientMap["protein"],
                sugars100: nutrientMap["sugars, total including nlea"],
                saturatedFat100: nutrientMap["fatty acids, total saturated"],
                fiber100: nutrientMap["fiber, total dietary"]
            )
        )
    }
}

struct FDCFoodNutrientDTO: Codable {
    var nutrientName: String?
    var value: Double?
    var unitName: String?
}

struct SupabaseFDCFoodDTO: Codable {
    var id: String?
    var name: String?
    var brand: String?
    var calories100: Double?
    var carbs100: Double?
    var fat100: Double?
    var protein100: Double?

    func toMeal() -> FuelFitMeal {
        FuelFitMeal(
            id: UUID(),
            code: id,
            name: name,
            brands: brand,
            mealQuantity: "100",
            mealUnit: "g",
            servingQuantity: 100,
            servingUnit: "g",
            servingSize: "100 g",
            source: .fdc,
            nutriments: MealNutriments(energyKcal100: calories100, carbohydrates100: carbs100, fat100: fat100, proteins100: protein100)
        )
    }
}

struct NigerianFoodEntityDTO: Codable {
    var id: String?
    var name: String
    var calories: Double
    var protein: Double
    var carbohydrates: Double
    var fat: Double
    var portions: [NigerianFoodPortionDTO]

    func toMeal() -> FuelFitMeal {
        let portion = portions.first
        return FuelFitMeal(
            id: UUID(),
            code: id,
            name: name,
            brands: "Nigerian foods",
            mealQuantity: "100",
            mealUnit: "g",
            servingQuantity: portion?.grams,
            servingUnit: portion?.label,
            servingSize: portion?.label,
            source: .nigerianFoods,
            nutriments: MealNutriments(energyKcal100: calories, carbohydrates100: carbohydrates, fat100: fat, proteins100: protein)
        )
    }
}

struct NigerianFoodPortionDTO: Codable, Hashable {
    var label: String
    var grams: Double
    var calories: Double
    var protein: Double
    var carbs: Double
    var fat: Double
}

private struct SupabaseNigerianFoodDTO: Codable {
    var id: String?
    var name: String?
    var description: String?
    var category: String?
    var foodVariants: [SupabaseNigerianVariantDTO]?

    enum CodingKeys: String, CodingKey {
        case id, name, description, category
        case foodVariants = "food_variants"
    }

    func toMeal() -> FuelFitMeal {
        let variant = foodVariants?.first
        let nutrition = variant?.nutritionPer100g?.first
        let portion = variant?.foodPortions?.first
        return FuelFitMeal(
            id: UUID(),
            code: id,
            name: name,
            brands: "Nigerian foods",
            mealQuantity: "100",
            mealUnit: "g",
            servingQuantity: portion?.grams,
            servingUnit: portion?.label ?? portion?.name,
            servingSize: portion?.label ?? portion?.name,
            source: .nigerianFoods,
            nutriments: MealNutriments(
                energyKcal100: nutrition?.calories,
                carbohydrates100: nutrition?.carbs ?? nutrition?.carbohydrates,
                fat100: nutrition?.fat ?? nutrition?.fats,
                proteins100: nutrition?.protein,
                sugars100: nutrition?.sugar,
                fiber100: nutrition?.fiber
            )
        )
    }
}

private struct SupabaseNigerianVariantDTO: Codable {
    var id: String?
    var preparation: String?
    var nutritionPer100g: [SupabaseNigerianNutritionDTO]?
    var foodPortions: [SupabaseNigerianPortionDTO]?

    enum CodingKeys: String, CodingKey {
        case id, preparation
        case nutritionPer100g = "nutrition_per_100g"
        case foodPortions = "food_portions"
    }
}

private struct SupabaseNigerianNutritionDTO: Codable {
    var calories: Double?
    var protein: Double?
    var carbs: Double?
    var carbohydrates: Double?
    var fat: Double?
    var fats: Double?
    var sugar: Double?
    var fiber: Double?

    enum CodingKeys: String, CodingKey {
        case calories, protein, carbs, carbohydrates, fat, fats, sugar, fiber
    }
}

private struct SupabaseNigerianPortionDTO: Codable {
    var label: String?
    var name: String?
    var grams: Double?
    var calories: Double?
}
