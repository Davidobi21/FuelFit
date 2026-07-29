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
    static func search(for query: String, segment: FoodSearchSegment, snapshot: FuelFitLocalSnapshot) async -> [FoodSearchResult] {
        let local = results(for: query, segment: segment, snapshot: snapshot)
        guard segment == .all, query.trimmingCharacters(in: .whitespacesAndNewlines).count >= 2 else {
            return local
        }

        do {
            let remote = try await searchOpenFoodFacts(query: query)
            return merge(local + remote.map { meal in
                FoodSearchResult(meal: meal, subtitle: subtitle(for: meal), sourceLabel: label(for: meal.source))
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
            sourceMeals = sampleFoods + snapshot.customFoods + snapshot.savedMeals + snapshot.savedFoods + localRecent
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
            FoodSearchResult(meal: meal, subtitle: subtitle(for: meal), sourceLabel: label(for: meal.source))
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

    static func defaultSuggestions(snapshot: FuelFitLocalSnapshot) -> [FoodSearchResult] {
        results(for: "", segment: .all, snapshot: snapshot)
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

    private static func label(for source: MealSource) -> String {
        switch source {
        case .unknown: return "Food source"
        case .custom: return "My foods"
        case .off: return "Open Food Facts"
        case .fdc: return "USDA/FDC"
        case .nigerianFoods: return "Nigerian foods"
        }
    }

    static let sampleFoods: [FuelFitMeal] = [
        FuelFitMeal(
            id: UUID(uuidString: "23D7A5AA-9D20-4A56-B924-001100110001")!,
            code: "nigeria-jollof-rice",
            name: "Jollof rice",
            brands: "Nigerian foods",
            mealQuantity: "100",
            mealUnit: "g",
            servingQuantity: 220,
            servingUnit: "plate",
            servingSize: "1 plate",
            source: .nigerianFoods,
            nutriments: MealNutriments(energyKcal100: 176, carbohydrates100: 31, fat100: 4, proteins100: 4, sugars100: 3, saturatedFat100: 1, fiber100: 2)
        ),
        FuelFitMeal(
            id: UUID(uuidString: "23D7A5AA-9D20-4A56-B924-001100110002")!,
            code: "nigeria-egusi-soup",
            name: "Egusi soup",
            brands: "Nigerian foods",
            mealQuantity: "100",
            mealUnit: "g",
            servingQuantity: 250,
            servingUnit: "bowl",
            servingSize: "1 bowl",
            source: .nigerianFoods,
            nutriments: MealNutriments(energyKcal100: 212, carbohydrates100: 8, fat100: 16, proteins100: 10, sugars100: 2, saturatedFat100: 4, fiber100: 3)
        ),
        FuelFitMeal(
            id: UUID(uuidString: "23D7A5AA-9D20-4A56-B924-001100110003")!,
            code: "fdc-chicken-breast",
            name: "Chicken breast, grilled",
            brands: "USDA foundation",
            mealQuantity: "100",
            mealUnit: "g",
            servingQuantity: 100,
            servingUnit: "g",
            servingSize: "100 g",
            source: .fdc,
            nutriments: MealNutriments(energyKcal100: 165, carbohydrates100: 0, fat100: 3.6, proteins100: 31, sugars100: 0, saturatedFat100: 1, fiber100: 0)
        ),
        FuelFitMeal(
            id: UUID(uuidString: "23D7A5AA-9D20-4A56-B924-001100110004")!,
            code: "off-oats",
            name: "Rolled oats",
            brands: "Open Food Facts",
            mealQuantity: "100",
            mealUnit: "g",
            servingQuantity: 40,
            servingUnit: "serving",
            servingSize: "40 g",
            source: .off,
            nutriments: MealNutriments(energyKcal100: 379, carbohydrates100: 67.7, fat100: 6.5, proteins100: 13.2, sugars100: 1, saturatedFat100: 1.1, fiber100: 10)
        )
    ]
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
