import 'package:supabase_flutter/supabase_flutter.dart';

class RunTrackingDataSource {
  final SupabaseClient _supabase;

  RunTrackingDataSource(this._supabase);

  Future<void> upsertRunSession({
    required String runId,
    required String mode,
    required DateTime startTime,
    DateTime? endTime,
    required bool isActive,
    required int elapsedSeconds,
    required double distanceMeters,
    required double elevationGain,
  }) async {
    final userId = _supabase.auth.currentUser?.id;
    if (userId == null) return;

    final data = {
      'run_id': runId,
      'user_id': userId,
      'mode': mode,
      'started_at': startTime.toIso8601String(),
      'ended_at': endTime?.toIso8601String(),
      'is_active': isActive,
      'elapsed_seconds': elapsedSeconds,
      'distance_meters': distanceMeters,
      'elevation_gain': elevationGain,
      'updated_at': DateTime.now().toIso8601String(),
    };

    try {
      await _supabase.from('run_sessions').upsert(data);
    } catch (_) {
      // Ignore if table not configured.
    }
  }

  Future<void> insertRunPoint({
    required String runId,
    required double latitude,
    required double longitude,
    double? altitude,
    required DateTime recordedAt,
    required double distanceMeters,
  }) async {
    final userId = _supabase.auth.currentUser?.id;
    if (userId == null) return;

    final data = {
      'run_id': runId,
      'user_id': userId,
      'recorded_at': recordedAt.toIso8601String(),
      'lat': latitude,
      'lng': longitude,
      'altitude': altitude,
      'distance_meters': distanceMeters,
    };

    try {
      await _supabase.from('run_points').insert(data);
    } catch (_) {
      // Ignore if table not configured.
    }
  }
}
