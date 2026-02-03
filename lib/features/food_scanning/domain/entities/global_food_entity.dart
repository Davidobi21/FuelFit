import 'package:equatable/equatable.dart';

class GlobalFoodEntity extends Equatable {
  final String id;
  final String source; // 'usda', 'openfoodfacts', 'manual'
  final String externalId;
  final String? barcode;
  final String name;
  final String? brand;
  final String? description;
  final double servingSize;
  final String servingUnit;

  // Macronutrients (per 100g)
  final double calories;
  final double protein;
  final double carbohydrates;
  final double fat;
  final double fiber;
  final double sugar;
  final double sodium;

  // Additional nutrients
  final double saturatedFat;
  final double transFat;
  final double cholesterol;
  final double potassium;
  final double vitaminA;
  final double vitaminC;
  final double calcium;
  final double iron;

  // Metadata
  final String? category;
  final String? ingredients;
  final List<String> allergens;
  final String? imageUrl;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime lastSyncedAt;

  const GlobalFoodEntity({
    required this.id,
    required this.source,
    required this.externalId,
    this.barcode,
    required this.name,
    this.brand,
    this.description,
    required this.servingSize,
    required this.servingUnit,
    required this.calories,
    required this.protein,
    required this.carbohydrates,
    required this.fat,
    this.fiber = 0,
    this.sugar = 0,
    this.sodium = 0,
    this.saturatedFat = 0,
    this.transFat = 0,
    this.cholesterol = 0,
    this.potassium = 0,
    this.vitaminA = 0,
    this.vitaminC = 0,
    this.calcium = 0,
    this.iron = 0,
    this.category,
    this.ingredients,
    this.allergens = const [],
    this.imageUrl,
    required this.createdAt,
    required this.updatedAt,
    required this.lastSyncedAt,
  });

  factory GlobalFoodEntity.fromJson(Map<String, dynamic> json) {
    return GlobalFoodEntity(
      id: json['id'] as String,
      source: json['source'] as String,
      externalId: json['external_id'] as String,
      barcode: json['barcode'] as String?,
      name: json['name'] as String,
      brand: json['brand'] as String?,
      description: json['description'] as String?,
      servingSize: (json['serving_size'] as num?)?.toDouble() ?? 100.0,
      servingUnit: json['serving_unit'] as String? ?? 'g',
      calories: (json['calories'] as num?)?.toDouble() ?? 0.0,
      protein: (json['protein'] as num?)?.toDouble() ?? 0.0,
      carbohydrates: (json['carbohydrates'] as num?)?.toDouble() ?? 0.0,
      fat: (json['fat'] as num?)?.toDouble() ?? 0.0,
      fiber: (json['fiber'] as num?)?.toDouble() ?? 0.0,
      sugar: (json['sugar'] as num?)?.toDouble() ?? 0.0,
      sodium: (json['sodium'] as num?)?.toDouble() ?? 0.0,
      saturatedFat: (json['saturated_fat'] as num?)?.toDouble() ?? 0.0,
      transFat: (json['trans_fat'] as num?)?.toDouble() ?? 0.0,
      cholesterol: (json['cholesterol'] as num?)?.toDouble() ?? 0.0,
      potassium: (json['potassium'] as num?)?.toDouble() ?? 0.0,
      vitaminA: (json['vitamin_a'] as num?)?.toDouble() ?? 0.0,
      vitaminC: (json['vitamin_c'] as num?)?.toDouble() ?? 0.0,
      calcium: (json['calcium'] as num?)?.toDouble() ?? 0.0,
      iron: (json['iron'] as num?)?.toDouble() ?? 0.0,
      category: json['category'] as String?,
      ingredients: json['ingredients'] as String?,
      allergens: json['allergens'] != null
          ? List<String>.from(json['allergens'] as List)
          : [],
      imageUrl: json['image_url'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
      lastSyncedAt: DateTime.parse(json['last_synced_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'source': source,
      'external_id': externalId,
      'barcode': barcode,
      'name': name,
      'brand': brand,
      'description': description,
      'serving_size': servingSize,
      'serving_unit': servingUnit,
      'calories': calories,
      'protein': protein,
      'carbohydrates': carbohydrates,
      'fat': fat,
      'fiber': fiber,
      'sugar': sugar,
      'sodium': sodium,
      'saturated_fat': saturatedFat,
      'trans_fat': transFat,
      'cholesterol': cholesterol,
      'potassium': potassium,
      'vitamin_a': vitaminA,
      'vitamin_c': vitaminC,
      'calcium': calcium,
      'iron': iron,
      'category': category,
      'ingredients': ingredients,
      'allergens': allergens,
      'image_url': imageUrl,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'last_synced_at': lastSyncedAt.toIso8601String(),
    };
  }

  /// Get nutrition info for a specific serving size
  Map<String, double> getNutritionForServing(double servingSizeGrams) {
    final multiplier = servingSizeGrams / 100.0; // All values are per 100g

    return {
      'calories': calories * multiplier,
      'protein': protein * multiplier,
      'carbohydrates': carbohydrates * multiplier,
      'fat': fat * multiplier,
      'fiber': fiber * multiplier,
      'sugar': sugar * multiplier,
      'sodium': sodium * multiplier,
      'saturated_fat': saturatedFat * multiplier,
      'trans_fat': transFat * multiplier,
      'cholesterol': cholesterol * multiplier,
      'potassium': potassium * multiplier,
      'vitamin_a': vitaminA * multiplier,
      'vitamin_c': vitaminC * multiplier,
      'calcium': calcium * multiplier,
      'iron': iron * multiplier,
    };
  }

  /// Get a display name with brand if available
  String get displayName {
    if (brand != null && brand!.isNotEmpty) {
      return '$brand - $name';
    }
    return name;
  }

  /// Get source display name
  String get sourceDisplayName {
    switch (source) {
      case 'usda':
        return 'USDA FoodData Central';
      case 'openfoodfacts':
        return 'Open Food Facts';
      case 'manual':
        return 'Manual Entry';
      default:
        return source;
    }
  }

  @override
  List<Object?> get props => [
        id,
        source,
        externalId,
        barcode,
        name,
        brand,
        description,
        servingSize,
        servingUnit,
        calories,
        protein,
        carbohydrates,
        fat,
        fiber,
        sugar,
        sodium,
        saturatedFat,
        transFat,
        cholesterol,
        potassium,
        vitaminA,
        vitaminC,
        calcium,
        iron,
        category,
        ingredients,
        allergens,
        imageUrl,
        createdAt,
        updatedAt,
        lastSyncedAt,
      ];
}
