import 'package:supabase_flutter/supabase_flutter.dart';
import '../domain/entities/global_food_entity.dart';

class FoodScanningDataSource {
  final SupabaseClient _supabase;

  FoodScanningDataSource(this._supabase);

  /// Lookup food by barcode
  /// First checks local database, then falls back to external APIs
  Future<GlobalFoodEntity?> lookupFoodByBarcode(String barcode) async {
    try {
      final response = await _supabase.functions.invoke(
        'lookup-food-barcode',
        body: {'barcode': barcode},
      );

      if (response.status == 200 && response.data != null) {
        final data = response.data as Map<String, dynamic>;
        if (data['success'] == true && data['food'] != null) {
          return GlobalFoodEntity.fromJson(data['food']);
        }
      }

      return null;
    } catch (e) {
      print('Error looking up barcode: $e');
      return null;
    }
  }

  /// Search for foods by name in the global database
  Future<List<GlobalFoodEntity>> searchFoods(String query,
      {int limit = 20}) async {
    try {
      final response = await _supabase
          .from('global_foods')
          .select()
          .textSearch('name', query, config: 'english')
          .limit(limit);

      return (response as List)
          .map((json) => GlobalFoodEntity.fromJson(json))
          .toList();
    } catch (e) {
      print('Error searching foods: $e');
      return [];
    }
  }

  /// Get food by ID
  Future<GlobalFoodEntity?> getFoodById(String id) async {
    try {
      final response =
          await _supabase.from('global_foods').select().eq('id', id).single();

      return GlobalFoodEntity.fromJson(response);
    } catch (e) {
      print('Error getting food by ID: $e');
      return null;
    }
  }

  /// Get recently synced foods
  Future<List<GlobalFoodEntity>> getRecentFoods({int limit = 50}) async {
    try {
      final response = await _supabase
          .from('global_foods')
          .select()
          .order('last_synced_at', ascending: false)
          .limit(limit);

      return (response as List)
          .map((json) => GlobalFoodEntity.fromJson(json))
          .toList();
    } catch (e) {
      print('Error getting recent foods: $e');
      return [];
    }
  }

  /// Get foods by category
  Future<List<GlobalFoodEntity>> getFoodsByCategory(String category,
      {int limit = 50}) async {
    try {
      final response = await _supabase
          .from('global_foods')
          .select()
          .eq('category', category)
          .limit(limit);

      return (response as List)
          .map((json) => GlobalFoodEntity.fromJson(json))
          .toList();
    } catch (e) {
      print('Error getting foods by category: $e');
      return [];
    }
  }

  /// Trigger manual sync (for admin/testing purposes)
  Future<bool> triggerFoodSync({String source = 'all'}) async {
    try {
      if (source == 'all' || source == 'usda') {
        await _supabase.functions.invoke(
          'sync-usda-foods',
          body: {
            'syncType': 'incremental',
            'pageSize': 100,
            'maxPages': 10,
          },
        );
      }

      if (source == 'all' || source == 'openfoodfacts') {
        await _supabase.functions.invoke(
          'sync-openfoodfacts',
          body: {
            'syncType': 'incremental',
            'pageSize': 100,
            'maxPages': 10,
          },
        );
      }

      return true;
    } catch (e) {
      print('Error triggering food sync: $e');
      return false;
    }
  }

  /// Get sync status/logs
  Future<List<Map<String, dynamic>>> getSyncLogs({int limit = 10}) async {
    try {
      final response = await _supabase
          .from('food_sync_log')
          .select()
          .order('started_at', ascending: false)
          .limit(limit);

      return (response as List).cast<Map<String, dynamic>>();
    } catch (e) {
      print('Error getting sync logs: $e');
      return [];
    }
  }
}
