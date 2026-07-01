import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:opennutritracker/features/daily_tracking/domain/entity/user_daily_goals_entity.dart';
import 'package:opennutritracker/features/daily_tracking/domain/entity/logged_item_entity.dart';
import 'package:opennutritracker/core/services/home_refresh_service.dart';
import 'package:opennutritracker/core/utils/locator.dart';

class DailyTrackingDataSource {
  final SupabaseClient _supabase;

  DailyTrackingDataSource(this._supabase);

  // ========== USER DAILY GOALS ==========

  /// Get user's daily goals
  Future<UserDailyGoalsEntity?> getUserDailyGoals() async {
    final userId = _supabase.auth.currentUser?.id;
    if (userId == null) throw Exception('User not authenticated');

    final response = await _supabase
        .from('user_daily_goals')
        .select()
        .eq('user_id', userId)
        .maybeSingle();

    if (response == null) return null;
    return UserDailyGoalsEntity.fromJson(response);
  }

  /// Create or update user's daily goals
  Future<UserDailyGoalsEntity> upsertUserDailyGoals({
    required int dailyCalories,
    required int dailyProtein,
    required int dailyCarbs,
    required int dailyFats,
  }) async {
    final userId = _supabase.auth.currentUser?.id;
    if (userId == null) throw Exception('User not authenticated');

    final data = {
      'user_id': userId,
      'daily_calories': dailyCalories,
      'daily_protein': dailyProtein,
      'daily_carbs': dailyCarbs,
      'daily_fats': dailyFats,
    };

    final response =
        await _supabase.from('user_daily_goals').upsert(data).select().single();

    return UserDailyGoalsEntity.fromJson(response);
  }

  // ========== LOGGED ITEMS ==========

  /// Log a food item
  Future<LoggedItemEntity> logFood({
    required String itemName,
    required int calories,
    required int protein,
    required int carbs,
    required int fats,
  }) async {
    final userId = _supabase.auth.currentUser?.id;
    if (userId == null) throw Exception('User not authenticated');

    final now = DateTime.now();
    final data = {
      'user_id': userId,
      'item_type': 'food',
      'item_name': itemName,
      'calories': calories,
      'protein': protein,
      'carbs': carbs,
      'fats': fats,
      'logged_at': now.toIso8601String(),
      'logged_date': DateTime(now.year, now.month, now.day)
          .toIso8601String()
          .split('T')[0],
    };

    final response =
        await _supabase.from('logged_items').insert(data).select().single();

    _notifyHomeRefresh();
    return LoggedItemEntity.fromJson(response);
  }

  /// Log a workout
  Future<LoggedItemEntity> logWorkout({
    required String itemName,
    required int calories,
    required String intensity,
    required int durationMinutes,
  }) async {
    final userId = _supabase.auth.currentUser?.id;
    if (userId == null) throw Exception('User not authenticated');

    final now = DateTime.now();
    final data = {
      'user_id': userId,
      'item_type': 'workout',
      'item_name': itemName,
      'calories': calories,
      'intensity': intensity,
      'duration_minutes': durationMinutes,
      'logged_at': now.toIso8601String(),
      'logged_date': DateTime(now.year, now.month, now.day)
          .toIso8601String()
          .split('T')[0],
    };

    final response =
        await _supabase.from('logged_items').insert(data).select().single();

    _notifyHomeRefresh();
    return LoggedItemEntity.fromJson(response);
  }

  /// Get recently logged items (for "Recently uploaded" section)
  /// Only returns items from today
  Future<List<LoggedItemEntity>> getRecentlyLoggedItems(
      {int limit = 10}) async {
    final userId = _supabase.auth.currentUser?.id;
    if (userId == null) throw Exception('User not authenticated');

    // Get today's date string
    final now = DateTime.now();
    final todayString =
        DateTime(now.year, now.month, now.day).toIso8601String().split('T')[0];

    final response = await _supabase
        .from('logged_items')
        .select()
        .eq('user_id', userId)
        .eq('logged_date', todayString) // Only today's items
        .order('logged_at', ascending: false)
        .limit(limit);

    return (response as List)
        .map((item) => LoggedItemEntity.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  /// Get logged items for a specific date
  Future<List<LoggedItemEntity>> getLoggedItemsForDate(DateTime date) async {
    final userId = _supabase.auth.currentUser?.id;
    if (userId == null) throw Exception('User not authenticated');

    final dateString = DateTime(date.year, date.month, date.day)
        .toIso8601String()
        .split('T')[0];

    final response = await _supabase
        .from('logged_items')
        .select()
        .eq('user_id', userId)
        .eq('logged_date', dateString)
        .order('logged_at', ascending: false);

    return (response as List)
        .map((item) => LoggedItemEntity.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  /// Get daily totals for a specific date
  Future<Map<String, int>> getDailyTotals(DateTime date) async {
    final items = await getLoggedItemsForDate(date);

    int totalCalories = 0;
    int totalProtein = 0;
    int totalCarbs = 0;
    int totalFats = 0;
    int caloriesBurned = 0;

    for (final item in items) {
      if (item.isFood) {
        totalCalories += item.calories;
        totalProtein += item.protein ?? 0;
        totalCarbs += item.carbs ?? 0;
        totalFats += item.fats ?? 0;
      } else if (item.isWorkout) {
        caloriesBurned += item.calories;
      }
    }

    // Net calories = consumed - burned
    final netCalories = totalCalories - caloriesBurned;

    return {
      'calories': netCalories,
      'protein': totalProtein,
      'carbs': totalCarbs,
      'fats': totalFats,
      'caloriesBurned': caloriesBurned,
      'caloriesConsumed': totalCalories,
    };
  }

  /// Delete a logged item
  Future<void> deleteLoggedItem(String itemId) async {
    final userId = _supabase.auth.currentUser?.id;
    if (userId == null) throw Exception('User not authenticated');

    await _supabase
        .from('logged_items')
        .delete()
        .eq('id', itemId)
        .eq('user_id', userId);

    _notifyHomeRefresh();
  }

  void _notifyHomeRefresh() {
    try {
      locator<HomeRefreshService>().notify();
    } catch (_) {
      // Ignore if service is not available (e.g. during tests)
    }
  }
}
