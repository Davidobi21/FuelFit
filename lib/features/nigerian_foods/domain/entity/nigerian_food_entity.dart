class FoodPortion {
  final String label;
  final double grams;
  final double calories;
  final double protein;
  final double carbs;
  final double fat;

  const FoodPortion({
    required this.label,
    required this.grams,
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fat,
  });

  factory FoodPortion.fromJson(Map<String, dynamic> json) {
    return FoodPortion(
      label: json['portion_label'] as String,
      grams: (json['portion_grams'] as num).toDouble(),
      calories: (json['calories_kcal'] as num).toDouble(),
      protein: (json['protein_g'] as num).toDouble(),
      carbs: (json['carbs_g'] as num).toDouble(),
      fat: (json['fat_g'] as num).toDouble(),
    );
  }
}

class NigerianFoodEntity {
  final String id; // Changed from int to String to support UUID
  final String name;
  final String? description;
  final String? category;
  final String? subcategory;

  // Macronutrients (per 100g)
  final double calories;
  final double protein;
  final double carbohydrates;
  final double fat;
  final double fiber;
  final double sugar;

  // Available portions
  final List<FoodPortion> portions;

  // Fats breakdown
  final double? saturatedFat;
  final double? monounsaturatedFat;
  final double? polyunsaturatedFat;
  final double? transFat;
  final double? cholesterol;

  // Minerals
  final double? sodium;
  final double? potassium;
  final double? calcium;
  final double? iron;
  final double? magnesium;
  final double? phosphorus;
  final double? zinc;

  // Vitamins
  final double? vitaminA;
  final double? vitaminC;
  final double? vitaminD;
  final double? vitaminE;
  final double? vitaminK;
  final double? vitaminB1;
  final double? vitaminB2;
  final double? vitaminB3;
  final double? vitaminB6;
  final double? vitaminB12;
  final double? folate;

  // Serving information
  final String? servingSize;
  final double? servingSizeGrams;
  final String? commonMeasures;

  // Additional info
  final String? preparationMethod;
  final String? region;
  final bool isVegetarian;
  final bool isVegan;
  final String? allergens;
  final String? healthBenefits;
  final String? culturalSignificance;

  // Metadata
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const NigerianFoodEntity({
    required this.id, // Now accepts String (UUID)
    required this.name,
    this.description,
    this.category,
    this.subcategory,
    required this.calories,
    required this.protein,
    required this.carbohydrates,
    required this.fat,
    required this.fiber,
    required this.sugar,
    this.portions = const [],
    this.saturatedFat,
    this.monounsaturatedFat,
    this.polyunsaturatedFat,
    this.transFat,
    this.cholesterol,
    this.sodium,
    this.potassium,
    this.calcium,
    this.iron,
    this.magnesium,
    this.phosphorus,
    this.zinc,
    this.vitaminA,
    this.vitaminC,
    this.vitaminD,
    this.vitaminE,
    this.vitaminK,
    this.vitaminB1,
    this.vitaminB2,
    this.vitaminB3,
    this.vitaminB6,
    this.vitaminB12,
    this.folate,
    this.servingSize,
    this.servingSizeGrams,
    this.commonMeasures,
    this.preparationMethod,
    this.region,
    this.isVegetarian = false,
    this.isVegan = false,
    this.allergens,
    this.healthBenefits,
    this.culturalSignificance,
    this.createdAt,
    this.updatedAt,
  });

  factory NigerianFoodEntity.fromJson(Map<String, dynamic> json) {
    // DEBUG: Print the entire JSON structure
    print('=== NIGERIAN FOOD JSON DEBUG ===');
    print('Full JSON: $json');
    print('Keys: ${json.keys.toList()}');
    print('Has food_variants: ${json.containsKey('food_variants')}');
    if (json.containsKey('food_variants')) {
      print('food_variants type: ${json['food_variants'].runtimeType}');
      print('food_variants value: ${json['food_variants']}');
    }
    print('================================');

    // Extract nutrition data from food_variants
    Map<String, dynamic>? nutritionData;
    List<FoodPortion> portions = [];

    // Check if portions are in the top-level JSON (from toJson)
    if (json['portions'] != null && json['portions'] is List) {
      portions = (json['portions'] as List)
          .map((p) => FoodPortion.fromJson(p as Map<String, dynamic>))
          .toList();
      print('Portions loaded from top-level JSON: ${portions.length} portions');
    }

    if (json['food_variants'] != null &&
        (json['food_variants'] as List).isNotEmpty) {
      final firstVariant =
          (json['food_variants'] as List).first as Map<String, dynamic>;
      print('First variant: $firstVariant');

      // Get nutrition_per_100g from the variant
      if (firstVariant['nutrition_per_100g'] != null) {
        if (firstVariant['nutrition_per_100g'] is List &&
            (firstVariant['nutrition_per_100g'] as List).isNotEmpty) {
          nutritionData = (firstVariant['nutrition_per_100g'] as List).first
              as Map<String, dynamic>?;
        } else if (firstVariant['nutrition_per_100g'] is Map) {
          nutritionData =
              firstVariant['nutrition_per_100g'] as Map<String, dynamic>?;
        }
      }
      print('Nutrition data extracted: $nutritionData');

      // Extract portions from the variant (if not already loaded from top-level)
      if (portions.isEmpty && firstVariant['food_portions'] != null) {
        final portionsData = firstVariant['food_portions'] as List;
        portions = portionsData
            .map((p) => FoodPortion.fromJson(p as Map<String, dynamic>))
            .toList();
        print('Portions extracted from variant: ${portions.length} portions');
      }
    }

    return NigerianFoodEntity(
      id: (json['id'] ?? json['food_id'])
          .toString(), // Support both 'id' and 'food_id'
      name: json['name'] as String,
      portions: portions,
      description: json['description'] as String?,
      category: json['category'] as String?,
      subcategory: json['subcategory'] as String?,
      // Parse from nutrition_per_100g in variants
      calories: (nutritionData?['calories_kcal'] as num?)?.toDouble() ?? 0.0,
      protein: (nutritionData?['protein_g'] as num?)?.toDouble() ?? 0.0,
      carbohydrates: (nutritionData?['carbs_g'] as num?)?.toDouble() ?? 0.0,
      fat: (nutritionData?['fat_g'] as num?)?.toDouble() ?? 0.0,
      fiber: (nutritionData?['fiber_g'] as num?)?.toDouble() ?? 0.0,
      sugar: (nutritionData?['sugar_g'] as num?)?.toDouble() ?? 0.0,
      saturatedFat: nutritionData?['saturated_fat_g'] != null
          ? (nutritionData!['saturated_fat_g'] as num).toDouble()
          : null,
      monounsaturatedFat: nutritionData?['monounsaturated_fat_g'] != null
          ? (nutritionData!['monounsaturated_fat_g'] as num).toDouble()
          : null,
      polyunsaturatedFat: nutritionData?['polyunsaturated_fat_g'] != null
          ? (nutritionData!['polyunsaturated_fat_g'] as num).toDouble()
          : null,
      transFat: nutritionData?['trans_fat_g'] != null
          ? (nutritionData!['trans_fat_g'] as num).toDouble()
          : null,
      cholesterol: nutritionData?['cholesterol_mg'] != null
          ? (nutritionData!['cholesterol_mg'] as num).toDouble()
          : null,
      sodium: nutritionData?['sodium_mg'] != null
          ? (nutritionData!['sodium_mg'] as num).toDouble()
          : null,
      potassium: nutritionData?['potassium_mg'] != null
          ? (nutritionData!['potassium_mg'] as num).toDouble()
          : null,
      calcium: nutritionData?['calcium_mg'] != null
          ? (nutritionData!['calcium_mg'] as num).toDouble()
          : null,
      iron: nutritionData?['iron_mg'] != null
          ? (nutritionData!['iron_mg'] as num).toDouble()
          : null,
      magnesium: nutritionData?['magnesium_mg'] != null
          ? (nutritionData!['magnesium_mg'] as num).toDouble()
          : null,
      phosphorus: nutritionData?['phosphorus_mg'] != null
          ? (nutritionData!['phosphorus_mg'] as num).toDouble()
          : null,
      zinc: nutritionData?['zinc_mg'] != null
          ? (nutritionData!['zinc_mg'] as num).toDouble()
          : null,
      vitaminA: nutritionData?['vitamin_a_mcg'] != null
          ? (nutritionData!['vitamin_a_mcg'] as num).toDouble()
          : null,
      vitaminC: nutritionData?['vitamin_c_mg'] != null
          ? (nutritionData!['vitamin_c_mg'] as num).toDouble()
          : null,
      vitaminD: nutritionData?['vitamin_d_mcg'] != null
          ? (nutritionData!['vitamin_d_mcg'] as num).toDouble()
          : null,
      vitaminE: nutritionData?['vitamin_e_mg'] != null
          ? (nutritionData!['vitamin_e_mg'] as num).toDouble()
          : null,
      vitaminK: nutritionData?['vitamin_k_mcg'] != null
          ? (nutritionData!['vitamin_k_mcg'] as num).toDouble()
          : null,
      vitaminB1: nutritionData?['vitamin_b1_mg'] != null
          ? (nutritionData!['vitamin_b1_mg'] as num).toDouble()
          : null,
      vitaminB2: nutritionData?['vitamin_b2_mg'] != null
          ? (nutritionData!['vitamin_b2_mg'] as num).toDouble()
          : null,
      vitaminB3: nutritionData?['vitamin_b3_mg'] != null
          ? (nutritionData!['vitamin_b3_mg'] as num).toDouble()
          : null,
      vitaminB6: nutritionData?['vitamin_b6_mg'] != null
          ? (nutritionData!['vitamin_b6_mg'] as num).toDouble()
          : null,
      vitaminB12: nutritionData?['vitamin_b12_mcg'] != null
          ? (nutritionData!['vitamin_b12_mcg'] as num).toDouble()
          : null,
      folate: nutritionData?['folate_mcg'] != null
          ? (nutritionData!['folate_mcg'] as num).toDouble()
          : null,
      servingSize: json['serving_size'] as String?,
      servingSizeGrams: json['serving_size_grams'] != null
          ? (json['serving_size_grams'] as num).toDouble()
          : null,
      commonMeasures: json['common_measures'] as String?,
      preparationMethod: json['preparation_method'] as String?,
      region: json['region'] as String?,
      isVegetarian: json['is_vegetarian'] as bool? ?? false,
      isVegan: json['is_vegan'] as bool? ?? false,
      allergens: json['allergens'] as String?,
      healthBenefits: json['health_benefits'] as String?,
      culturalSignificance: json['cultural_significance'] as String?,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'category': category,
      'subcategory': subcategory,
      'calories': calories,
      'protein': protein,
      'carbohydrates': carbohydrates,
      'fat': fat,
      'fiber': fiber,
      'sugar': sugar,
      'portions': portions
          .map((p) => {
                'portion_label': p.label,
                'portion_grams': p.grams,
                'calories_kcal': p.calories,
                'protein_g': p.protein,
                'carbs_g': p.carbs,
                'fat_g': p.fat,
              })
          .toList(),
      'saturated_fat': saturatedFat,
      'monounsaturated_fat': monounsaturatedFat,
      'polyunsaturated_fat': polyunsaturatedFat,
      'trans_fat': transFat,
      'cholesterol': cholesterol,
      'sodium': sodium,
      'potassium': potassium,
      'calcium': calcium,
      'iron': iron,
      'magnesium': magnesium,
      'phosphorus': phosphorus,
      'zinc': zinc,
      'vitamin_a': vitaminA,
      'vitamin_c': vitaminC,
      'vitamin_d': vitaminD,
      'vitamin_e': vitaminE,
      'vitamin_k': vitaminK,
      'vitamin_b1': vitaminB1,
      'vitamin_b2': vitaminB2,
      'vitamin_b3': vitaminB3,
      'vitamin_b6': vitaminB6,
      'vitamin_b12': vitaminB12,
      'folate': folate,
      'serving_size': servingSize,
      'serving_size_grams': servingSizeGrams,
      'common_measures': commonMeasures,
      'preparation_method': preparationMethod,
      'region': region,
      'is_vegetarian': isVegetarian,
      'is_vegan': isVegan,
      'allergens': allergens,
      'health_benefits': healthBenefits,
      'cultural_significance': culturalSignificance,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }
}
