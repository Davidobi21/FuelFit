import 'dart:async';

import 'package:flutter/material.dart';
import 'package:health/health.dart';
import 'package:opennutritracker/core/domain/entity/intake_entity.dart';
import 'package:opennutritracker/core/services/health_data_service.dart';
import 'package:opennutritracker/core/utils/locator.dart';
import 'package:opennutritracker/core/utils/responsive_utils.dart';
import 'package:opennutritracker/features/add_meal/domain/entity/meal_entity.dart';
import 'package:opennutritracker/core/utils/haptics.dart';
import 'package:opennutritracker/features/home/presentation/widgets/painters/cut_circle_progress_painter.dart';
import 'package:opennutritracker/features/home/presentation/widgets/macro_card.dart';
import 'package:opennutritracker/features/home/presentation/widgets/animated_number_ticker.dart';
import 'package:url_launcher/url_launcher.dart';

/// Horizontal pager widget containing calorie card, macros, and health information
/// Swipe left/right to navigate between 3 pages
class NutritionPager extends StatefulWidget {
  final double caloriesLeft;
  final double supplied;
  final double burned;
  final double proteinIntake;
  final double proteinGoal;
  final double carbsIntake;
  final double carbsGoal;
  final double fatIntake;
  final double fatGoal;
  final double waterIntake;
  final double waterGoal;
  final Function(double) onWaterLog;
  final List<IntakeEntity> meals;

  const NutritionPager({
    super.key,
    required this.caloriesLeft,
    required this.supplied,
    required this.burned,
    required this.proteinIntake,
    required this.proteinGoal,
    required this.carbsIntake,
    required this.carbsGoal,
    required this.fatIntake,
    required this.fatGoal,
    required this.waterIntake,
    required this.waterGoal,
    required this.onWaterLog,
    required this.meals,
  });

  @override
  State<NutritionPager> createState() => _NutritionPagerState();
}

class _NutritionPagerState extends State<NutritionPager> {
  late PageController _pageController;
  int _currentSlide = 0;
  bool _showingCaloriesLeft = true;
  final List<double> _pageHeights = [0, 0, 0];
  final HealthDataService _healthService = locator<HealthDataService>();
  HealthConnectionState? _healthState;
  bool _healthLoading = true;
  bool _isConnectingHealth = false;
  int _stepsToday = 0;
  double _caloriesBurnedToday = 0.0;
  int _latestHeartRate = 0;
  StreamSubscription<int>? _sensorStepsSub;
  List<HealthDataPoint> _recentRuns = [];
  bool _loadingRuns = false;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _loadHealthState();
  }

  void _toggleCaloriesView() {
    setState(() {
      _showingCaloriesLeft = !_showingCaloriesLeft;
    });
  }

  void _updatePageHeight(int index, double height) {
    if (!mounted) return;
    if (height <= 0) return;
    if (_pageHeights[index] == height) return;
    setState(() {
      _pageHeights[index] = height;
    });
  }

  @override
  void dispose() {
    _sensorStepsSub?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _loadHealthState() async {
    setState(() {
      _healthLoading = true;
    });

    final state = await _healthService.getConnectionState();
    if (!mounted) return;

    setState(() {
      _healthState = state;
      _healthLoading = false;
    });

    await _refreshSteps();
    // Load recent runs after refreshing steps/permissions
    await _loadRecentRuns();
  }

  Future<void> _refreshSteps() async {
    _sensorStepsSub?.cancel();
    _sensorStepsSub = null;

    final state = _healthState;
    if (state == null) return;

    if (state.source == HealthDataSource.appleHealth ||
        state.source == HealthDataSource.healthConnect) {
      final now = DateTime.now();
      final start = DateTime(now.year, now.month, now.day);
      final steps = await _healthService.getStepsFromHealth(start, now);
      double calories = 0.0;
      int latestHR = 0;
      if (state.hasCaloriesPermission) {
        calories = await _healthService.getCaloriesBurnedFromHealth(start, now);
      }
      if (state.hasHeartRatePermission) {
        final heartRateData = await _healthService.getHeartRateData(start, now);
        latestHR = heartRateData.isNotEmpty
            ? (heartRateData.last.value as NumericHealthValue)
                .numericValue
                .toInt()
            : 0;
      }
      if (!mounted) return;
      setState(() {
        _stepsToday = steps;
        _caloriesBurnedToday = calories;
        _latestHeartRate = latestHR;
      });
      return;
    }

    if (state.source == HealthDataSource.sensors) {
      final granted =
          await _healthService.ensureActivityRecognitionPermission();
      if (!granted) {
        if (!mounted) return;
        setState(() {
          _stepsToday = 0;
          _caloriesBurnedToday = 0.0;
          _latestHeartRate = 0;
        });
        return;
      }

      _sensorStepsSub = _healthService.sensorStepsTodayStream().listen(
        (steps) {
          if (!mounted) return;
          setState(() {
            _stepsToday = steps;
          });
        },
        onError: (error) {
          // Handle sensor not available error
          if (!mounted) return;
          setState(() {
            _stepsToday = 0;
          });
        },
      );
    }
  }

  Future<void> _loadRecentRuns() async {
    if (_loadingRuns) return;
    setState(() {
      _loadingRuns = true;
    });

    try {
      final now = DateTime.now();
      final start = now.subtract(const Duration(days: 7));
      final workouts = await _healthService.getWorkouts(start, now);

      if (!mounted) return;
      setState(() {
        _recentRuns = workouts
            .where((w) {
              if (w.value is WorkoutHealthValue) {
                final workoutType =
                    (w.value as WorkoutHealthValue).workoutActivityType;
                return workoutType == HealthWorkoutActivityType.RUNNING ||
                    workoutType == HealthWorkoutActivityType.WALKING;
              }
              return false;
            })
            .take(1)
            .toList();
      });
    } catch (_) {
      // Ignore errors
    } finally {
      if (mounted) {
        setState(() {
          _loadingRuns = false;
        });
      }
    }
  }

  Future<void> _connectHealth() async {
    if (_isConnectingHealth) return;
    setState(() {
      _isConnectingHealth = true;
    });

    try {
      if (_healthService.isAndroid) {
        final healthConnectAvailable =
            await _healthService.isHealthConnectAvailable();

        if (!healthConnectAvailable) {
          if (!mounted) return;
          showDialog(
            context: context,
            builder: (context) => AlertDialog(
              title: const Text('Health Connect Required'),
              content: const Text(
                  'Health Connect is not available on your device. Please install Health Connect from the Google Play Store to sync your health data.'),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
                TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                    _openHealthConnectInstall();
                  },
                  child: const Text('Install'),
                ),
              ],
            ),
          );
          setState(() {
            _isConnectingHealth = false;
          });
          return;
        }
      }

      final granted = await _healthService.requestHealthPermissions(const [
        HealthDataType.STEPS,
        HealthDataType.WORKOUT,
        HealthDataType.ACTIVE_ENERGY_BURNED,
        HealthDataType.HEART_RATE,
      ]);

      if (!granted) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(_healthService.isIOS
                  ? 'Apple Health permissions were denied. Please check the Health app settings.'
                  : 'Health Connect permissions were denied. Please check your Health Connect app settings.')),
        );
        setState(() {
          _isConnectingHealth = false;
        });
        return;
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(_healthService.isIOS
                ? 'Failed to connect to Apple Health: $e'
                : 'Failed to connect to Health Connect: $e')),
      );
      setState(() {
        _isConnectingHealth = false;
      });
      return;
    }

    if (!mounted) return;
    setState(() {
      _isConnectingHealth = false;
    });

    await _loadHealthState();
  }

  Future<void> _openHealthConnectInstall() async {
    const url =
        'https://play.google.com/store/apps/details?id=com.google.android.apps.healthdata';
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to open the store link.')),
      );
    }
  }

  double _getPageHeight() {
    // Return different heights based on current page
    switch (_currentSlide) {
      case 0: // Page 1: Calorie card + Macros
        return 360;
      case 1: // Page 2: Sodium, Fiber, Sugar, Health Score
        return 320;
      case 2: // Page 3: Health Connect / Apple Health, Steps, Calories Burned, Recent Run
        return 420;
      default:
        return 360;
    }
  }

  double _fallbackHeightForIndex(int index) {
    switch (index) {
      case 0:
        return 360;
      case 1:
        return 320;
      case 2:
        return 420;
      default:
        return 360;
    }
  }

  double _resolveHeight(int index) {
    return _pageHeights[index] > 0
        ? _pageHeights[index]
        : _fallbackHeightForIndex(index);
  }

  double _interpolatedHeight() {
    if (!_pageController.hasClients) {
      return _resolveHeight(_currentSlide) + 16;
    }
    final page = _pageController.page ?? _currentSlide.toDouble();
    final left = page.floor().clamp(0, 2);
    final right = page.ceil().clamp(0, 2);
    final t = (page - left).clamp(0.0, 1.0);
    final leftHeight = _resolveHeight(left);
    final rightHeight = _resolveHeight(right);
    final interpolated = leftHeight + (rightHeight - leftHeight) * t;
    if (t > 0 && t < 1) {
      final maxHeight = leftHeight > rightHeight ? leftHeight : rightHeight;
      return maxHeight + 16;
    }
    return interpolated + 16;
  }

  @override
  Widget build(BuildContext context) {
    final r = context.responsive;
    final dynamicHeight = _interpolatedHeight();

    return LayoutBuilder(
      builder: (context, constraints) {
        final pageWidth = constraints.maxWidth;
        return Column(
          children: [
            // Offstage measurement pass to get true content heights
            Offstage(
              offstage: true,
              child: Column(
                children: [
                  MeasureSize(
                    onChange: (size) => _updatePageHeight(0, size.height),
                    child: SizedBox(
                      width: pageWidth,
                      child: _buildPage1(),
                    ),
                  ),
                  MeasureSize(
                    onChange: (size) => _updatePageHeight(1, size.height),
                    child: SizedBox(
                      width: pageWidth,
                      child: _buildPage2(),
                    ),
                  ),
                  MeasureSize(
                    onChange: (size) => _updatePageHeight(2, size.height),
                    child: SizedBox(
                      width: pageWidth,
                      child: _buildPage3(),
                    ),
                  ),
                ],
              ),
            ),
            // Horizontal PageView with animated dynamic height
            AnimatedBuilder(
              animation: _pageController,
              builder: (context, _) {
                final height = _interpolatedHeight();
                return AnimatedContainer(
                  duration: Duration(milliseconds: 200),
                  curve: Curves.easeInOut,
                  height: height,
                  child: PageView(
                    controller: _pageController,
                    onPageChanged: (index) {
                      setState(() {
                        _currentSlide = index;
                      });
                      // If user navigates to the third page, attempt to load
                      // recent runs (guarded inside _loadRecentRuns).
                      if (index == 2) {
                        _loadRecentRuns();
                      }
                    },
                    children: [
                      SizedBox(width: pageWidth, child: _buildPage1()),
                      SizedBox(width: pageWidth, child: _buildPage2()),
                      SizedBox(width: pageWidth, child: _buildPage3()),
                    ],
                  ),
                );
              },
            ),
            r.heightBox(8, min: 6, max: 10),
            // Page indicators
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                3,
                (index) => Container(
                  margin: EdgeInsets.symmetric(horizontal: 4),
                  width: _currentSlide == index ? 24 : 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: _currentSlide == index
                        ? Theme.of(context).textTheme.bodyLarge?.color
                        : Theme.of(context)
                            .textTheme
                            .bodyMedium
                            ?.color
                            ?.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildPage1() {
    final r = context.responsive;
    final proteinLeft = (widget.proteinGoal - widget.proteinIntake)
        .clamp(0.0, widget.proteinGoal);
    final carbsLeft =
        (widget.carbsGoal - widget.carbsIntake).clamp(0.0, widget.carbsGoal);
    final fatLeft =
        (widget.fatGoal - widget.fatIntake).clamp(0.0, widget.fatGoal);

    return Column(
      children: [
        // Calorie card
        _buildCaloriesCard(),
        r.heightBox(16, min: 12, max: 18),
        // Macro cards row
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              Expanded(
                child: MacroCard(
                  emoji: '🍖',
                  label: 'Protein',
                  remaining: proteinLeft,
                  total: widget.proteinGoal,
                  color: Color(0xFFE57373),
                  showingLeft: _showingCaloriesLeft,
                  onTap: _toggleCaloriesView,
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: MacroCard(
                  emoji: '🌾',
                  label: 'Carbs',
                  remaining: carbsLeft,
                  total: widget.carbsGoal,
                  color: Color(0xFFD4A373),
                  showingLeft: _showingCaloriesLeft,
                  onTap: _toggleCaloriesView,
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: MacroCard(
                  emoji: '💧',
                  label: 'Fat',
                  remaining: fatLeft,
                  total: widget.fatGoal,
                  color: Color(0xFF64B5F6),
                  showingLeft: _showingCaloriesLeft,
                  onTap: _toggleCaloriesView,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCaloriesCard() {
    final total = widget.caloriesLeft + widget.supplied;
    final progress = total > 0 ? widget.supplied / total : 0.0;
    final r = context.responsive;
    final consumed = widget.supplied.clamp(0.0, total);
    final displayValue = _showingCaloriesLeft ? widget.caloriesLeft : consumed;
    final labelText =
        _showingCaloriesLeft ? 'Calories left' : 'Calories consumed';

    return GestureDetector(
      onTap: _toggleCaloriesView,
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: 16),
        padding: r.paddingAll(20, min: 16, max: 24),
        decoration: BoxDecoration(
          color: Theme.of(context).brightness == Brightness.light
              ? Colors.white
              : Color(0xFF2A2D2A),
          borderRadius: BorderRadius.circular(r.radius(24, min: 22, max: 26)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 12,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            // Left side: Calorie number
            Expanded(
              flex: 2,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: AnimatedNumberTicker(
                      value: displayValue,
                      duration: Duration(milliseconds: 500),
                      style: TextStyle(
                        fontSize: r.fontSize(56, min: 42, max: 64),
                        fontWeight: FontWeight.w900,
                        color: Theme.of(context).textTheme.bodyLarge?.color,
                        height: 1.0,
                      ),
                    ),
                  ),
                  r.heightBox(4, min: 2, max: 5),
                  AnimatedSwitcher(
                    duration: Duration(milliseconds: 200),
                    child: Text(
                      labelText,
                      key: ValueKey(labelText),
                      style: TextStyle(
                        fontSize: r.fontSize(14, min: 11, max: 16),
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
            r.widthBox(16, min: 12, max: 20),
            // Right side: Cut circle progress
            SizedBox(
              width: 120,
              height: 120,
              child: CustomPaint(
                painter: CutCircleProgressPainter(
                  progress: progress.clamp(0.0, 1.0),
                  color: Color(0xFF69FF89),
                  backgroundColor:
                      Theme.of(context).brightness == Brightness.dark
                          ? Colors.grey.withOpacity(0.3)
                          : Colors.grey.withOpacity(0.2),
                  cutPercentage: 0.25,
                  strokeWidth: 10.0,
                ),
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '${(progress * 100).toInt()}%',
                        style: TextStyle(
                          fontSize: r.fontSize(20, min: 16, max: 24),
                          fontWeight: FontWeight.w700,
                          color: Theme.of(context).textTheme.bodyLarge?.color,
                        ),
                      ),
                      Text(
                        'used',
                        style: TextStyle(
                          fontSize: r.fontSize(11, min: 9, max: 12),
                          color: Theme.of(context)
                              .textTheme
                              .bodyMedium
                              ?.color
                              ?.withOpacity(0.5),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPage2() {
    final r = context.responsive;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final hasMeals = widget.meals.isNotEmpty;
    final healthScore = _calculateHealthScore(widget.meals);

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          // Sodium, Fiber, Sugar cards
          Row(
            children: [
              Expanded(
                child: _buildSmallMetricCard(
                  emoji: '🧂',
                  label: 'Sodium',
                  value: '0',
                  unit: 'mg',
                  color: Color(0xFFBA68C8),
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: _buildSmallMetricCard(
                  emoji: '🥦',
                  label: 'Fiber',
                  value: '0',
                  unit: 'g',
                  color: Color(0xFF81C784),
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: _buildSmallMetricCard(
                  emoji: '🍬',
                  label: 'Sugar',
                  value: '0',
                  unit: 'g',
                  color: Color(0xFFFFB74D),
                ),
              ),
            ],
          ),
          r.heightBox(16, min: 12, max: 18),
          // Health Score and Water Intake side by side
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Health Score Card
                Expanded(
                  child: Container(
                    padding: r.paddingAll(20, min: 16, max: 24),
                    decoration: BoxDecoration(
                      color: isDark ? Color(0xFF2A2D2A) : Colors.white,
                      borderRadius:
                          BorderRadius.circular(r.radius(20, min: 18, max: 22)),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(isDark ? 0.2 : 0.06),
                          blurRadius: 8,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Health Score',
                              style: TextStyle(
                                fontSize: r.fontSize(18, min: 14, max: 20),
                                fontWeight: FontWeight.w700,
                                color: Theme.of(context)
                                    .textTheme
                                    .bodyLarge
                                    ?.color,
                              ),
                            ),
                            Text(
                              hasMeals ? healthScore.toStringAsFixed(0) : '--',
                              style: TextStyle(
                                fontSize: r.fontSize(24, min: 20, max: 28),
                                fontWeight: FontWeight.w900,
                                color: Theme.of(context)
                                    .textTheme
                                    .bodyLarge
                                    ?.color,
                              ),
                            ),
                          ],
                        ),
                        r.heightBox(8, min: 6, max: 10),
                        Container(
                          height: 4,
                          decoration: BoxDecoration(
                            color: Colors.grey.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                        r.heightBox(12, min: 10, max: 14),
                        Text(
                          'Track a few foods to generate your health score for today. Your score reflects nutritional content and how processed your meals are.',
                          style: TextStyle(
                            fontSize: r.fontSize(13, min: 11, max: 15),
                            color: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.color
                                ?.withOpacity(0.7),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(width: 12),
                // Water Intake Card (rectangular, side by side)
                Expanded(
                  child: Container(
                    padding: r.paddingAll(20, min: 16, max: 24),
                    decoration: BoxDecoration(
                      color: isDark ? Color(0xFF2A2D2A) : Colors.white,
                      borderRadius:
                          BorderRadius.circular(r.radius(20, min: 18, max: 22)),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(isDark ? 0.2 : 0.06),
                          blurRadius: 8,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Water',
                          style: TextStyle(
                            fontSize: r.fontSize(16, min: 13, max: 18),
                            fontWeight: FontWeight.w700,
                            color: Theme.of(context).textTheme.bodyLarge?.color,
                          ),
                        ),
                        Text(
                          '${widget.waterIntake.toInt()} / ${widget.waterGoal.toInt()} fl oz',
                          style: TextStyle(
                            fontSize: r.fontSize(13, min: 11, max: 15),
                            color: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.color
                                ?.withOpacity(0.6),
                          ),
                        ),
                        r.heightBox(12, min: 10, max: 14),
                        Center(
                          child: SizedBox(
                            width: r.spacing(56, min: 48, max: 64),
                            height: r.spacing(56, min: 48, max: 64),
                            child: CircularProgressIndicator(
                              value: widget.waterGoal > 0
                                  ? (widget.waterIntake / widget.waterGoal)
                                      .clamp(0.0, 1.0)
                                  : 0.0,
                              strokeWidth: 7,
                              backgroundColor: Colors.grey.withOpacity(0.2),
                              valueColor: AlwaysStoppedAnimation<Color>(
                                widget.waterIntake >= widget.waterGoal
                                    ? Color(0xFF69FF89)
                                    : Color(0xFF64B5F6),
                              ),
                            ),
                          ),
                        ),
                        r.heightBox(12, min: 10, max: 14),
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          children: [
                            _buildWaterAdjustButton(
                              icon: Icons.remove,
                              color: const Color(0xFFFF6B6B),
                              onPressed: () => widget.onWaterLog(-8.0),
                            ),
                            _buildWaterAdjustButton(
                              icon: Icons.add,
                              color: const Color(0xFF64B5F6),
                              onPressed: () => widget.onWaterLog(8.0),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPage3() {
    final r = context.responsive;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final showConnectionCard = _shouldShowHealthConnectionCard();
    final showSensorNote = _healthService.isAndroid &&
        _healthState?.source == HealthDataSource.sensors;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16),
      child: SingleChildScrollView(
        child: Column(
          children: [
            if (showConnectionCard) _buildHealthConnectionSection(r),
            if (showSensorNote) _buildSensorLimitationsText(r),
            if (showConnectionCard || showSensorNote)
              r.heightBox(16, min: 12, max: 18),
            // Steps and Calories cards
            Row(
              children: [
                Expanded(
                  child: _buildStepsCard(r, isDark),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: _buildCaloriesBurnedCard(r, isDark),
                ),
              ],
            ),
            r.heightBox(16, min: 12, max: 18),
            // Recent runs card or placeholder
            if (_recentRuns.isNotEmpty)
              _buildRecentRunCard(r, isDark, _recentRuns.first)
            else
              _buildRecentRunPlaceholder(r, isDark),
          ],
        ),
      ),
    );
  }

  Widget _buildWaterAdjustButton({
    required IconData icon,
    required Color color,
    required VoidCallback onPressed,
  }) {
    return InkResponse(
      onTap: () {
        Haptics.selection();
        onPressed();
      },
      radius: 22,
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: color.withOpacity(0.12),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, size: 18, color: color),
      ),
    );
  }

  double _calculateHealthScore(List<IntakeEntity> meals) {
    if (meals.isEmpty) return 0;

    double totalKcal = 0;
    double wholeKcal = 0;
    double unknownKcal = 0;

    for (final intake in meals) {
      final kcal = intake.totalKcal;
      if (kcal <= 0) continue;

      totalKcal += kcal;
      final source = intake.meal.source;
      final hasBrand = (intake.meal.brands ?? '').trim().isNotEmpty;

      final isWhole = source == MealSourceEntity.nigerianFoods ||
          (source == MealSourceEntity.custom && !hasBrand);
      final isProcessed = source == MealSourceEntity.off ||
          source == MealSourceEntity.fdc ||
          hasBrand;

      if (isWhole) {
        wholeKcal += kcal;
      } else if (isProcessed) {
        // processed kcal reduces the score by increasing totalKcal only
      } else {
        unknownKcal += kcal;
      }
    }

    if (totalKcal <= 0) return 0;
    final score = ((wholeKcal + (unknownKcal * 0.5)) / totalKcal) * 100;
    return score.clamp(0, 100);
  }

  Widget _buildCaloriesBurnedCard(ResponsiveUtils r, bool isDark) {
    final caloriesText =
        _healthLoading ? '--' : _caloriesBurnedToday.toStringAsFixed(0);
    return Container(
      padding: r.paddingAll(16, min: 12, max: 18),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF2A2D2A) : Colors.white,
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
            'Calories Burned',
            style: TextStyle(
              fontSize: r.fontSize(12, min: 10, max: 14),
              color: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.color
                  ?.withOpacity(0.6),
            ),
          ),
          r.heightBox(8, min: 6, max: 10),
          Text(
            '$caloriesText kcal',
            style: TextStyle(
              fontSize: r.fontSize(22, min: 18, max: 26),
              fontWeight: FontWeight.w900,
              color: Theme.of(context).textTheme.bodyLarge?.color,
            ),
          ),
          r.heightBox(8, min: 6, max: 10),
          Text(
            _caloriesSourceLabel(),
            style: TextStyle(
              fontSize: r.fontSize(10, min: 8, max: 12),
              color: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.color
                  ?.withOpacity(0.6),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecentRunCard(
      ResponsiveUtils r, bool isDark, HealthDataPoint run) {
    final duration = run.dateTo.difference(run.dateFrom);
    final durationMinutes = duration.inMinutes;
    final durationSeconds = duration.inSeconds % 60;
    final timeStr = durationMinutes > 0
        ? '$durationMinutes:${durationSeconds.toString().padLeft(2, '0')}'
        : '${durationSeconds}s';

    final workoutValue = run.value is WorkoutHealthValue
        ? run.value as WorkoutHealthValue
        : null;
    final distanceMeters = workoutValue?.totalDistance?.toDouble() ?? 0.0;
    final distanceKm = distanceMeters / 1000.0;

    final pace = distanceMeters > 0 && duration.inSeconds > 0
        ? duration.inSeconds / (distanceMeters / 1000.0)
        : 0.0;
    final paceMinutes = pace ~/ 60;
    final paceSeconds = (pace % 60).round();
    final paceStr =
        '${paceMinutes.toStringAsFixed(0)}\'${paceSeconds.toString().padLeft(2, '0')}"';

    final activityType = workoutValue?.workoutActivityType;
    final isRun = activityType == HealthWorkoutActivityType.RUNNING ||
        activityType == HealthWorkoutActivityType.RUNNING_TREADMILL;
    final dateStr =
        '${run.dateFrom.month}/${run.dateFrom.day}/${run.dateFrom.year}';

    return Container(
      padding: r.paddingAll(16, min: 12, max: 18),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF2A2D2A) : Colors.white,
        borderRadius: BorderRadius.circular(r.radius(20, min: 18, max: 22)),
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
          // FuelFit icon/logo
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: Color(0xFF69FF89),
              borderRadius:
                  BorderRadius.circular(r.radius(12, min: 10, max: 14)),
            ),
            child: Center(
              child: Image.asset(
                'assets/icon/fuelfit_icon.png',
                width: 40,
                height: 40,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) {
                  return Icon(
                    isRun ? Icons.directions_run : Icons.directions_walk,
                    size: 32,
                    color: Colors.black,
                  );
                },
              ),
            ),
          ),
          SizedBox(width: r.spacing(16, min: 12, max: 18)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Date and type
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      dateStr,
                      style: TextStyle(
                        fontSize: r.fontSize(12, min: 10, max: 14),
                        color: Theme.of(context)
                            .textTheme
                            .bodyMedium
                            ?.color
                            ?.withOpacity(0.6),
                      ),
                    ),
                    Text(
                      isRun ? 'Run' : 'Walk',
                      style: TextStyle(
                        fontSize: r.fontSize(12, min: 10, max: 14),
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF69FF89),
                      ),
                    ),
                  ],
                ),
                r.heightBox(6, min: 4, max: 8),
                // Stats row
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${distanceKm.toStringAsFixed(2)}',
                          style: TextStyle(
                            fontSize: r.fontSize(14, min: 12, max: 16),
                            fontWeight: FontWeight.w700,
                            color: Theme.of(context).textTheme.bodyLarge?.color,
                          ),
                        ),
                        Text(
                          'km',
                          style: TextStyle(
                            fontSize: r.fontSize(10, min: 8, max: 12),
                            color: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.color
                                ?.withOpacity(0.6),
                          ),
                        ),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          paceStr,
                          style: TextStyle(
                            fontSize: r.fontSize(14, min: 12, max: 16),
                            fontWeight: FontWeight.w700,
                            color: Theme.of(context).textTheme.bodyLarge?.color,
                          ),
                        ),
                        Text(
                          'pace',
                          style: TextStyle(
                            fontSize: r.fontSize(10, min: 8, max: 12),
                            color: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.color
                                ?.withOpacity(0.6),
                          ),
                        ),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          timeStr,
                          style: TextStyle(
                            fontSize: r.fontSize(14, min: 12, max: 16),
                            fontWeight: FontWeight.w700,
                            color: Theme.of(context).textTheme.bodyLarge?.color,
                          ),
                        ),
                        Text(
                          'time',
                          style: TextStyle(
                            fontSize: r.fontSize(10, min: 8, max: 12),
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
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecentRunPlaceholder(ResponsiveUtils r, bool isDark) {
    return Container(
      padding: r.paddingAll(16, min: 12, max: 18),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF2A2D2A) : Colors.white,
        borderRadius: BorderRadius.circular(r.radius(20, min: 18, max: 22)),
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
          // Placeholder icon
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: Color(0xFF69FF89).withOpacity(0.2),
              borderRadius:
                  BorderRadius.circular(r.radius(12, min: 10, max: 14)),
            ),
            child: Center(
              child: Icon(
                Icons.directions_run,
                size: 32,
                color: Color(0xFF69FF89),
              ),
            ),
          ),
          SizedBox(width: r.spacing(16, min: 12, max: 18)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Recent Run',
                  style: TextStyle(
                    fontSize: r.fontSize(14, min: 12, max: 16),
                    fontWeight: FontWeight.w700,
                    color: Theme.of(context).textTheme.bodyLarge?.color,
                  ),
                ),
                r.heightBox(6, min: 4, max: 8),
                Text(
                  'Start a run to see your recent run here',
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
          ),
        ],
      ),
    );
  }

  String _caloriesSourceLabel() {
    final state = _healthState;
    if (state == null) return 'Source: --';

    switch (state.source) {
      case HealthDataSource.appleHealth:
        return 'Source: Apple Health';
      case HealthDataSource.healthConnect:
        return 'Source: Health Connect';
      case HealthDataSource.sensors:
        return 'Source: Estimated';
      case HealthDataSource.none:
        return 'Source: --';
    }
  }

  Widget _buildHealthConnectionSection(ResponsiveUtils r) {
    if (_healthLoading) {
      return _buildHealthLoadingCard(r);
    }

    if (_healthService.isIOS) {
      final connected = _healthState?.appleHealthConnected ?? false;
      final needsPermissions = _needsHealthPermissions();
      return _buildHealthCard(
        r,
        title: needsPermissions
            ? 'Update Apple Health permissions'
            : connected
                ? 'Apple Health connected'
                : 'Connect Apple Health',
        subtitle: connected
            ? 'Steps and workouts are synced.'
            : 'to track your steps and workouts.',
        gradient: const [Color(0xFFFF6B9D), Color(0xFFC06C84)],
        actionLabel:
            needsPermissions ? 'Update' : (connected ? 'Connected' : 'Connect'),
        onPressed: needsPermissions
            ? _connectHealth
            : (connected ? null : _connectHealth),
      );
    }

    if (_healthService.isAndroid) {
      final available = _healthState?.healthConnectAvailable ?? false;
      if (!available) {
        return _buildHealthConnectBanner(r);
      }

      final connected = _healthState?.healthConnectConnected ?? false;
      final needsPermissions = _needsHealthPermissions();
      return _buildHealthCard(
        r,
        title: needsPermissions
            ? 'Update Health Connect permissions'
            : connected
                ? 'Health Connect connected'
                : 'Connect Health Connect',
        subtitle: connected
            ? 'Steps and workouts are synced.'
            : 'to sync with Samsung Health / Google Fit.',
        gradient: const [Color(0xFF5AC8FA), Color(0xFF34C759)],
        actionLabel:
            needsPermissions ? 'Update' : (connected ? 'Connected' : 'Connect'),
        onPressed: needsPermissions
            ? _connectHealth
            : (connected ? null : _connectHealth),
      );
    }

    return const SizedBox.shrink();
  }

  bool _shouldShowHealthConnectionCard() {
    if (_healthLoading) return true;
    if (_needsHealthPermissions()) return true;

    if (_healthService.isIOS) {
      final connected = _healthState?.appleHealthConnected ?? false;
      return !connected;
    }

    if (_healthService.isAndroid) {
      final available = _healthState?.healthConnectAvailable ?? false;
      if (!available) return true;
      final connected = _healthState?.healthConnectConnected ?? false;
      return !connected;
    }

    return false;
  }

  bool _needsHealthPermissions() {
    final state = _healthState;
    if (state == null) return true;
    final needsTotalCalories = _healthService.isAndroid &&
        (state.healthConnectAvailable) &&
        !state.hasCaloriesPermission;
    return !state.hasStepsPermission ||
        !state.hasWorkoutsPermission ||
        !state.hasCaloriesPermission ||
        !state.hasHeartRatePermission ||
        needsTotalCalories;
  }

  Widget _buildHealthLoadingCard(ResponsiveUtils r) {
    return Container(
      width: double.infinity,
      padding: r.paddingAll(20, min: 16, max: 24),
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.dark
            ? const Color(0xFF2A2D2A)
            : Colors.white,
        borderRadius: BorderRadius.circular(r.radius(20, min: 18, max: 22)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          const SizedBox(
            width: 24,
            height: 24,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
          SizedBox(width: r.spacing(12, min: 10, max: 14)),
          Text(
            'Checking health connection...',
            style: TextStyle(
              fontSize: r.fontSize(14, min: 12, max: 16),
              color: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.color
                  ?.withOpacity(0.7),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHealthCard(
    ResponsiveUtils r, {
    required String title,
    required String subtitle,
    required List<Color> gradient,
    required String actionLabel,
    required VoidCallback? onPressed,
  }) {
    return Container(
      width: double.infinity,
      padding: r.paddingAll(24, min: 20, max: 28),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: gradient,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(r.radius(20, min: 18, max: 22)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.15),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: Image.asset(
                'assets/walking.png',
                width: 64,
                height: 64,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) {
                  return const Icon(Icons.directions_walk, size: 32);
                },
              ),
            ),
          ),
          SizedBox(width: r.spacing(16, min: 12, max: 18)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: r.fontSize(18, min: 16, max: 20),
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                r.heightBox(4, min: 3, max: 5),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: r.fontSize(14, min: 12, max: 16),
                    color: Colors.white.withOpacity(0.9),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: r.spacing(8, min: 6, max: 10)),
          ElevatedButton(
            onPressed: onPressed,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: Colors.black,
              padding: r.paddingSymmetric(
                horizontal: 12,
                vertical: 8,
                minH: 10,
                maxH: 14,
                minV: 6,
                maxV: 10,
              ),
              textStyle: TextStyle(
                fontSize: r.fontSize(12, min: 10, max: 14),
                fontWeight: FontWeight.w700,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            child: _isConnectingHealth && onPressed != null
                ? const SizedBox(
                    width: 14,
                    height: 14,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(actionLabel),
          ),
        ],
      ),
    );
  }

  Widget _buildHealthConnectBanner(ResponsiveUtils r) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: double.infinity,
      padding: r.paddingAll(20, min: 16, max: 24),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF2A2D2A) : Colors.white,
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
            'For better accuracy and to sync with Samsung Health / Google Fit, install Health Connect.',
            style: TextStyle(
              fontSize: r.fontSize(13, min: 11, max: 15),
              color: Theme.of(context).textTheme.bodyLarge?.color,
              fontWeight: FontWeight.w600,
            ),
          ),
          r.heightBox(10, min: 8, max: 12),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: _openHealthConnectInstall,
              child: Text(
                'Install Health Connect',
                style: TextStyle(
                  fontSize: r.fontSize(12, min: 10, max: 14),
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSensorLimitationsText(ResponsiveUtils r) {
    return Padding(
      padding: r.paddingOnly(top: 8),
      child: Text(
        'Steps are estimated using on-device sensors. History may be limited and accuracy can vary by device.',
        style: TextStyle(
          fontSize: r.fontSize(11, min: 10, max: 13),
          color:
              Theme.of(context).textTheme.bodyMedium?.color?.withOpacity(0.7),
        ),
      ),
    );
  }

  Widget _buildStepsCard(ResponsiveUtils r, bool isDark) {
    final stepsText = _healthLoading ? '--' : _stepsToday.toString();
    return Container(
      padding: r.paddingAll(16, min: 12, max: 18),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF2A2D2A) : Colors.white,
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
            'Steps',
            style: TextStyle(
              fontSize: r.fontSize(12, min: 10, max: 14),
              color: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.color
                  ?.withOpacity(0.6),
            ),
          ),
          r.heightBox(8, min: 6, max: 10),
          Text(
            stepsText,
            style: TextStyle(
              fontSize: r.fontSize(22, min: 18, max: 26),
              fontWeight: FontWeight.w900,
              color: Theme.of(context).textTheme.bodyLarge?.color,
            ),
          ),
          r.heightBox(8, min: 6, max: 10),
          Text(
            _stepsSourceLabel(),
            style: TextStyle(
              fontSize: r.fontSize(10, min: 8, max: 12),
              color: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.color
                  ?.withOpacity(0.6),
            ),
          ),
        ],
      ),
    );
  }

  String _stepsSourceLabel() {
    final state = _healthState;
    if (state == null) return 'Source: --';

    switch (state.source) {
      case HealthDataSource.appleHealth:
        return 'Source: Apple Health';
      case HealthDataSource.healthConnect:
        return 'Source: Health Connect';
      case HealthDataSource.sensors:
        return 'Source: Sensors';
      case HealthDataSource.none:
        return 'Source: --';
    }
  }

  Widget _buildSmallMetricCard({
    required String emoji,
    required String label,
    required String value,
    required String unit,
    required Color color,
  }) {
    final r = context.responsive;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: r.paddingAll(12, min: 10, max: 14),
      decoration: BoxDecoration(
        color: isDark ? Color(0xFF2A2D2A) : Colors.white,
        borderRadius: BorderRadius.circular(r.radius(20, min: 18, max: 22)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.2 : 0.06),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            emoji,
            style: TextStyle(fontSize: r.fontSize(24, min: 20, max: 28)),
          ),
          r.heightBox(8, min: 6, max: 10),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              '$value$unit',
              style: TextStyle(
                fontSize: r.fontSize(16, min: 14, max: 18),
                fontWeight: FontWeight.w900,
                color: Theme.of(context).textTheme.bodyLarge?.color,
              ),
            ),
          ),
          r.heightBox(4, min: 3, max: 5),
          Text(
            label,
            style: TextStyle(
              fontSize: r.fontSize(10, min: 8, max: 12),
              color: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.color
                  ?.withOpacity(0.6),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeartRateCard(ResponsiveUtils r, bool isDark) {
    final heartRateText = _healthLoading || _latestHeartRate == 0
        ? '--'
        : _latestHeartRate.toString();
    return Container(
      width: double.infinity,
      padding: r.paddingAll(16, min: 12, max: 18),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF2A2D2A) : Colors.white,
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
          Row(
            children: [
              Text(
                '❤️',
                style: TextStyle(fontSize: r.fontSize(16, min: 14, max: 18)),
              ),
              SizedBox(width: 4),
              Text(
                'Heart Rate',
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
          r.heightBox(8, min: 6, max: 10),
          Text(
            '$heartRateText bpm',
            style: TextStyle(
              fontSize: r.fontSize(22, min: 18, max: 26),
              fontWeight: FontWeight.w900,
              color: Theme.of(context).textTheme.bodyLarge?.color,
            ),
          ),
          r.heightBox(8, min: 6, max: 10),
          Text(
            _heartRateSourceLabel(),
            style: TextStyle(
              fontSize: r.fontSize(10, min: 8, max: 12),
              color: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.color
                  ?.withOpacity(0.6),
            ),
          ),
        ],
      ),
    );
  }

  String _heartRateSourceLabel() {
    final state = _healthState;
    if (state == null) return 'Source: --';

    switch (state.source) {
      case HealthDataSource.appleHealth:
        return 'Source: Apple Health';
      case HealthDataSource.healthConnect:
        return 'Source: Health Connect';
      case HealthDataSource.sensors:
        return 'Source: Sensors';
      case HealthDataSource.none:
        return 'Source: --';
    }
  }
}

class MeasureSize extends StatefulWidget {
  const MeasureSize({
    super.key,
    required this.onChange,
    required this.child,
  });

  final ValueChanged<Size> onChange;
  final Widget child;

  @override
  State<MeasureSize> createState() => _MeasureSizeState();
}

class _MeasureSizeState extends State<MeasureSize> {
  Size _oldSize = Size.zero;

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final box = context.findRenderObject();
      if (box is RenderBox) {
        final newSize = box.size;
        if (newSize != _oldSize) {
          _oldSize = newSize;
          widget.onChange(newSize);
        }
      }
    });
    return widget.child;
  }
}
