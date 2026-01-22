import 'package:opennutritracker/features/nigerian_foods/domain/entity/nigerian_food_entity.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class NigerianFoodsDataSource {
  final SupabaseClient _supabase;

  NigerianFoodsDataSource(this._supabase);

  /// Search Nigerian foods by name
  Future<List<NigerianFoodEntity>> searchFoods(String query) async {
    try {
      final response = await _supabase.from('nigerian_foods').select('''
            *,
            food_variants!inner(
              id,
              preparation,
              nutrition_per_100g!inner(*)
            )
          ''').ilike('name', '%$query%').limit(20);

      return (response as List)
          .map((json) => NigerianFoodEntity.fromJson(json))
          .toList();
    } catch (e) {
      throw Exception('Failed to search foods: $e');
    }
  }

  /// Get all Nigerian foods (with pagination)
  Future<List<NigerianFoodEntity>> getAllFoods({
    int limit = 50,
    int offset = 0,
  }) async {
    try {
      final response = await _supabase.from('nigerian_foods').select('''
            *,
            food_variants!inner(
              id,
              preparation,
              nutrition_per_100g!inner(*)
            )
          ''').range(offset, offset + limit - 1);

      return (response as List)
          .map((json) => NigerianFoodEntity.fromJson(json))
          .toList();
    } catch (e) {
      throw Exception('Failed to get foods: $e');
    }
  }

  /// Get a specific food by ID
  Future<NigerianFoodEntity?> getFoodById(String id) async {
    try {
      final response = await _supabase.from('nigerian_foods').select('''
            *,
            food_variants!inner(
              id,
              preparation,
              nutrition_per_100g!inner(*)
            )
          ''').eq('id', id).maybeSingle();

      if (response == null) return null;
      return NigerianFoodEntity.fromJson(response);
    } catch (e) {
      throw Exception('Failed to get food: $e');
    }
  }

  /// Get foods by category
  Future<List<NigerianFoodEntity>> getFoodsByCategory(String category) async {
    try {
      final response = await _supabase.from('nigerian_foods').select('''
            *,
            food_variants!inner(
              id,
              preparation,
              nutrition_per_100g!inner(*)
            )
          ''').eq('category', category).limit(50);

      return (response as List)
          .map((json) => NigerianFoodEntity.fromJson(json))
          .toList();
    } catch (e) {
      throw Exception('Failed to get foods by category: $e');
    }
  }

  /// Get popular/suggested foods (randomized)
  Future<List<NigerianFoodEntity>> getSuggestedFoods({int limit = 30}) async {
    try {
      // Get random foods using PostgreSQL's random() function
      final response = await _supabase
          .from('nigerian_foods')
          .select('''
            *,
            food_variants!inner(
              id,
              preparation,
              nutrition_per_100g!inner(*),
              food_portions(*)
            )
          ''')
          .order('id', ascending: false) // Order by random using a seed
          .limit(limit);

      // Shuffle the results for additional randomization
      final foods = (response as List)
          .map((json) => NigerianFoodEntity.fromJson(json))
          .toList();

      foods.shuffle();
      return foods;
    } catch (e) {
      throw Exception('Failed to get suggested foods: $e');
    }
  }

  /// Get vegetarian foods
  Future<List<NigerianFoodEntity>> getVegetarianFoods({int limit = 50}) async {
    try {
      final response = await _supabase
          .from('nigerian_foods')
          .select()
          .eq('is_vegetarian', true)
          .limit(limit);

      return (response as List)
          .map((json) => NigerianFoodEntity.fromJson(json))
          .toList();
    } catch (e) {
      throw Exception('Failed to get vegetarian foods: $e');
    }
  }

  /// Get vegan foods
  Future<List<NigerianFoodEntity>> getVeganFoods({int limit = 50}) async {
    try {
      final response = await _supabase
          .from('nigerian_foods')
          .select()
          .eq('is_vegan', true)
          .limit(limit);

      return (response as List)
          .map((json) => NigerianFoodEntity.fromJson(json))
          .toList();
    } catch (e) {
      throw Exception('Failed to get vegan foods: $e');
    }
  }

  /// Get foods by region
  Future<List<NigerianFoodEntity>> getFoodsByRegion(String region) async {
    try {
      final response = await _supabase
          .from('nigerian_foods')
          .select()
          .eq('region', region)
          .limit(50);

      return (response as List)
          .map((json) => NigerianFoodEntity.fromJson(json))
          .toList();
    } catch (e) {
      throw Exception('Failed to get foods by region: $e');
    }
  }
}
