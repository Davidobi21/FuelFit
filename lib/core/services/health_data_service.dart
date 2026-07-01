import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:health/health.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:pedometer/pedometer.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum HealthDataSource {
  appleHealth,
  healthConnect,
  sensors,
  none,
}

class HealthConnectionState {
  final bool healthConnectAvailable;
  final bool healthConnectConnected;
  final bool appleHealthConnected;
  final bool hasStepsPermission;
  final bool hasWorkoutsPermission;
  final bool hasHeartRatePermission;
  final bool hasCaloriesPermission;
  final HealthDataSource source;

  const HealthConnectionState({
    required this.healthConnectAvailable,
    required this.healthConnectConnected,
    required this.appleHealthConnected,
    required this.hasStepsPermission,
    required this.hasWorkoutsPermission,
    required this.hasHeartRatePermission,
    required this.hasCaloriesPermission,
    required this.source,
  });

  bool get isConnected => healthConnectConnected || appleHealthConnected;
}

class HealthDataService {
  HealthDataService({Health? healthFactory})
      : _health = healthFactory ?? Health();

  final Health _health;
  bool _configured = false;

  bool get isAndroid => !kIsWeb && Platform.isAndroid;
  bool get isIOS => !kIsWeb && Platform.isIOS;

  Future<bool> isHealthConnectAvailable() async {
    if (!isAndroid) return false;
    try {
      await _ensureConfigured();
      return await _health.isHealthConnectAvailable();
    } catch (_) {
      return false;
    }
  }

  Future<bool> _hasPermissions(List<HealthDataType> types) async {
    await _ensureConfigured();
    final permissions =
        types.map((_) => HealthDataAccess.READ).toList(growable: false);
    final hasPerms =
        await _health.hasPermissions(types, permissions: permissions);
    return hasPerms ?? false;
  }

  Future<bool> requestHealthPermissions(List<HealthDataType> types) async {
    await _ensureConfigured();
    final permissions =
        types.map((_) => HealthDataAccess.READ).toList(growable: false);
    return _health.requestAuthorization(types, permissions: permissions);
  }

  Future<bool> requestHealthReadWritePermissions(
      List<HealthDataType> types) async {
    await _ensureConfigured();
    final permissions =
        types.map((_) => HealthDataAccess.READ_WRITE).toList(growable: false);
    return _health.requestAuthorization(types, permissions: permissions);
  }

  Future<HealthConnectionState> getConnectionState() async {
    if (isIOS) {
      final hasSteps = await _hasPermissions([HealthDataType.STEPS]);
      final hasWorkouts = await _hasPermissions([HealthDataType.WORKOUT]);
      final hasHeartRate = await _hasPermissions([HealthDataType.HEART_RATE]);
      final hasCalories =
          await _hasPermissions([HealthDataType.ACTIVE_ENERGY_BURNED]);
      final connected = hasSteps && hasWorkouts;
      return HealthConnectionState(
        healthConnectAvailable: false,
        healthConnectConnected: false,
        appleHealthConnected: connected,
        hasStepsPermission: hasSteps,
        hasWorkoutsPermission: hasWorkouts,
        hasHeartRatePermission: hasHeartRate,
        hasCaloriesPermission: hasCalories,
        source: HealthDataSource.appleHealth,
      );
    }

    if (isAndroid) {
      final available = await isHealthConnectAvailable();
      if (!available) {
        return const HealthConnectionState(
          healthConnectAvailable: false,
          healthConnectConnected: false,
          appleHealthConnected: false,
          hasStepsPermission: false,
          hasWorkoutsPermission: false,
          hasHeartRatePermission: false,
          hasCaloriesPermission: false,
          source: HealthDataSource.sensors,
        );
      }

      final hasSteps = await _hasPermissions([HealthDataType.STEPS]);
      final hasWorkouts = await _hasPermissions([HealthDataType.WORKOUT]);
      final hasHeartRate = await _hasPermissions([HealthDataType.HEART_RATE]);
      final hasCalories =
          await _hasPermissions([HealthDataType.ACTIVE_ENERGY_BURNED]);
      final connected = hasSteps && hasWorkouts;
      final source =
          hasSteps ? HealthDataSource.healthConnect : HealthDataSource.sensors;

      return HealthConnectionState(
        healthConnectAvailable: true,
        healthConnectConnected: connected,
        appleHealthConnected: false,
        hasStepsPermission: hasSteps,
        hasWorkoutsPermission: hasWorkouts,
        hasHeartRatePermission: hasHeartRate,
        hasCaloriesPermission: hasCalories,
        source: source,
      );
    }

    return const HealthConnectionState(
      healthConnectAvailable: false,
      healthConnectConnected: false,
      appleHealthConnected: false,
      hasStepsPermission: false,
      hasWorkoutsPermission: false,
      hasHeartRatePermission: false,
      hasCaloriesPermission: false,
      source: HealthDataSource.none,
    );
  }

  Future<int> getStepsFromHealth(DateTime start, DateTime end) async {
    try {
      await _ensureConfigured();
      // Some providers return aggregated totals while others return step
      // datapoints. Reading the raw datapoints and summing is more
      // reliable across Health Connect / Google Fit / Samsung Health.
      final data = await _health.getHealthDataFromTypes(
        types: [HealthDataType.STEPS],
        startTime: start,
        endTime: end,
      );
      int total = 0;
      for (var point in data) {
        final v = point.value;
        if (v is NumericHealthValue) {
          total += v.numericValue.toInt();
        } else if (v is int) {
          total += v;
        } else if (v is double) {
          total += v.toInt();
        }
      }
      return total;
    } catch (_) {
      return 0;
    }
  }

  Future<double> getCaloriesBurnedFromHealth(
      DateTime start, DateTime end) async {
    try {
      await _ensureConfigured();
      final data = await _health.getHealthDataFromTypes(
        types: [HealthDataType.ACTIVE_ENERGY_BURNED],
        startTime: start,
        endTime: end,
      );
      double total = 0;
      for (var point in data) {
        if (point.value is NumericHealthValue) {
          total += (point.value as NumericHealthValue).numericValue;
        }
      }
      return total;
    } catch (_) {
      return 0;
    }
  }

  Future<List<HealthDataPoint>> getHeartRateData(
      DateTime start, DateTime end) async {
    try {
      await _ensureConfigured();
      return await _health.getHealthDataFromTypes(
        types: [HealthDataType.HEART_RATE],
        startTime: start,
        endTime: end,
      );
    } catch (_) {
      return [];
    }
  }

  Future<List<HealthDataPoint>> getWorkouts(
      DateTime start, DateTime end) async {
    await _ensureConfigured();
    final data = await _health.getHealthDataFromTypes(
      types: [HealthDataType.WORKOUT],
      startTime: start,
      endTime: end,
    );
    return data;
  }

  Future<bool> writeWorkout({
    required HealthWorkoutActivityType activityType,
    required DateTime start,
    required DateTime end,
    double? distanceMeters,
    int? calories,
  }) async {
    await _ensureConfigured();

    final hasPerms = await requestHealthReadWritePermissions([
      HealthDataType.WORKOUT,
    ]);
    if (!hasPerms) return false;

    return _health.writeWorkoutData(
      activityType: activityType,
      start: start,
      end: end,
      totalDistance: distanceMeters?.round(),
      totalDistanceUnit: HealthDataUnit.METER,
      totalEnergyBurned: calories,
      totalEnergyBurnedUnit: HealthDataUnit.KILOCALORIE,
    );
  }

  Future<bool> ensureActivityRecognitionPermission() async {
    if (!isAndroid) return true;
    final status = await Permission.activityRecognition.request();
    return status.isGranted;
  }

  Stream<int> sensorStepsTodayStream() {
    return Pedometer.stepCountStream.asyncMap((event) async {
      return _normalizeStepsToToday(event.steps);
    }).handleError((error) {
      // If step sensor is not available, return 0
      return 0;
    });
  }

  Future<int> _normalizeStepsToToday(int rawSteps) async {
    final prefs = await SharedPreferences.getInstance();
    final now = DateTime.now();
    final dateKey = '${now.year}-${now.month}-${now.day}';
    final baselineKey = 'sensor_steps_baseline_$dateKey';
    final baseline = prefs.getInt(baselineKey);

    if (baseline == null) {
      await prefs.setInt(baselineKey, rawSteps);
      return 0;
    }

    final normalized = rawSteps - baseline;
    return normalized < 0 ? 0 : normalized;
  }

  Future<void> _ensureConfigured() async {
    if (_configured) return;
    await _health.configure();
    _configured = true;
  }
}
