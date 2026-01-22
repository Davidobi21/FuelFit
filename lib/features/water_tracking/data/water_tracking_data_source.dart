import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:opennutritracker/features/water_tracking/domain/entity/water_intake_entity.dart';

/// Data source for water intake tracking
/// Handles all database operations for water logging
class WaterTrackingDataSource {
  final SupabaseClient _supabase;

  WaterTrackingDataSource(this._supabase);

  /// Log water intake
  Future<WaterIntakeEntity> logWaterIntake(double amountFlOz) async {
    final userId = _supabase.auth.currentUser?.id;
    if (userId == null) throw Exception('User not authenticated');

    final now = DateTime.now();
    final data = {
      'user_id': userId,
      'amount_fl_oz': amountFlOz,
      'logged_at': now.toIso8601String(),
      'logged_date': DateTime(now.year, now.month, now.day)
          .toIso8601String()
          .split('T')[0],
    };

    final response =
        await _supabase.from('water_intake').insert(data).select().single();

    return WaterIntakeEntity.fromJson(response);
  }

  /// Get daily water intake total for a specific date
  Future<double> getDailyWaterIntake(DateTime date) async {
    final userId = _supabase.auth.currentUser?.id;
    if (userId == null) throw Exception('User not authenticated');

    final dateString = DateTime(date.year, date.month, date.day)
        .toIso8601String()
        .split('T')[0];

    final response = await _supabase
        .from('water_intake')
        .select('amount_fl_oz')
        .eq('user_id', userId)
        .eq('logged_date', dateString);

    if (response.isEmpty) return 0.0;

    double total = 0.0;
    for (final item in response) {
      total += (item['amount_fl_oz'] as num).toDouble();
    }

    return total;
  }

  /// Get water intake history
  Future<List<WaterIntakeEntity>> getWaterIntakeHistory({
    DateTime? startDate,
    DateTime? endDate,
    int? limit,
  }) async {
    final userId = _supabase.auth.currentUser?.id;
    if (userId == null) throw Exception('User not authenticated');

    var query = _supabase
        .from('water_intake')
        .select()
        .eq('user_id', userId)
        .order('logged_at', ascending: false);

    if (limit != null) {
      query = query.limit(limit);
    }

    final response = await query;

    var results = (response as List)
        .map((item) => WaterIntakeEntity.fromJson(item as Map<String, dynamic>))
        .toList();

    // Filter by date range if provided (in-memory filtering)
    if (startDate != null) {
      results = results
          .where((item) =>
              item.loggedDate.isAfter(startDate.subtract(Duration(days: 1))))
          .toList();
    }

    if (endDate != null) {
      results = results
          .where((item) =>
              item.loggedDate.isBefore(endDate.add(Duration(days: 1))))
          .toList();
    }

    return results;
  }

  /// Get water intake entries for a specific date
  Future<List<WaterIntakeEntity>> getWaterIntakeForDate(DateTime date) async {
    final userId = _supabase.auth.currentUser?.id;
    if (userId == null) throw Exception('User not authenticated');

    final dateString = DateTime(date.year, date.month, date.day)
        .toIso8601String()
        .split('T')[0];

    final response = await _supabase
        .from('water_intake')
        .select()
        .eq('user_id', userId)
        .eq('logged_date', dateString)
        .order('logged_at', ascending: false);

    return (response as List)
        .map((item) => WaterIntakeEntity.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  /// Update water intake entry
  Future<WaterIntakeEntity> updateWaterIntake(
      String id, double amountFlOz) async {
    final userId = _supabase.auth.currentUser?.id;
    if (userId == null) throw Exception('User not authenticated');

    final response = await _supabase
        .from('water_intake')
        .update({'amount_fl_oz': amountFlOz})
        .eq('id', id)
        .eq('user_id', userId)
        .select()
        .single();

    return WaterIntakeEntity.fromJson(response);
  }

  /// Delete water intake entry
  Future<void> deleteWaterIntake(String id) async {
    final userId = _supabase.auth.currentUser?.id;
    if (userId == null) throw Exception('User not authenticated');

    await _supabase
        .from('water_intake')
        .delete()
        .eq('id', id)
        .eq('user_id', userId);
  }

  /// Delete the most recent water intake entry (for undo functionality)
  Future<void> deleteLastWaterIntake() async {
    final userId = _supabase.auth.currentUser?.id;
    if (userId == null) throw Exception('User not authenticated');

    final now = DateTime.now();
    final dateString =
        DateTime(now.year, now.month, now.day).toIso8601String().split('T')[0];

    // Get the most recent entry for today
    final response = await _supabase
        .from('water_intake')
        .select()
        .eq('user_id', userId)
        .eq('logged_date', dateString)
        .order('logged_at', ascending: false)
        .limit(1);

    if (response.isNotEmpty) {
      final id = response[0]['id'] as String;
      await deleteWaterIntake(id);
    }
  }
}
