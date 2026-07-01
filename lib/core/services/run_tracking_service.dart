import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart' as latlng;
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import 'package:opennutritracker/core/services/run_foreground_task_service.dart';
import 'package:opennutritracker/features/exercise/data/run_tracking_data_source.dart';

enum RunTrackingMode { run, walk }

class RunTrackingService extends ChangeNotifier {
  RunTrackingService(this._runTrackingDataSource);

  final RunTrackingDataSource _runTrackingDataSource;

  static const _prefsRunActive = 'run_tracking_active';
  static const _prefsRunPaused = 'run_tracking_paused';
  static const _prefsRunMode = 'run_tracking_mode';
  static const _prefsRunStart = 'run_tracking_start';
  static const _prefsRunElapsed = 'run_tracking_elapsed';
  static const _prefsRunDistance = 'run_tracking_distance';
  static const _prefsRunElevation = 'run_tracking_elevation';
  static const _prefsRunLastAlt = 'run_tracking_last_alt';
  static const _prefsRunRoute = 'run_tracking_route';
  static const _prefsRunId = 'run_tracking_id';

  RunTrackingMode _mode = RunTrackingMode.run;
  bool _isTracking = false;
  bool _isPaused = false;

  DateTime? _startTime;
  Duration _elapsed = Duration.zero;
  Timer? _timer;
  StreamSubscription<Position>? _positionSub;

  double _distanceMeters = 0.0;
  double _elevationGain = 0.0;
  double? _lastAltitude;
  final List<latlng.LatLng> _route = [];
  latlng.LatLng? _mapCenter;

  bool _locationReady = false;
  String? _locationError;

  String? _workoutId;

  bool _restoring = false;
  int _lastNotificationUpdate = 0;
  DateTime? _lastSessionSyncAt;
  DateTime? _lastPointSyncAt;
  double _lastPointSyncDistance = 0.0;

  bool get isTracking => _isTracking;
  bool get isPaused => _isPaused;
  RunTrackingMode get mode => _mode;
  DateTime? get startTime => _startTime;
  Duration get elapsed => _elapsed;
  double get distanceMeters => _distanceMeters;
  double get elevationGain => _elevationGain;
  latlng.LatLng? get mapCenter => _mapCenter;
  bool get locationReady => _locationReady;
  String? get locationError => _locationError;
  String? get workoutId => _workoutId;
  List<latlng.LatLng> get route => List.unmodifiable(_route);

  Future<void> initialize() async {
    if (kIsWeb) return;
    if (_restoring) return;
    await _restoreSession();
  }

  Future<void> setMode(RunTrackingMode mode) async {
    if (_isTracking) return;
    _mode = mode;
    notifyListeners();
  }

  Future<bool> startTracking({required RunTrackingMode mode}) async {
    if (_isTracking) return true;

    _mode = mode;
    _workoutId = const Uuid().v4();
    _resetSession();

    await _ensureNotificationPermission();
    final locationOk = await _ensureLocationReady();

    _isTracking = true;
    _isPaused = false;
    notifyListeners();

    if (locationOk) {
      _startLocationStream();
    }

    _startElapsedTimer();
    await _runTrackingDataSource.upsertRunSession(
      runId: _workoutId ?? 'unknown',
      mode: _mode.name,
      startTime: _startTime ?? DateTime.now(),
      isActive: true,
      elapsedSeconds: _elapsed.inSeconds,
      distanceMeters: _distanceMeters,
      elevationGain: _elevationGain,
    );
    final title = _mode == RunTrackingMode.run ? 'FuelFit Run' : 'FuelFit Walk';
    final text = _buildNotificationText();
    if (await RunForegroundTaskService.isRunning()) {
      await RunForegroundTaskService.update(title: title, text: text);
    } else {
      await RunForegroundTaskService.start(title: title, text: text);
    }
    await _updateRunNotification(force: true);
    await WakelockPlus.enable();
    return locationOk;
  }

  void togglePause() {
    if (!_isTracking) return;
    _isPaused = !_isPaused;
    notifyListeners();

    if (_isPaused) {
      _positionSub?.pause();
    } else {
      _positionSub?.resume();
    }

    _updateRunNotification(force: true);
    _persistRunState();
  }

  Future<void> stopTracking() async {
    if (!_isTracking) return;

    _timer?.cancel();
    _positionSub?.cancel();
    _timer = null;
    _positionSub = null;

    await RunForegroundTaskService.stop();
    await WakelockPlus.disable();

    _isTracking = false;
    _isPaused = false;
    notifyListeners();

    await _runTrackingDataSource.upsertRunSession(
      runId: _workoutId ?? 'unknown',
      mode: _mode.name,
      startTime: _startTime ?? DateTime.now(),
      endTime: DateTime.now(),
      isActive: false,
      elapsedSeconds: _elapsed.inSeconds,
      distanceMeters: _distanceMeters,
      elevationGain: _elevationGain,
    );

    await _clearRunState(activeOnly: true);
  }

  Future<void> discardSession() async {
    await RunForegroundTaskService.stop();
    await _clearRunState();
    _resetSession();
    _isTracking = false;
    _isPaused = false;
    notifyListeners();
  }

  Future<void> finalizeSession() async {
    await RunForegroundTaskService.stop();
    await _clearRunState();
    _resetSession();
    _isTracking = false;
    _isPaused = false;
    notifyListeners();
  }

  int estimateCalories() {
    final distanceKm = _distanceMeters / 1000.0;
    if (distanceKm > 0) {
      final perKm = _mode == RunTrackingMode.run ? 60 : 35;
      return (distanceKm * perKm).round();
    }
    if (_elapsed.inMinutes > 1) {
      final perMinute = _mode == RunTrackingMode.run ? 10 : 4;
      return _elapsed.inMinutes * perMinute;
    }
    return 0;
  }

  String formatDuration(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    final seconds = duration.inSeconds.remainder(60);
    if (hours > 0) {
      return '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
    }
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  String formatPace(Duration duration, double distanceKm) {
    if (distanceKm <= 0.01) return "--'--\"";
    final paceSeconds = duration.inSeconds / distanceKm;
    final minutes = paceSeconds ~/ 60;
    final seconds = (paceSeconds % 60).round();
    return "${minutes}'${seconds.toString().padLeft(2, '0')}\"";
  }

  void _startElapsedTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!_isTracking || _isPaused) return;
      _elapsed += const Duration(seconds: 1);
      notifyListeners();
      _updateRunNotification();
    });
  }

  Future<void> _ensureNotificationPermission() async {
    final status = await Permission.notification.status;
    if (status.isGranted) return;
    await Permission.notification.request();
  }

  Future<void> requestLocationPermission() async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled()
          .timeout(const Duration(seconds: 2));
      if (!serviceEnabled) {
        _locationError = 'Location services are disabled.';
        _locationReady = false;
        notifyListeners();
        return;
      }

      var permission = await Geolocator.checkPermission()
          .timeout(const Duration(seconds: 2));
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission()
            .timeout(const Duration(seconds: 2));
      }

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        _locationError = 'Location permission denied.';
        _locationReady = false;
        notifyListeners();
        return;
      }

      _locationError = null;
      _locationReady = true;
      notifyListeners();

      final backgroundStatus = await Permission.locationAlways.status;
      if (!backgroundStatus.isGranted) {
        await Permission.locationAlways.request();
      }

      try {
        final position = await Geolocator.getCurrentPosition()
            .timeout(const Duration(seconds: 5));
        _mapCenter = latlng.LatLng(position.latitude, position.longitude);
        notifyListeners();
      } catch (_) {}
    } catch (e) {
      _locationError = 'Location initialization failed: $e';
      _locationReady = false;
      notifyListeners();
    }
  }

  Future<bool> _ensureLocationReady() async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled()
          .timeout(const Duration(seconds: 2));
      if (!serviceEnabled) {
        _locationError = 'Location services are disabled.';
        _locationReady = false;
        notifyListeners();
        return false;
      }

      // Permission should already be requested in requestLocationPermission()
      var permission = await Geolocator.checkPermission()
          .timeout(const Duration(seconds: 2));

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        _locationError = 'Location permission denied.';
        _locationReady = false;
        notifyListeners();
        return false;
      }

      _locationError = null;
      _locationReady = true;
      notifyListeners();

      try {
        final position = await Geolocator.getCurrentPosition()
            .timeout(const Duration(seconds: 5));
        _mapCenter = latlng.LatLng(position.latitude, position.longitude);
        notifyListeners();
      } catch (_) {}

      return true;
    } catch (e) {
      _locationError = 'Location initialization failed: $e';
      _locationReady = false;
      notifyListeners();
      return false;
    }
  }

  void _startLocationStream() {
    _positionSub?.cancel();
    _positionSub = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.best,
        distanceFilter: 5,
      ),
    ).listen((position) {
      if (!_isTracking || _isPaused) return;

      final point = latlng.LatLng(position.latitude, position.longitude);
      if (_route.isNotEmpty) {
        final last = _route.last;
        final segment = Geolocator.distanceBetween(
          last.latitude,
          last.longitude,
          point.latitude,
          point.longitude,
        );
        if (segment.isFinite && segment < 1000) {
          _distanceMeters += segment;
        }
      }

      if (position.altitude.isFinite) {
        if (_lastAltitude != null) {
          final diff = position.altitude - _lastAltitude!;
          if (diff > 0) {
            _elevationGain += diff;
          }
        }
        _lastAltitude = position.altitude;
      }

      _route.add(point);
      _mapCenter = point;
      notifyListeners();

      _persistRunState();
      _maybeSyncPoint(position);
    });
  }

  Future<void> _updateRunNotification({bool force = false}) async {
    if (!_isTracking) return;
    await _ensureNotificationPermission();
    final nowSec = _elapsed.inSeconds;
    if (!force && nowSec - _lastNotificationUpdate < 5) return;
    _lastNotificationUpdate = nowSec;
    await RunForegroundTaskService.update(
      title: _mode == RunTrackingMode.run ? 'FuelFit Run' : 'FuelFit Walk',
      text: _buildNotificationText(),
    );
    await _persistRunState();
    await _maybeSyncSession();
  }

  String _buildNotificationText() {
    final distanceKm = _distanceMeters / 1000.0;
    final pace = formatPace(_elapsed, distanceKm);
    final timeFormatted = formatDuration(_elapsed);

    // Build a Nike-style notification format
    final line1 =
        '${distanceKm.toStringAsFixed(2)} km   $timeFormatted   $pace';
    final calories = estimateCalories();
    final line2 =
        '${_mode == RunTrackingMode.run ? 'Run' : 'Walk'} · $calories kcal';
    final base = '$line1\n$line2';
    return _isPaused ? '$base (Paused)' : base;
  }

  String getNotificationDistance() {
    final distanceKm = _distanceMeters / 1000.0;
    return distanceKm.toStringAsFixed(2);
  }

  String getNotificationTime() {
    return formatDuration(_elapsed);
  }

  String getNotificationPace() {
    final distanceKm = _distanceMeters / 1000.0;
    return formatPace(_elapsed, distanceKm);
  }

  String getNotificationStatus() {
    final calories = estimateCalories();
    final modeText = _mode == RunTrackingMode.run ? 'Run' : 'Walk';
    return '$modeText · $calories kcal';
  }

  Future<void> _persistRunState() async {
    if (!_isTracking) return;
    final prefs = await SharedPreferences.getInstance();
    final routeJson = jsonEncode(
      _route.map((p) => {'lat': p.latitude, 'lng': p.longitude}).toList(),
    );
    await prefs.setBool(_prefsRunActive, true);
    await prefs.setBool(_prefsRunPaused, _isPaused);
    await prefs.setString(
        _prefsRunMode, _mode == RunTrackingMode.run ? 'run' : 'walk');
    await prefs.setInt(_prefsRunStart, _startTime?.millisecondsSinceEpoch ?? 0);
    await prefs.setInt(_prefsRunElapsed, _elapsed.inSeconds);
    await prefs.setDouble(_prefsRunDistance, _distanceMeters);
    await prefs.setDouble(_prefsRunElevation, _elevationGain);
    if (_lastAltitude != null) {
      await prefs.setDouble(_prefsRunLastAlt, _lastAltitude!);
    }
    await prefs.setString(_prefsRunRoute, routeJson);
    if (_workoutId != null) {
      await prefs.setString(_prefsRunId, _workoutId!);
    }
  }

  Future<void> _restoreSession() async {
    if (_restoring) return;
    _restoring = true;
    final prefs = await SharedPreferences.getInstance();
    final active = prefs.getBool(_prefsRunActive) ?? false;
    if (!active) {
      _restoring = false;
      return;
    }

    final savedMode = prefs.getString(_prefsRunMode) ?? 'run';
    final startMs = prefs.getInt(_prefsRunStart);
    final elapsedSec = prefs.getInt(_prefsRunElapsed) ?? 0;
    final distance = prefs.getDouble(_prefsRunDistance) ?? 0.0;
    final elevation = prefs.getDouble(_prefsRunElevation) ?? 0.0;
    final lastAlt = prefs.getDouble(_prefsRunLastAlt);
    final paused = prefs.getBool(_prefsRunPaused) ?? false;
    final routeJson = prefs.getString(_prefsRunRoute);
    final savedId = prefs.getString(_prefsRunId);

    final restoredRoute = <latlng.LatLng>[];
    if (routeJson != null && routeJson.isNotEmpty) {
      try {
        final decoded = jsonDecode(routeJson) as List<dynamic>;
        for (final item in decoded) {
          if (item is Map<String, dynamic>) {
            final lat = item['lat'];
            final lng = item['lng'];
            if (lat is num && lng is num) {
              restoredRoute.add(latlng.LatLng(lat.toDouble(), lng.toDouble()));
            }
          }
        }
      } catch (_) {}
    }

    _mode = savedMode == 'walk' ? RunTrackingMode.walk : RunTrackingMode.run;
    _isTracking = true;
    _isPaused = paused;
    _startTime = startMs != null
        ? DateTime.fromMillisecondsSinceEpoch(startMs)
        : DateTime.now();
    _elapsed = Duration(seconds: elapsedSec);
    _distanceMeters = distance;
    _elevationGain = elevation;
    _lastAltitude = lastAlt;
    _route
      ..clear()
      ..addAll(restoredRoute);
    if (_route.isNotEmpty) {
      _mapCenter = _route.last;
    }
    _workoutId = savedId ?? const Uuid().v4();
    notifyListeners();

    if (!_isPaused && !kIsWeb) {
      final locationOk = await _ensureLocationReady()
          .timeout(const Duration(seconds: 10), onTimeout: () {
        _locationError = 'Location initialization timed out.';
        _locationReady = false;
        notifyListeners();
        return false;
      });
      if (locationOk) {
        _startLocationStream();
      }
      _startElapsedTimer();
    }

    final title = _mode == RunTrackingMode.run ? 'FuelFit Run' : 'FuelFit Walk';
    final text = _buildNotificationText();
    if (await RunForegroundTaskService.isRunning()) {
      await RunForegroundTaskService.update(title: title, text: text);
    } else {
      await RunForegroundTaskService.start(title: title, text: text);
    }
    await _updateRunNotification(force: true);
    _restoring = false;
  }

  Future<void> _clearRunState({bool activeOnly = false}) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_prefsRunActive);
    await prefs.remove(_prefsRunPaused);
    if (!activeOnly) {
      await prefs.remove(_prefsRunMode);
      await prefs.remove(_prefsRunStart);
      await prefs.remove(_prefsRunElapsed);
      await prefs.remove(_prefsRunDistance);
      await prefs.remove(_prefsRunElevation);
      await prefs.remove(_prefsRunLastAlt);
      await prefs.remove(_prefsRunRoute);
      await prefs.remove(_prefsRunId);
    }
  }

  void _resetSession() {
    _startTime = DateTime.now();
    _elapsed = Duration.zero;
    _distanceMeters = 0.0;
    _elevationGain = 0.0;
    _lastAltitude = null;
    _route.clear();
    _mapCenter = null;
  }

  Future<void> _maybeSyncSession() async {
    if (_workoutId == null) return;
    final now = DateTime.now();
    if (_lastSessionSyncAt != null &&
        now.difference(_lastSessionSyncAt!).inSeconds < 15) {
      return;
    }
    _lastSessionSyncAt = now;
    await _runTrackingDataSource.upsertRunSession(
      runId: _workoutId!,
      mode: _mode.name,
      startTime: _startTime ?? now,
      isActive: _isTracking,
      elapsedSeconds: _elapsed.inSeconds,
      distanceMeters: _distanceMeters,
      elevationGain: _elevationGain,
    );
  }

  Future<void> _maybeSyncPoint(Position position) async {
    if (_workoutId == null) return;
    final now = DateTime.now();
    if (_lastPointSyncAt != null &&
        now.difference(_lastPointSyncAt!).inSeconds < 5 &&
        (_distanceMeters - _lastPointSyncDistance) < 10) {
      return;
    }
    _lastPointSyncAt = now;
    _lastPointSyncDistance = _distanceMeters;
    await _runTrackingDataSource.insertRunPoint(
      runId: _workoutId!,
      latitude: position.latitude,
      longitude: position.longitude,
      altitude: position.altitude,
      recordedAt: now,
      distanceMeters: _distanceMeters,
    );
  }
}
