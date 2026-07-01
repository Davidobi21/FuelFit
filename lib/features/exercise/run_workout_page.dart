import 'dart:math';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:health/health.dart';
import 'package:latlong2/latlong.dart' as latlng;
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:opennutritracker/core/services/health_data_service.dart';
import 'package:opennutritracker/core/services/run_tracking_service.dart';
import 'package:opennutritracker/core/utils/haptics.dart';
import 'package:opennutritracker/core/utils/locator.dart';
import 'package:opennutritracker/core/utils/responsive_utils.dart';
import 'package:opennutritracker/features/daily_tracking/data/daily_tracking_data_source.dart';

class RunWorkoutPage extends StatefulWidget {
  const RunWorkoutPage({super.key});

  @override
  State<RunWorkoutPage> createState() => _RunWorkoutPageState();
}

class _RunWorkoutPageState extends State<RunWorkoutPage> {
  final _healthService = locator<HealthDataService>();
  final _dailyTrackingDataSource = locator<DailyTrackingDataSource>();
  final _runService = locator<RunTrackingService>();

  bool _isSaving = false;

  List<HealthDataPoint> _recentWorkouts = [];
  bool _loadingWorkouts = false;
  bool _healthReadReady = false;

  GoogleMapController? _googleMapController;
  latlng.LatLng? _lastCameraTarget;

  bool get _isTracking => _runService.isTracking;
  bool get _isPaused => _runService.isPaused;
  RunTrackingMode get _mode => _runService.mode;
  Duration get _elapsed => _runService.elapsed;
  DateTime? get _startTime => _runService.startTime;
  String? get _workoutId => _runService.workoutId;
  double get _distanceMeters => _runService.distanceMeters;
  double get _elevationGain => _runService.elevationGain;
  List<latlng.LatLng> get _route => _runService.route;
  latlng.LatLng? get _mapCenter => _runService.mapCenter;
  bool get _locationReady => _runService.locationReady;
  String? get _locationError => _runService.locationError;

  @override
  void initState() {
    super.initState();
    _initHealthRead();
    _runService.initialize();
    _runService.requestLocationPermission();
  }

  @override
  void dispose() {
    _googleMapController?.dispose();
    super.dispose();
  }

  Future<void> _initHealthRead() async {
    final state = await _healthService.getConnectionState();
    if (!mounted) return;
    if (state.hasWorkoutsPermission) {
      setState(() {
        _healthReadReady = true;
      });
      await _loadRecentWorkouts();
    }
  }

  Future<void> _loadRecentWorkouts() async {
    if (_loadingWorkouts) return;
    setState(() {
      _loadingWorkouts = true;
    });

    try {
      final end = DateTime.now();
      final start = end.subtract(const Duration(days: 7));
      final workouts = await _healthService.getWorkouts(start, end);
      workouts.sort((a, b) => b.dateTo.compareTo(a.dateTo));
      if (!mounted) return;
      setState(() {
        _recentWorkouts = workouts.take(6).toList();
      });
    } catch (_) {
      // Ignore read errors; user can retry.
    } finally {
      if (mounted) {
        setState(() {
          _loadingWorkouts = false;
        });
      }
    }
  }

  Future<void> _requestHealthRead() async {
    final granted = await _healthService
        .requestHealthPermissions(const [HealthDataType.WORKOUT]);
    if (!mounted) return;
    if (granted) {
      setState(() {
        _healthReadReady = true;
      });
      await _loadRecentWorkouts();
    }
  }

  Future<void> _startTracking() async {
    if (_isTracking) return;
    Haptics.heavy();
    await _runService.startTracking(mode: _mode);
  }

  void _togglePause() {
    if (!_isTracking) return;
    Haptics.selection();
    _runService.togglePause();
  }

  Future<void> _stopTracking() async {
    if (!_isTracking) return;
    Haptics.heavy();
    await _runService.stopTracking();
    if (!mounted) return;
    await _showSummarySheet();
  }

  Future<void> _showSummarySheet() async {
    final distanceKm = _distanceMeters / 1000.0;
    final calories = _estimateCalories(distanceKm, _elapsed);
    final pace = _formatPace(_elapsed, distanceKm);

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        final r = context.responsive;
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
            left: 16,
            right: 16,
          ),
          child: Container(
            padding: r.paddingAll(20, min: 16, max: 24),
            decoration: BoxDecoration(
              color: Theme.of(context).brightness == Brightness.dark
                  ? const Color(0xFF1C1C1C)
                  : Colors.white,
              borderRadius:
                  BorderRadius.circular(r.radius(20, min: 18, max: 22)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.12),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                r.heightBox(12, min: 10, max: 14),
                Text(
                  _mode == RunTrackingMode.run ? 'Run Summary' : 'Walk Summary',
                  style: TextStyle(
                    fontSize: r.fontSize(18, min: 16, max: 20),
                    fontWeight: FontWeight.w700,
                  ),
                ),
                r.heightBox(16, min: 12, max: 18),
                _buildSummaryRow(
                    'Distance', '${distanceKm.toStringAsFixed(2)} km'),
                _buildSummaryRow('Time', _formatDuration(_elapsed)),
                _buildSummaryRow('Avg Pace', pace),
                _buildSummaryRow('Calories', '$calories kcal'),
                _buildSummaryRow(
                    'Elevation', '${_elevationGain.toStringAsFixed(0)} m'),
                r.heightBox(16, min: 12, max: 18),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _isSaving
                        ? null
                        : () async {
                            await _saveWorkout(
                              distanceKm: distanceKm,
                              calories: calories,
                            );
                          },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _accentColor(),
                      disabledBackgroundColor: Colors.grey,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(
                            r.radius(16, min: 14, max: 18)),
                      ),
                      padding: r.paddingSymmetric(
                        horizontal: 24,
                        vertical: 14,
                        minH: 16,
                        maxH: 20,
                        minV: 10,
                        maxV: 14,
                      ),
                    ),
                    child: _isSaving
                        ? const SizedBox(
                            height: 18,
                            width: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor:
                                  AlwaysStoppedAnimation<Color>(Colors.white),
                            ),
                          )
                        : const Text(
                            'Save Workout',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                  ),
                ),
                r.heightBox(10, min: 8, max: 12),
                TextButton(
                  onPressed: _isSaving
                      ? null
                      : () {
                          _runService.discardSession();
                          Navigator.pop(context);
                        },
                  child: Text(
                    'Discard',
                    style: TextStyle(
                      color: Theme.of(context)
                          .textTheme
                          .bodyMedium
                          ?.color
                          ?.withOpacity(0.6),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _saveWorkout({
    required double distanceKm,
    required int calories,
  }) async {
    if (_isSaving) return;

    setState(() {
      _isSaving = true;
    });

    final syncId = _workoutId ??
        '${_startTime?.millisecondsSinceEpoch ?? DateTime.now().millisecondsSinceEpoch}';
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool('workout_synced_$syncId') == true) {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
        await _runService.finalizeSession();
      }
      return;
    }

    try {
      await _dailyTrackingDataSource.logWorkout(
        itemName: _mode == RunTrackingMode.run ? 'Run' : 'Walk',
        calories: calories,
        intensity: _mode == RunTrackingMode.run ? 'Medium' : 'Low',
        durationMinutes: max(1, _elapsed.inMinutes),
      );

      final activityType = _mode == RunTrackingMode.run
          ? HealthWorkoutActivityType.RUNNING
          : HealthWorkoutActivityType.WALKING;

      await _healthService.writeWorkout(
        activityType: activityType,
        start: _startTime ?? DateTime.now().subtract(_elapsed),
        end: DateTime.now(),
        distanceMeters: distanceKm * 1000.0,
        calories: calories,
      );

      await prefs.setBool('workout_synced_$syncId', true);

      if (mounted) {
        Haptics.medium();
        await _runService.finalizeSession();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
                '${_mode == RunTrackingMode.run ? 'Run' : 'Walk'} saved successfully.'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context); // close sheet
        Navigator.of(context).pop(); // back to log list
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error saving workout: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  String _formatDuration(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    final seconds = duration.inSeconds.remainder(60);
    if (hours > 0) {
      return '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
    }
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  String _formatPace(Duration duration, double distanceKm) {
    if (distanceKm <= 0.01) return "--'--\"";
    final paceSeconds = duration.inSeconds / distanceKm;
    final minutes = paceSeconds ~/ 60;
    final seconds = (paceSeconds % 60).round();
    return "${minutes}'${seconds.toString().padLeft(2, '0')}\"";
  }

  int _estimateCalories(double distanceKm, Duration duration) {
    if (distanceKm > 0) {
      final perKm = _mode == RunTrackingMode.run ? 60 : 35;
      return (distanceKm * perKm).round();
    }
    // Only estimate calories based on time if duration is more than 1 minute
    // and distance is still 0 (user might be moving very slowly)
    if (duration.inMinutes > 1) {
      final perMinute = _mode == RunTrackingMode.run ? 10 : 4;
      return duration.inMinutes * perMinute;
    }
    // Return 0 calories if just started and no distance covered
    return 0;
  }

  Color _accentColor() {
    return _mode == RunTrackingMode.run
        ? const Color(0xFFFF9F43)
        : const Color(0xFF34C759);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _runService,
      builder: (context, _) {
        final r = context.responsive;
        final isDark = Theme.of(context).brightness == Brightness.dark;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _maybeAnimateCamera();
        });

        return Scaffold(
          backgroundColor:
              isDark ? const Color(0xFF101010) : const Color(0xFFFFF9F0),
          appBar: AppBar(
            backgroundColor:
                isDark ? const Color(0xFF101010) : const Color(0xFFFFF9F0),
            elevation: 0,
            leading: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Container(
                decoration: BoxDecoration(
                  color: isDark
                      ? const Color(0xFF2A2D2A)
                      : const Color(0xFFF0F0F0),
                  shape: BoxShape.circle,
                ),
                child: IconButton(
                  icon: Icon(
                    Icons.arrow_back,
                    color: Theme.of(context).textTheme.bodyLarge?.color,
                  ),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
            ),
            title: Text(
              _mode == RunTrackingMode.run ? 'Run' : 'Walk',
              style: TextStyle(
                fontSize: r.fontSize(20, min: 16, max: 22),
                fontWeight: FontWeight.w800,
                color: Theme.of(context).textTheme.bodyLarge?.color,
              ),
            ),
            centerTitle: true,
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: r.paddingAll(20, min: 16, max: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildModeToggle(r, isDark),
                  r.heightBox(16, min: 12, max: 18),
                  _buildMapCard(r, isDark),
                  r.heightBox(20, min: 16, max: 24),
                  _buildPrimaryStats(r, isDark),
                  r.heightBox(12, min: 10, max: 14),
                  _buildSecondaryStats(r, isDark),
                  r.heightBox(20, min: 16, max: 24),
                  _buildControls(r, isDark),
                  r.heightBox(24, min: 20, max: 28),
                  _buildHealthImportSection(r, isDark),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _maybeAnimateCamera() {
    final center = _mapCenter;
    final controller = _googleMapController;
    if (center == null || controller == null) return;
    final last = _lastCameraTarget;
    if (last != null) {
      final latDiff = (center.latitude - last.latitude).abs();
      final lngDiff = (center.longitude - last.longitude).abs();
      if (latDiff < 0.00002 && lngDiff < 0.00002) return;
    }
    _lastCameraTarget = center;
    controller.animateCamera(
      CameraUpdate.newLatLng(LatLng(center.latitude, center.longitude)),
    );
  }

  Widget _buildModeToggle(ResponsiveUtils r, bool isDark) {
    final runSelected = _mode == RunTrackingMode.run;
    return Container(
      padding: r.paddingAll(6, min: 6, max: 8),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1F1F1F) : Colors.white,
        borderRadius: BorderRadius.circular(r.radius(18, min: 16, max: 20)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.2 : 0.06),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: _buildModeChip(
              r,
              label: 'Run',
              selected: runSelected,
              onTap: _isTracking
                  ? null
                  : () {
                      _runService.setMode(RunTrackingMode.run);
                    },
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _buildModeChip(
              r,
              label: 'Walk',
              selected: !runSelected,
              onTap: _isTracking
                  ? null
                  : () {
                      _runService.setMode(RunTrackingMode.walk);
                    },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildModeChip(
    ResponsiveUtils r, {
    required String label,
    required bool selected,
    required VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: r.paddingSymmetric(
          horizontal: 12,
          vertical: 10,
          minH: 10,
          maxH: 12,
          minV: 8,
          maxV: 10,
        ),
        decoration: BoxDecoration(
          color: selected ? _accentColor() : Colors.transparent,
          borderRadius: BorderRadius.circular(r.radius(14, min: 12, max: 16)),
          border: Border.all(
            color: selected ? _accentColor() : Colors.grey.withOpacity(0.3),
            width: 1,
          ),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              fontSize: r.fontSize(14, min: 12, max: 16),
              fontWeight: FontWeight.w700,
              color: selected ? Colors.white : Colors.grey[600],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMapCard(ResponsiveUtils r, bool isDark) {
    final useLiteMode = !kIsWeb && Platform.isAndroid && !_isTracking;
    final height = r.spacing(220, min: 180, max: 260);
    final showMap = _isTracking || _route.isNotEmpty || _locationReady;
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1C1C1C) : Colors.white,
        borderRadius: BorderRadius.circular(r.radius(22, min: 20, max: 24)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.25 : 0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(r.radius(22, min: 20, max: 24)),
        child: (!showMap || _locationError != null)
            ? _buildMapDisabled(r)
            : GoogleMap(
                initialCameraPosition: CameraPosition(
                  target: _mapCenter != null
                      ? LatLng(_mapCenter!.latitude, _mapCenter!.longitude)
                      : const LatLng(0, 0),
                  zoom: 15,
                ),
                liteModeEnabled: useLiteMode,
                polylines: {
                  if (_route.isNotEmpty)
                    Polyline(
                      polylineId: PolylineId('route'),
                      color: _accentColor(),
                      width: 4,
                      points: _route
                          .map((p) => LatLng(p.latitude, p.longitude))
                          .toList(),
                    ),
                },
                markers: {
                  if (_mapCenter != null)
                    Marker(
                      markerId: MarkerId('center'),
                      position:
                          LatLng(_mapCenter!.latitude, _mapCenter!.longitude),
                      icon: BitmapDescriptor.defaultMarkerWithHue(
                          BitmapDescriptor.hueAzure),
                    ),
                },
                onMapCreated: (controller) {
                  _googleMapController = controller;
                },
                myLocationEnabled:
                    _isTracking && _locationReady && !useLiteMode,
                myLocationButtonEnabled: false,
                compassEnabled: false,
                rotateGesturesEnabled: false,
                tiltGesturesEnabled: false,
                mapToolbarEnabled: false,
                zoomControlsEnabled: false,
              ),
      ),
    );
  }

  Widget _buildMapDisabled(ResponsiveUtils r) {
    return Container(
      color: Colors.grey[200],
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Map Disabled',
              style: TextStyle(
                fontSize: r.fontSize(16, min: 14, max: 18),
                fontWeight: FontWeight.w700,
              ),
            ),
            r.heightBox(6, min: 4, max: 8),
            Text(
              _locationError ?? 'Enable Location Services to track your route.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: r.fontSize(12, min: 10, max: 14),
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPrimaryStats(ResponsiveUtils r, bool isDark) {
    final distanceKm = _distanceMeters / 1000.0;
    return Container(
      width: double.infinity,
      padding: r.paddingAll(20, min: 16, max: 24),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1C1C1C) : Colors.white,
        borderRadius: BorderRadius.circular(r.radius(22, min: 20, max: 24)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.2 : 0.06),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            distanceKm.toStringAsFixed(2),
            style: TextStyle(
              fontSize: r.fontSize(52, min: 44, max: 60),
              fontWeight: FontWeight.w900,
              color: Theme.of(context).textTheme.bodyLarge?.color,
              height: 1.0,
            ),
          ),
          Text(
            'kilometers',
            style: TextStyle(
              fontSize: r.fontSize(14, min: 12, max: 16),
              color: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.color
                  ?.withOpacity(0.6),
            ),
          ),
          r.heightBox(16, min: 12, max: 18),
          Divider(height: 1, color: Colors.grey.withOpacity(0.2)),
          r.heightBox(12, min: 10, max: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildMetric(r, label: 'Time', value: _formatDuration(_elapsed)),
              _buildMetric(
                r,
                label: 'Avg. Pace',
                value: _formatPace(_elapsed, distanceKm),
              ),
              _buildMetric(r, label: 'BPM', value: '--'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSecondaryStats(ResponsiveUtils r, bool isDark) {
    final calories = _estimateCalories(_distanceMeters / 1000.0, _elapsed);
    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            r,
            isDark,
            label: 'Calories',
            value: '$calories',
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildStatCard(
            r,
            isDark,
            label: 'Elevation',
            value: _elevationGain.toStringAsFixed(0),
            suffix: 'm',
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildStatCard(
            r,
            isDark,
            label: 'Source',
            value: _locationReady ? 'GPS' : '--',
          ),
        ),
      ],
    );
  }

  Widget _buildControls(ResponsiveUtils r, bool isDark) {
    if (!_isTracking) {
      return Center(
        child: _buildPrimaryButton(
          r,
          label: 'START',
          onTap: _startTracking,
        ),
      );
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _buildCircleButton(
          r,
          icon: Icons.stop,
          label: 'Stop',
          background: isDark ? Colors.white : Colors.black,
          foreground: isDark ? Colors.black : Colors.white,
          onTap: _stopTracking,
        ),
        _buildCircleButton(
          r,
          icon: _isPaused ? Icons.play_arrow : Icons.pause,
          label: _isPaused ? 'Resume' : 'Pause',
          background: _accentColor(),
          foreground: Colors.white,
          onTap: _togglePause,
        ),
      ],
    );
  }

  Widget _buildPrimaryButton(
    ResponsiveUtils r, {
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: r.spacing(120, min: 100, max: 140),
        height: r.spacing(120, min: 100, max: 140),
        decoration: BoxDecoration(
          color: _accentColor(),
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: _accentColor().withOpacity(0.4),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              fontSize: r.fontSize(18, min: 16, max: 20),
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCircleButton(
    ResponsiveUtils r, {
    required IconData icon,
    required String label,
    required Color background,
    required Color foreground,
    required VoidCallback onTap,
  }) {
    return Column(
      children: [
        GestureDetector(
          onTap: onTap,
          child: Container(
            width: r.spacing(70, min: 60, max: 80),
            height: r.spacing(70, min: 60, max: 80),
            decoration: BoxDecoration(
              color: background,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.15),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Icon(icon, color: foreground, size: 30),
          ),
        ),
        r.heightBox(8, min: 6, max: 10),
        Text(
          label,
          style: TextStyle(
            fontSize: r.fontSize(12, min: 10, max: 14),
            fontWeight: FontWeight.w600,
            color:
                Theme.of(context).textTheme.bodyMedium?.color?.withOpacity(0.7),
          ),
        ),
      ],
    );
  }

  Widget _buildMetric(
    ResponsiveUtils r, {
    required String label,
    required String value,
  }) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: r.fontSize(18, min: 16, max: 20),
            fontWeight: FontWeight.w800,
          ),
        ),
        r.heightBox(4, min: 3, max: 5),
        Text(
          label,
          style: TextStyle(
            fontSize: r.fontSize(12, min: 10, max: 14),
            color:
                Theme.of(context).textTheme.bodyMedium?.color?.withOpacity(0.6),
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard(
    ResponsiveUtils r,
    bool isDark, {
    required String label,
    required String value,
    String? suffix,
  }) {
    return Container(
      padding: r.paddingAll(14, min: 12, max: 16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1C1C1C) : Colors.white,
        borderRadius: BorderRadius.circular(r.radius(18, min: 16, max: 20)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.2 : 0.06),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: r.fontSize(11, min: 10, max: 12),
              color: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.color
                  ?.withOpacity(0.6),
            ),
          ),
          r.heightBox(8, min: 6, max: 10),
          Row(
            children: [
              Text(
                value,
                style: TextStyle(
                  fontSize: r.fontSize(20, min: 16, max: 22),
                  fontWeight: FontWeight.w800,
                ),
              ),
              if (suffix != null)
                Text(
                  suffix,
                  style: TextStyle(
                    fontSize: r.fontSize(12, min: 10, max: 14),
                    color: Theme.of(context)
                        .textTheme
                        .bodyMedium
                        ?.color
                        ?.withOpacity(0.6),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildHealthImportSection(ResponsiveUtils r, bool isDark) {
    return Container(
      width: double.infinity,
      padding: r.paddingAll(18, min: 16, max: 20),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1C1C1C) : Colors.white,
        borderRadius: BorderRadius.circular(r.radius(20, min: 18, max: 22)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.2 : 0.06),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Synced from Apple Health / Health Connect',
            style: TextStyle(
              fontSize: r.fontSize(14, min: 12, max: 16),
              fontWeight: FontWeight.w700,
            ),
          ),
          r.heightBox(8, min: 6, max: 10),
          if (!_healthReadReady)
            TextButton(
              onPressed: _requestHealthRead,
              child: Text(
                'Connect to sync runs from Nike Run Club',
                style: TextStyle(
                  fontSize: r.fontSize(12, min: 10, max: 14),
                  fontWeight: FontWeight.w600,
                ),
              ),
            )
          else if (_loadingWorkouts)
            const Center(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 8.0),
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            )
          else if (_recentWorkouts.isEmpty)
            Text(
              'No recent workouts yet. Sync your Apple Health or Health Connect data to see runs and walks here.',
              style: TextStyle(
                fontSize: r.fontSize(12, min: 10, max: 14),
                color: Theme.of(context)
                    .textTheme
                    .bodyMedium
                    ?.color
                    ?.withOpacity(0.6),
              ),
            )
          else
            Column(
              children: _recentWorkouts
                  .map((workout) => _buildWorkoutRow(r, workout))
                  .toList(),
            ),
        ],
      ),
    );
  }

  Widget _buildWorkoutRow(ResponsiveUtils r, HealthDataPoint workout) {
    final duration = workout.dateTo.difference(workout.dateFrom);
    final label = _workoutLabel(workout);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: _accentColor().withOpacity(0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(
              label == 'Walk' ? Icons.directions_walk : Icons.directions_run,
              color: _accentColor(),
              size: 18,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$label - ${workout.sourceName}',
                  style: TextStyle(
                    fontSize: r.fontSize(13, min: 11, max: 15),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  '${_formatDuration(duration)} - ${_formatDate(workout.dateFrom)}',
                  style: TextStyle(
                    fontSize: r.fontSize(11, min: 10, max: 12),
                    color: Theme.of(context)
                        .textTheme
                        .bodyMedium
                        ?.color
                        ?.withOpacity(0.6),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime dateTime) {
    final month = dateTime.month.toString().padLeft(2, '0');
    final day = dateTime.day.toString().padLeft(2, '0');
    return '${dateTime.year}-$month-$day';
  }

  String _workoutLabel(HealthDataPoint workout) {
    try {
      final dynamic value = workout.value;
      final dynamic activity = value?.workoutActivityType;
      if (activity is HealthWorkoutActivityType) {
        if (activity == HealthWorkoutActivityType.WALKING) return 'Walk';
        if (activity == HealthWorkoutActivityType.RUNNING) return 'Run';
      }
    } catch (_) {
      // Ignore
    }
    return 'Workout';
  }

  Widget _buildSummaryRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}
