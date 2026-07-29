import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:opennutritracker/core/domain/entity/intake_entity.dart';
import 'package:opennutritracker/core/domain/entity/intake_type_entity.dart';
import 'package:opennutritracker/core/utils/locator.dart';
import 'package:opennutritracker/core/utils/navigation_options.dart';
import 'package:opennutritracker/core/services/home_refresh_service.dart';
import 'package:opennutritracker/features/home/presentation/bloc/home_bloc.dart';
import 'package:opennutritracker/features/profile/profile_page.dart';
import 'package:opennutritracker/features/progress/progress_page.dart';
import 'package:opennutritracker/features/exercise/log_exercise_page.dart';
import 'package:opennutritracker/features/food/scan_food_page.dart';
import 'package:opennutritracker/features/add_meal/presentation/add_meal_screen.dart';
import 'package:opennutritracker/features/add_meal/presentation/add_meal_type.dart';
import 'package:opennutritracker/features/daily_tracking/data/daily_tracking_data_source.dart';
import 'package:opennutritracker/features/daily_tracking/domain/entity/logged_item_entity.dart';
import 'package:opennutritracker/features/daily_tracking/presentation/widgets/recently_uploaded_widget.dart';
import 'package:opennutritracker/features/friends/presentation/friends_page.dart';
import 'dart:ui';
import 'dart:math' as math;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:opennutritracker/core/utils/responsive_utils.dart';
// New redesign components
import 'package:opennutritracker/features/home/presentation/widgets/painters/cut_circle_progress_painter.dart';
import 'package:opennutritracker/features/home/presentation/widgets/calorie_breakdown_modal.dart';
import 'package:opennutritracker/features/home/presentation/widgets/metric_card.dart';
import 'package:opennutritracker/features/home/presentation/widgets/macro_card.dart';
import 'package:opennutritracker/features/home/presentation/widgets/nutrition_pager.dart';
import 'package:opennutritracker/features/water_tracking/presentation/widgets/water_logging_widget.dart';
import 'package:opennutritracker/core/services/run_tracking_service.dart';

class NewHomePage extends StatefulWidget {
  const NewHomePage({super.key});

  @override
  State<NewHomePage> createState() => _NewHomePageState();
}

class _NewHomePageState extends State<NewHomePage>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late HomeBloc _homeBloc;
  int _currentPage = 0;
  int _streakDays = 0;
  Set<DateTime> _loggedDays = {};
  int _selectedNavIndex = 0;
  AnimationController? _navAnimationController;
  Animation<double>? _navAnimation;
  bool _isActionSheetOpen = false;
  late PageController _pageController;
  int _currentSlide = 0;
  bool _isLoadingStreak = false;

  // Profile data for avatar in nav bar
  String? _firstName;
  String? _lastName;
  dynamic _avatarColor;
  String? _profilePictureUrl;

  // Daily tracking
  final _dailyTrackingDataSource = locator<DailyTrackingDataSource>();
  List<LoggedItemEntity>? _recentlyLoggedItems;
  bool _isLoadingRecentItems = false;

  final _runTrackingService = locator<RunTrackingService>();

  // Water tracking
  double _waterIntake = 0.0; // in fl oz
  double _waterGoal = 64.0; // 8 cups = 64 fl oz

  // Cache for daily totals to avoid repeated database calls
  Map<String, int>? _cachedDailyTotals;
  DateTime? _lastTotalsUpdate;
  bool _isLoadingTotals = false;
  bool _isSyncing = false;
  bool _refreshInFlight = false;
  StreamSubscription<void>? _refreshSubscription;

  @override
  void initState() {
    super.initState();
    _homeBloc = locator<HomeBloc>();
    _pageController = PageController();
    _navAnimationController = AnimationController(
      duration: Duration(milliseconds: 300),
      vsync: this,
    );
    _navAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
          parent: _navAnimationController!, curve: Curves.easeInOut),
    );

    // Load essential data only
    _loadProfileData();
    _loadWaterIntake();
    _loadRecentlyLoggedItems();
    _loadDailyTotals();

    // Load streak in background (it's slow)
    _calculateStreak();

    // Add observer to detect when app comes back to foreground
    WidgetsBinding.instance.addObserver(this);

    _refreshSubscription = locator<HomeRefreshService>().stream.listen((_) {
      _refreshDashboard(showSyncing: true);
    });
  }

  Future<void> _loadWaterIntake() async {
    final prefs = await SharedPreferences.getInstance();
    final today = DateTime.now();
    final dateKey = '${today.year}-${today.month}-${today.day}';

    setState(() {
      _waterIntake = prefs.getDouble('water_intake_$dateKey') ?? 0.0;
      _waterGoal = prefs.getDouble('water_goal') ?? 64.0;
    });
  }

  Future<void> _saveWaterIntake() async {
    final prefs = await SharedPreferences.getInstance();
    final today = DateTime.now();
    final dateKey = '${today.year}-${today.month}-${today.day}';

    await prefs.setDouble('water_intake_$dateKey', _waterIntake);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      // App came back to foreground, reload data
      _refreshDashboard(showSyncing: false);
    }
  }

  /// Refresh essential dashboard data only (fast refresh)
  Future<void> _refreshDashboard({bool showSyncing = true}) async {
    if (_refreshInFlight) return;
    _refreshInFlight = true;
    if (showSyncing) {
      _setSyncing(true);
    }

    // Clear cache to force fresh data
    _cachedDailyTotals = null;
    _lastTotalsUpdate = null;

    // Reload HomeBloc to get fresh Hive data
    _homeBloc.add(const LoadItemsEvent());

    // Only load fast queries - skip expensive streak calculation
    await Future.wait([
      _loadRecentlyLoggedItems(),
      _loadDailyTotals(),
    ]);

    // Trigger rebuild
    if (mounted) {
      setState(() {});
    }

    if (showSyncing) {
      await Future.delayed(const Duration(milliseconds: 500));
      _setSyncing(false);
    }
    _refreshInFlight = false;
  }

  void _setSyncing(bool value) {
    if (!mounted) return;
    if (_isSyncing == value) return;
    setState(() {
      _isSyncing = value;
    });
  }

  Future<void> _loadRecentlyLoggedItems() async {
    if (_isLoadingRecentItems) return; // Prevent concurrent loads

    setState(() {
      _isLoadingRecentItems = true;
    });

    try {
      final items =
          await _dailyTrackingDataSource.getRecentlyLoggedItems(limit: 5);
      if (mounted) {
        setState(() {
          _recentlyLoggedItems = items;
          _isLoadingRecentItems = false;
        });
      }
    } catch (e) {
      print('Error loading recently logged items: $e');
      if (mounted) {
        setState(() {
          _isLoadingRecentItems = false;
        });
      }
    }
  }

  /// Load daily totals - immediate, no caching for instant updates
  Future<void> _loadDailyTotals() async {
    if (_isLoadingTotals) return; // Prevent concurrent loads

    setState(() {
      _isLoadingTotals = true;
    });

    try {
      final totals =
          await _dailyTrackingDataSource.getDailyTotals(DateTime.now());
      if (mounted) {
        setState(() {
          _cachedDailyTotals = totals;
          _lastTotalsUpdate = DateTime.now();
          _isLoadingTotals = false;
        });
      }
    } catch (e) {
      print('Error getting daily totals: $e');
      if (mounted) {
        setState(() {
          _cachedDailyTotals = {
            'calories': 0,
            'protein': 0,
            'carbs': 0,
            'fats': 0,
            'caloriesBurned': 0,
            'caloriesConsumed': 0,
          };
          _lastTotalsUpdate = DateTime.now();
          _isLoadingTotals = false;
        });
      }
    }
  }

  Map<String, int> _getDailyTotalsFromSupabase() {
    // Return cached data or default values
    return _cachedDailyTotals ??
        {
          'calories': 0,
          'protein': 0,
          'carbs': 0,
          'fats': 0,
          'caloriesBurned': 0,
          'caloriesConsumed': 0,
        };
  }

  Future<void> _loadProfileData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _firstName = prefs.getString('firstName');
      _lastName = prefs.getString('lastName');
      _profilePictureUrl = prefs.getString('profilePictureUrl');

      // Load avatar color - can be either int or string
      // Try int first (solid color)
      final colorInt = prefs.getInt('avatarColor');
      if (colorInt != null) {
        _avatarColor = Color(colorInt);
      } else {
        // Try string (gradient)
        final colorString = prefs.getString('avatarColor');
        if (colorString != null && colorString.startsWith('LinearGradient')) {
          // Parse gradient
          final match = RegExp(r'0x([0-9A-Fa-f]{8}).*0x([0-9A-Fa-f]{8})')
              .firstMatch(colorString);
          if (match != null) {
            _avatarColor = LinearGradient(
              colors: [
                Color(int.parse(match.group(1)!, radix: 16)),
                Color(int.parse(match.group(2)!, radix: 16)),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            );
          }
        }
      }
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _navAnimationController?.dispose();
    _pageController.dispose();
    _refreshSubscription?.cancel();
    super.dispose();
  }

  void _onNavTap(int index) {
    if (_selectedNavIndex != index) {
      // If leaving Profile tab, reload profile data to update nav avatar
      if (_selectedNavIndex == 3) {
        _loadProfileData();
      }

      setState(() {
        _selectedNavIndex = index;
      });
      _navAnimationController?.forward(from: 0);

      // Reload profile data when switching to Profile tab
      if (index == 3) {
        _loadProfileData();
      }

      // Refresh dashboard when switching back to Home tab
      if (index == 0) {
        _refreshDashboard(showSyncing: false);
      }
    }
  }

  Future<void> _calculateStreak() async {
    if (_isLoadingStreak) return; // Prevent concurrent loads

    setState(() {
      _isLoadingStreak = true;
    });

    try {
      // Get all logged items from Supabase
      final allItems =
          await _dailyTrackingDataSource.getRecentlyLoggedItems(limit: 365);

      print('DEBUG: Total logged items: ${allItems.length}');

      if (allItems.isEmpty) {
        print('DEBUG: No logged items found');
        if (mounted) {
          setState(() {
            _streakDays = 0;
            _isLoadingStreak = false;
          });
        }
        return;
      }

      // Group items by date
      final loggedDates = <DateTime>{};
      for (var item in allItems) {
        final date = DateTime(
          item.loggedAt.year,
          item.loggedAt.month,
          item.loggedAt.day,
        );
        loggedDates.add(date);
        print('DEBUG: Logged date: ${date.year}-${date.month}-${date.day}');
      }

      // Calculate streak from today backwards
      int streak = 0;
      final today = DateTime.now();
      final todayDate = DateTime(today.year, today.month, today.day);

      print(
          'DEBUG: Today date: ${todayDate.year}-${todayDate.month}-${todayDate.day}');
      print('DEBUG: Unique logged dates: ${loggedDates.length}');

      // Check if today has any logs
      DateTime checkDate = todayDate;

      while (loggedDates.contains(checkDate)) {
        streak++;
        print(
            'DEBUG: Streak day ${streak}: ${checkDate.year}-${checkDate.month}-${checkDate.day}');
        checkDate = checkDate.subtract(Duration(days: 1));
      }

      print('DEBUG: Final streak: $streak');

      if (mounted) {
        setState(() {
          _streakDays = streak;
          _loggedDays = loggedDates;
          _isLoadingStreak = false;
        });
      }
    } catch (e) {
      print('Error calculating streak: $e');
      if (mounted) {
        setState(() {
          _streakDays = 0;
          _isLoadingStreak = false;
        });
      }
    }
  }

  bool _isDayLogged(DateTime day) {
    final dayDate = DateTime(day.year, day.month, day.day);
    return _loggedDays.contains(dayDate);
  }

  @override
  Widget build(BuildContext context) {
    final r = context.responsive;

    return BlocBuilder<HomeBloc, HomeState>(
      bloc: _homeBloc,
      builder: (context, state) {
        if (state is HomeInitial) {
          _homeBloc.add(const LoadItemsEvent());
          return _buildLoadingState();
        } else if (state is HomeLoadingState) {
          return _buildLoadingState();
        } else if (state is HomeLoadedState) {
          return _buildLoadedState(state);
        }
        return _buildLoadingState();
      },
    );
  }

  Widget _buildLoadingState() {
    return const Scaffold(
      body: Center(child: CircularProgressIndicator()),
    );
  }

  Widget _buildLoadedState(HomeLoadedState state) {
    // Combine all meals for recently uploaded
    final recentMeals = [
      ...state.breakfastIntakeList,
      ...state.lunchIntakeList,
      ...state.dinnerIntakeList,
      ...state.snackIntakeList,
    ];

    return Scaffold(
      extendBody: true,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Stack(
        children: [
          SafeArea(
            bottom: false,
            child: _selectedNavIndex == 0
                ? Column(
                    children: [
                      _buildHeader(),
                      _buildSyncingIndicator(),
                      _buildResumeRunBanner(context.responsive),
                      Expanded(
                        child: RefreshIndicator(
                          onRefresh: () => _refreshDashboard(showSyncing: true),
                          child: SingleChildScrollView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            child: Builder(
                              builder: (context) {
                                final supabaseTotals =
                                    _getDailyTotalsFromSupabase();

                                // Combine Hive and Supabase data
                                final totalSupplied = state.totalKcalSupplied +
                                    supabaseTotals['caloriesConsumed']!
                                        .toDouble();
                                final totalBurned = state.totalKcalBurned +
                                    supabaseTotals['caloriesBurned']!
                                        .toDouble();
                                final totalLeft = state.totalKcalLeft -
                                    supabaseTotals['caloriesConsumed']!
                                        .toDouble() +
                                    supabaseTotals['caloriesBurned']!
                                        .toDouble();

                                final totalProtein =
                                    state.totalProteinsIntake +
                                        supabaseTotals['protein']!.toDouble();
                                final totalCarbs = state.totalCarbsIntake +
                                    supabaseTotals['carbs']!.toDouble();
                                final totalFats = state.totalFatsIntake +
                                    supabaseTotals['fats']!.toDouble();

                                return Column(
                                  children: [
                                    _buildWeekCalendar(),
                                    context.responsive
                                        .heightBox(16, min: 12, max: 18),
                                    NutritionPager(
                                      caloriesLeft: totalLeft,
                                      supplied: totalSupplied,
                                      burned: totalBurned,
                                      proteinIntake: totalProtein,
                                      proteinGoal: state.totalProteinsGoal,
                                      carbsIntake: totalCarbs,
                                      carbsGoal: state.totalCarbsGoal,
                                      fatIntake: totalFats,
                                      fatGoal: state.totalFatsGoal,
                                      waterIntake: _waterIntake,
                                      waterGoal: _waterGoal,
                                      onWaterLog: (amount) {
                                        setState(() {
                                          _waterIntake =
                                              (_waterIntake + amount)
                                                  .clamp(0, 1000);
                                        });
                                        _saveWaterIntake();
                                      },
                                      meals: recentMeals,
                                    ),
                                    context.responsive
                                        .heightBox(16, min: 12, max: 18),
                                    _buildRecentlyUploaded(recentMeals),
                                    const SizedBox(height: 116),
                                  ],
                                );
                              },
                            ),
                          ),
                        ),
                      ),
                    ],
                  )
                : _selectedNavIndex == 1
                    ? const ProgressPage()
                    : _selectedNavIndex == 2
                        ? const FriendsPage()
                        : _selectedNavIndex == 3
                            ? ProfilePage(
                                onProfileUpdated: _loadProfileData,
                              )
                            : Center(
                                child: Text(
                                  'Coming Soon',
                                  style: TextStyle(
                                      fontSize: context.responsive
                                          .fontSize(24, min: 18, max: 27),
                                      fontWeight: FontWeight.w700),
                                ),
                              ),
          ),
          _buildBottomNavigation(),
          _buildFloatingActionButton(),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(
            width: 38,
            height: 38,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(
                  context.responsive.radius(9, min: 8, max: 10)),
              child: Image.asset(
                'assets/icon/fuelfit_logo_square.png',
                fit: BoxFit.cover,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Text(
            'FuelFit',
            style: TextStyle(
              fontSize: context.responsive.fontSize(22, min: 20, max: 24),
              fontWeight: FontWeight.w700,
              color: Theme.of(context).colorScheme.onSurface,
              letterSpacing: 0,
            ),
          ),
          const Spacer(),
          Container(
            padding: context.responsive.paddingSymmetric(
                horizontal: 12,
                vertical: 6,
                minH: 10,
                maxH: 14,
                minV: 5,
                maxV: 7),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface.withOpacity(0.68),
              borderRadius: BorderRadius.circular(
                  context.responsive.radius(18, min: 16, max: 20)),
              border: Border.all(
                color: Theme.of(context).brightness == Brightness.light
                    ? Colors.black.withOpacity(0.08)
                    : Colors.white.withOpacity(0.12),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('🔥',
                    style: TextStyle(
                        fontSize:
                            context.responsive.fontSize(15, min: 13, max: 16))),
                const SizedBox(width: 5),
                Text(
                  '$_streakDays',
                  style: TextStyle(
                    fontSize: context.responsive.fontSize(15, min: 13, max: 16),
                    fontWeight: FontWeight.w700,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSyncingIndicator() {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 200),
      switchInCurve: Curves.easeInOut,
      switchOutCurve: Curves.easeInOut,
      child: !_isSyncing
          ? const SizedBox.shrink()
          : Padding(
              padding: const EdgeInsets.only(bottom: 8.0),
              child: Center(
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Theme.of(context).brightness == Brightness.light
                        ? Colors.black.withOpacity(0.06)
                        : Colors.white.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        width: 10,
                        height: 10,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Theme.of(context).brightness == Brightness.light
                                ? Colors.black
                                : Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Syncing...',
                        style: TextStyle(
                          fontSize:
                              context.responsive.fontSize(10, min: 9, max: 11),
                          fontWeight: FontWeight.w600,
                          color: Theme.of(context)
                              .textTheme
                              .bodyMedium
                              ?.color
                              ?.withOpacity(0.8),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
    );
  }

  Widget _buildResumeRunBanner(ResponsiveUtils r) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return AnimatedBuilder(
      animation: _runTrackingService,
      builder: (context, _) {
        if (!_runTrackingService.isTracking) {
          return const SizedBox.shrink();
        }

        final distanceKm = _runTrackingService.distanceMeters / 1000.0;
        final duration =
            _runTrackingService.formatDuration(_runTrackingService.elapsed);
        final calories = _runTrackingService.estimateCalories();
        final modeLabel =
            _runTrackingService.mode == RunTrackingMode.run ? 'Run' : 'Walk';

        return Container(
          margin: r.paddingSymmetric(horizontal: 16, vertical: 8),
          padding: r.paddingAll(16, min: 12, max: 18),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF1C1C1C) : Colors.white,
            borderRadius: BorderRadius.circular(r.radius(18, min: 16, max: 20)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(isDark ? 0.2 : 0.08),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: const Color(0xFFFF9F43).withOpacity(0.15),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  modeLabel == 'Run'
                      ? Icons.directions_run
                      : Icons.directions_walk,
                  color: const Color(0xFFFF9F43),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$modeLabel in progress',
                      style: TextStyle(
                        fontSize: r.fontSize(14, min: 12, max: 16),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      '${distanceKm.toStringAsFixed(2)} km • $duration • $calories kcal',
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
              TextButton(
                onPressed: () {
                  Navigator.of(context)
                      .pushNamed(NavigationOptions.runWorkoutRoute);
                },
                child: Text(
                  'Resume',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFFFF9F43),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildWeekCalendar() {
    final now = DateTime.now();
    // Show 60 days total: 30 days before and 30 days after today
    final startDate = now.subtract(Duration(days: 30));
    final scrollController = ScrollController(
      initialScrollOffset:
          30 * 82.0 - 150, // Center on today (30 days * item width - offset)
    );

    return SizedBox(
      height: 100,
      child: ShaderMask(
        shaderCallback: (Rect bounds) {
          return LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [
              Theme.of(context).brightness == Brightness.light
                  ? Color(0xFFFFF9F0)
                  : Theme.of(context).scaffoldBackgroundColor,
              Colors.transparent,
              Colors.transparent,
              Theme.of(context).brightness == Brightness.light
                  ? Color(0xFFFFF9F0)
                  : Theme.of(context).scaffoldBackgroundColor,
            ],
            stops: [0.0, 0.1, 0.9, 1.0],
          ).createShader(bounds);
        },
        blendMode: BlendMode.dstOut,
        child: ListView.builder(
          controller: scrollController,
          scrollDirection: Axis.horizontal,
          padding: EdgeInsets.symmetric(horizontal: 16),
          physics: ClampingScrollPhysics(),
          itemCount: 61, // 60 days total + today
          itemBuilder: (context, index) {
            final day = startDate.add(Duration(days: index));
            final isToday = DateUtils.isSameDay(day, now);
            final isFuture = day.isAfter(now) && !isToday;

            return _buildDayCircle(day, isToday, isFuture);
          },
        ),
      ),
    );
  }

  Widget _buildDayCircle(DateTime day, bool isToday, bool isFuture) {
    final dayNames = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];
    final dayName = dayNames[day.weekday % 7];
    final isLogged = _isDayLogged(day);

    return Container(
      width: 70,
      margin: EdgeInsets.only(right: 12),
      child: Column(
        children: [
          Text(
            dayName,
            style: TextStyle(
              fontSize: context.responsive.fontSize(13, min: 9, max: 14),
              color: isToday
                  ? Theme.of(context).textTheme.bodyLarge?.color
                  : Theme.of(context)
                      .textTheme
                      .bodyMedium
                      ?.color
                      ?.withOpacity(0.45),
              fontWeight: isToday ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
          context.responsive.heightBox(8, min: 6, max: 9),
          Container(
            width: 64,
            height: 64,
            padding: context.responsive.paddingAll(6, min: 4, max: 6),
            decoration: isToday
                ? BoxDecoration(
                    color: Theme.of(context).brightness == Brightness.light
                        ? Colors.white
                        : Color(0xFF2C2C2E),
                    borderRadius: BorderRadius.circular(
                        context.responsive.radius(18, min: 16, max: 19)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.08),
                        blurRadius: 12,
                        offset: Offset(0, 3),
                      ),
                    ],
                  )
                : null,
            child: Stack(
              children: [
                // Circle border for all dates
                Center(
                  child: Container(
                    width: 52,
                    height: 52,
                    child: (!isFuture && !isLogged && !isToday)
                        ? CustomPaint(
                            size: Size(52, 52),
                            painter: DottedCirclePainter(
                              color: Theme.of(context).brightness ==
                                      Brightness.dark
                                  ? Colors.grey[600]!
                                  : Colors.grey[350]!,
                              strokeWidth: 2,
                              gap: 3,
                            ),
                          )
                        : Container(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: isToday
                                    ? Color(
                                        0xFF69FF89) // Green for today (both modes)
                                    : (isFuture
                                        ? (Theme.of(context).brightness ==
                                                Brightness.dark
                                            ? Colors.grey[600]!
                                            : Colors.grey[300]!)
                                        : (isLogged
                                            ? Color(
                                                0xFF69FF89) // Green for logged days (both modes)
                                            : (Theme.of(context).brightness ==
                                                    Brightness.dark
                                                ? Colors.grey[600]!
                                                : Colors.grey[350]!))),
                                width: isToday ? 2.5 : 2,
                              ),
                            ),
                          ),
                  ),
                ),
                // Day number
                Center(
                  child: Text(
                    '${day.day}',
                    style: TextStyle(
                      fontSize:
                          context.responsive.fontSize(22, min: 16, max: 25),
                      fontWeight: FontWeight.w700,
                      color: isToday
                          ? Theme.of(context).textTheme.bodyLarge?.color
                          : (isFuture || !isLogged
                              ? Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.color
                                  ?.withOpacity(0.28)
                              : Theme.of(context).textTheme.bodyLarge?.color),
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

  Widget _buildCaloriesCard(
      double caloriesLeft, double supplied, double burned) {
    final total = caloriesLeft + supplied;
    final progress = total > 0 ? supplied / total : 0.0;
    final r = context.responsive;

    return GestureDetector(
      onTap: () {
        showCalorieBreakdown(
          context,
          caloriesConsumed: supplied,
          caloriesBurned: burned,
          dailyGoal: total,
        );
      },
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
                    child: Text(
                      '${caloriesLeft.toInt()}',
                      style: TextStyle(
                        fontSize: r.fontSize(56, min: 42, max: 64),
                        fontWeight: FontWeight.w900,
                        color: Theme.of(context).textTheme.bodyLarge?.color,
                        height: 1.0,
                      ),
                    ),
                  ),
                  r.heightBox(4, min: 2, max: 5),
                  Text(
                    'Calories left',
                    style: TextStyle(
                      fontSize: r.fontSize(14, min: 11, max: 16),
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

  Widget _buildNutritionSlide() {
    final r = context.responsive;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Three nutrition cards in a row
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
          // Health Score card
          Container(
            width: double.infinity,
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
                        color: Theme.of(context).textTheme.bodyLarge?.color,
                      ),
                    ),
                    Text(
                      'N/A',
                      style: TextStyle(
                        fontSize: r.fontSize(24, min: 20, max: 28),
                        fontWeight: FontWeight.w900,
                        color: Theme.of(context).textTheme.bodyLarge?.color,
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

  Widget _buildHealthSlide() {
    final r = context.responsive;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          // Apple Health connection card
          Container(
            width: double.infinity,
            padding: r.paddingAll(24, min: 20, max: 28),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFFFF6B9D), Color(0xFFC06C84)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius:
                  BorderRadius.circular(r.radius(20, min: 18, max: 22)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.15),
                  blurRadius: 12,
                  offset: Offset(0, 4),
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
                        return Text('❌', style: TextStyle(fontSize: 32));
                      },
                    ),
                  ),
                ),
                SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Connect Apple Health',
                        style: TextStyle(
                          fontSize: r.fontSize(18, min: 16, max: 20),
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                      r.heightBox(4, min: 3, max: 5),
                      Text(
                        'to track your steps.',
                        style: TextStyle(
                          fontSize: r.fontSize(14, min: 12, max: 16),
                          color: Colors.white.withOpacity(0.9),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          r.heightBox(16, min: 12, max: 18),
          // Steps and Water cards
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: r.paddingAll(16, min: 12, max: 18),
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
                        'Calories burned',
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
                        '0 cal',
                        style: TextStyle(
                          fontSize: r.fontSize(20, min: 16, max: 24),
                          fontWeight: FontWeight.w900,
                          color: Theme.of(context).textTheme.bodyLarge?.color,
                        ),
                      ),
                      r.heightBox(12, min: 10, max: 14),
                      Row(
                        children: [
                          Text('🚶',
                              style: TextStyle(
                                  fontSize: r.fontSize(16, min: 14, max: 18))),
                          SizedBox(width: 8),
                          Text(
                            'Steps\n0 cal',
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
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: GestureDetector(
                  onTap: () {
                    showWaterLoggingSheet(
                      context,
                      currentIntake: _waterIntake,
                      dailyGoal: _waterGoal,
                      onLog: (amount) {
                        setState(() {
                          _waterIntake = (_waterIntake + amount).clamp(0, 1000);
                        });
                        _saveWaterIntake();
                        Navigator.pop(context);
                      },
                    );
                  },
                  child: Container(
                    padding: r.paddingAll(16, min: 12, max: 18),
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
                          children: [
                            Text('💧',
                                style: TextStyle(
                                    fontSize:
                                        r.fontSize(16, min: 14, max: 18))),
                            SizedBox(width: 8),
                            Text(
                              'Water',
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
                          '${(_waterIntake / 8).toStringAsFixed(1)} fl oz (${(_waterIntake / 8).toStringAsFixed(0)} cups)',
                          style: TextStyle(
                            fontSize: r.fontSize(14, min: 12, max: 16),
                            fontWeight: FontWeight.w700,
                            color: Theme.of(context).textTheme.bodyLarge?.color,
                          ),
                        ),
                        r.heightBox(8, min: 6, max: 10),
                        Row(
                          children: [
                            Icon(Icons.remove_circle_outline,
                                size: 24, color: Colors.grey),
                            Spacer(),
                            Icon(Icons.add_circle,
                                size: 24, color: Colors.blue),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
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

  Widget _buildRecentlyUploaded(List<IntakeEntity> meals) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Recently uploaded',
            style: TextStyle(
              fontSize: context.responsive.fontSize(24, min: 18, max: 27),
              fontWeight: FontWeight.w900,
              color: Theme.of(context).textTheme.bodyLarge?.color,
            ),
          ),
          context.responsive.heightBox(16, min: 12, max: 18),
          // Show Supabase logged items if available, otherwise show Hive meals
          _recentlyLoggedItems != null && _recentlyLoggedItems!.isNotEmpty
              ? Column(
                  children: _recentlyLoggedItems!
                      .take(3)
                      .map((item) => Padding(
                            padding: EdgeInsets.only(bottom: 12),
                            child: _buildLoggedItemCard(item),
                          ))
                      .toList(),
                )
              : (meals.isEmpty
                  ? _buildEmptyMealCard()
                  : Column(
                      children: meals
                          .take(3)
                          .map((meal) => Padding(
                                padding: EdgeInsets.only(bottom: 12),
                                child: _buildMealCard(meal),
                              ))
                          .toList(),
                    )),
        ],
      ),
    );
  }

  Widget _buildLoggedItemCard(LoggedItemEntity item) {
    final timeAgo = _getTimeAgo(item.loggedAt);

    return Container(
      padding: context.responsive.paddingAll(16, min: 12, max: 18),
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.light
            ? Colors.white
            : Color(0xFF2A2D2A),
        borderRadius: BorderRadius.circular(
            context.responsive.radius(16, min: 14, max: 17)),
      ),
      child: Row(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: item.isFood ? Color(0xFFFFF3E0) : Color(0xFFE3F2FD),
              borderRadius: BorderRadius.circular(
                  context.responsive.radius(12, min: 10, max: 13)),
            ),
            child: Center(
              child: Text(
                item.isFood ? '🍽️' : '💪',
                style: TextStyle(
                    fontSize:
                        context.responsive.fontSize(28, min: 21, max: 32)),
              ),
            ),
          ),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.itemName,
                  style: TextStyle(
                    fontSize: context.responsive.fontSize(16, min: 12, max: 18),
                    fontWeight: FontWeight.w600,
                    color: Theme.of(context).textTheme.bodyLarge?.color,
                  ),
                ),
                context.responsive.heightBox(2, min: 1, max: 2),
                Text(
                  '$timeAgo • ${item.calories} cal',
                  style: TextStyle(
                    fontSize: context.responsive.fontSize(14, min: 10, max: 16),
                    color: Theme.of(context)
                        .textTheme
                        .bodyMedium
                        ?.color
                        ?.withOpacity(0.7),
                  ),
                ),
                if (item.isFood) ...[
                  context.responsive.heightBox(4, min: 3, max: 4),
                  Text(
                    '🍖 ${item.protein}g • 🌾 ${item.carbs}g • 💧 ${item.fats}g',
                    style: TextStyle(
                      fontSize:
                          context.responsive.fontSize(12, min: 9, max: 13),
                      color: Theme.of(context)
                          .textTheme
                          .bodyMedium
                          ?.color
                          ?.withOpacity(0.6),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _getTimeAgo(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inMinutes < 1) {
      return 'Just now';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}h ago';
    } else {
      return '${difference.inDays}d ago';
    }
  }

  Widget _buildEmptyMealCard() {
    return Container(
      padding: context.responsive.paddingAll(24, min: 18, max: 27),
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.light
            ? Colors.white
            : Color(0xFF2A2D2A),
        borderRadius: BorderRadius.circular(
            context.responsive.radius(20, min: 18, max: 22)),
      ),
      child: Row(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: BorderRadius.circular(
                  context.responsive.radius(12, min: 10, max: 13)),
            ),
            child: Center(
              child: Text('🥗',
                  style: TextStyle(
                      fontSize:
                          context.responsive.fontSize(32, min: 24, max: 36))),
            ),
          ),
          SizedBox(width: 16),
          Expanded(
            child: Text(
              'Tap + to add your first meal of the day',
              style: TextStyle(
                fontSize: context.responsive.fontSize(14, min: 10, max: 16),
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
    );
  }

  Widget _buildMealCard(IntakeEntity meal) {
    return Container(
      padding: context.responsive.paddingAll(16, min: 12, max: 18),
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.light
            ? Colors.white
            : Color(0xFF2A2D2A),
        borderRadius: BorderRadius.circular(
            context.responsive.radius(16, min: 14, max: 17)),
      ),
      child: Row(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: BorderRadius.circular(
                  context.responsive.radius(12, min: 10, max: 13)),
            ),
            child: Center(
              child: Text(_getMealEmoji(meal.type.name),
                  style: TextStyle(
                      fontSize:
                          context.responsive.fontSize(28, min: 21, max: 32))),
            ),
          ),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  meal.meal.name ?? 'Unknown meal',
                  style: TextStyle(
                    fontSize: context.responsive.fontSize(16, min: 12, max: 18),
                    fontWeight: FontWeight.w600,
                    color: Theme.of(context).textTheme.bodyLarge?.color,
                  ),
                ),
                context.responsive.heightBox(2, min: 1, max: 2),
                Text(
                  '${_getMealTypeName(meal.type)} • ${meal.totalKcal.toInt()} cal',
                  style: TextStyle(
                    fontSize: context.responsive.fontSize(14, min: 10, max: 16),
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
        ],
      ),
    );
  }

  String _getMealEmoji(String mealType) {
    switch (mealType.toLowerCase()) {
      case 'breakfast':
        return '🍳';
      case 'lunch':
        return '🍱';
      case 'dinner':
        return '🍽️';
      case 'snack':
        return '🍎';
      default:
        return '🥗';
    }
  }

  String _getMealTypeName(IntakeTypeEntity type) {
    switch (type) {
      case IntakeTypeEntity.breakfast:
        return 'Breakfast';
      case IntakeTypeEntity.lunch:
        return 'Lunch';
      case IntakeTypeEntity.dinner:
        return 'Dinner';
      case IntakeTypeEntity.snack:
        return 'Snack';
    }
  }

  Widget _buildBottomNavigation() {
    return Positioned(
      left: 0,
      right: 0,
      bottom: 0,
      child: ClipRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
          child: Container(
            height: 82 + MediaQuery.of(context).padding.bottom,
            padding: EdgeInsets.only(
              left: 8,
              right: 72,
              top: 8,
              bottom: MediaQuery.of(context).padding.bottom,
            ),
            decoration: BoxDecoration(
              color: Theme.of(context).brightness == Brightness.light
                  ? Colors.white.withOpacity(0.72)
                  : const Color(0xFF1C1C1E).withOpacity(0.74),
              border: Border(
                top: BorderSide(
                  color: Theme.of(context).brightness == Brightness.light
                      ? Colors.black.withOpacity(0.08)
                      : Colors.white.withOpacity(0.10),
                ),
              ),
            ),
            child: Row(
              children: [
                _buildNavItem(Icons.home_rounded, 'Home', 0, null),
                _buildNavItem(Icons.bar_chart_rounded, 'Progress', 1, null),
                _buildNavItem(Icons.people_alt_rounded, 'Friends', 2, null),
                _buildNavItem(
                  Icons.person_rounded,
                  'Profile',
                  3,
                  _buildProfileAvatar(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFloatingActionButton() {
    return Positioned(
      right: 16,
      bottom: MediaQuery.of(context).padding.bottom + 18,
      child: ClipOval(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
          child: Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: Theme.of(context).brightness == Brightness.light
                  ? Colors.black.withOpacity(0.88)
                  : Colors.white.withOpacity(0.18),
              shape: BoxShape.circle,
              border: Border.all(
                color: Theme.of(context).brightness == Brightness.light
                    ? Colors.white.withOpacity(0.18)
                    : Colors.white.withOpacity(0.22),
              ),
            ),
            child: AnimatedRotation(
              turns: _isActionSheetOpen ? 0.125 : 0,
              duration: const Duration(milliseconds: 250),
              child: IconButton(
                icon: const Icon(Icons.add, color: Colors.white, size: 24),
                onPressed: () {
                  if (_isActionSheetOpen) {
                    Navigator.pop(context);
                  } else {
                    _showActionSheet();
                  }
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget? _buildProfileAvatar() {
    // Priority: Profile Picture > Avatar Color > null
    if (_profilePictureUrl != null) {
      return Container(
        width: 24,
        height: 24,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          image: DecorationImage(
            image: NetworkImage(_profilePictureUrl!),
            fit: BoxFit.cover,
          ),
        ),
      );
    }

    if (_firstName != null && _lastName != null && _avatarColor != null) {
      final initials = '${_firstName![0]}${_lastName![0]}'.toUpperCase();

      return Container(
        width: 24,
        height: 24,
        decoration: _avatarColor is LinearGradient
            ? BoxDecoration(
                gradient: _avatarColor as LinearGradient,
                shape: BoxShape.circle,
              )
            : BoxDecoration(
                color: _avatarColor as Color,
                shape: BoxShape.circle,
              ),
        child: Center(
          child: Text(
            initials,
            style: TextStyle(
              color: Colors.white,
              fontSize: context.responsive.fontSize(10, min: 8, max: 11),
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      );
    }
    return null;
  }

  Widget _buildNavItem(
      IconData icon, String label, int index, Widget? customWidget) {
    final isActive = _selectedNavIndex == index;
    final activeColor = Theme.of(context).colorScheme.primary;
    final inactiveColor = Theme.of(context).brightness == Brightness.light
        ? const Color(0xFF8E8E93)
        : Colors.white.withOpacity(0.54);

    return Expanded(
      child: Semantics(
        selected: isActive,
        button: true,
        label: label,
        child: GestureDetector(
          onTap: () => _onNavTap(index),
          behavior: HitTestBehavior.opaque,
          child: SizedBox(
            height: 60,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AnimatedScale(
                  scale: isActive ? 1.04 : 1,
                  duration: const Duration(milliseconds: 180),
                  child: customWidget ??
                      Icon(
                        icon,
                        color: isActive ? activeColor : inactiveColor,
                        size: 23,
                      ),
                ),
                const SizedBox(height: 3),
                Text(
                  label,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 10,
                    height: 1.1,
                    color: isActive ? activeColor : inactiveColor,
                    fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
                    letterSpacing: 0,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showActionSheet() {
    setState(() {
      _isActionSheetOpen = true;
    });
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withOpacity(0.22),
      isScrollControlled: true,
      builder: (context) => _buildActionSheet(),
    ).then((_) {
      setState(() {
        _isActionSheetOpen = false;
      });
    });
  }

  Widget _buildActionSheet() {
    final r = context.responsive;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        12,
        0,
        12,
        MediaQuery.of(context).padding.bottom + 92,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(r.radius(28, min: 24, max: 30)),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
          child: Container(
            padding: r.paddingAll(14, min: 12, max: 16),
            decoration: BoxDecoration(
              color: isDark
                  ? const Color(0xFF1C1C1E).withOpacity(0.82)
                  : Colors.white.withOpacity(0.80),
              border: Border.all(
                color: isDark
                    ? Colors.white.withOpacity(0.12)
                    : Colors.black.withOpacity(0.08),
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 36,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: isDark
                        ? Colors.white.withOpacity(0.22)
                        : Colors.black.withOpacity(0.18),
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
                Row(
                  children: [
                    Expanded(
                      child: _buildActionCard(
                    Icons.fitness_center,
                    'Log exercise',
                    () async {
                      Navigator.pop(context);
                      final result = await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const LogExercisePage(),
                        ),
                      );
                      if (result == true) {
                        await _refreshDashboard();
                      }
                    },
                  ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _buildActionCard(
                    Icons.bookmark,
                    'Saved foods',
                    () {
                      Navigator.pop(context);
                      // TODO: Navigate to saved foods
                    },
                  ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: _buildActionCard(
                    Icons.search,
                    'Food Database',
                    () async {
                      Navigator.pop(context);
                      final result = await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const AddMealScreen(),
                          settings: RouteSettings(
                            arguments: AddMealScreenArguments(
                              AddMealType.snackType,
                              DateTime.now(),
                            ),
                          ),
                        ),
                      );
                      // Refresh dashboard if food was logged
                      if (result == true) {
                        await _refreshDashboard();
                      }
                    },
                  ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _buildActionCard(
                    Icons.photo_camera,
                    'Scan food',
                    () {
                      Navigator.pop(context);
                      showGeneralDialog(
                        context: context,
                        barrierDismissible: false,
                        barrierColor: Colors.transparent,
                        pageBuilder: (context, animation, secondaryAnimation) {
                          return const ScanFoodPage();
                        },
                        transitionBuilder:
                            (context, animation, secondaryAnimation, child) {
                          return FadeTransition(
                            opacity: animation,
                            child: child,
                          );
                        },
                        transitionDuration: Duration(milliseconds: 200),
                      );
                    },
                  ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildActionCard(IconData icon, String label, VoidCallback onTap) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final r = context.responsive;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: r.spacing(88, min: 80, max: 96),
        decoration: BoxDecoration(
          color: isDark
              ? Colors.white.withOpacity(0.08)
              : Colors.black.withOpacity(0.035),
          borderRadius: BorderRadius.circular(r.radius(18, min: 16, max: 20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: r.iconSize(25, min: 23, max: 28),
              color: isDark ? const Color(0xFFE2E3DD) : const Color(0xFF1C1C1C),
            ),
            SizedBox(height: r.spacing(7, min: 5, max: 8)),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: r.fontSize(14, min: 10, max: 16),
                  fontWeight: FontWeight.w600,
                  color: isDark ? const Color(0xFFE2E3DD) : const Color(0xFF1C1C1C),
                  letterSpacing: 0,
                ),
                maxLines: 1,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class DottedCirclePainter extends CustomPainter {
  final Color color;
  final double strokeWidth;
  final double gap;

  DottedCirclePainter({
    required this.color,
    required this.strokeWidth,
    required this.gap,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;

    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - strokeWidth) / 2;
    final circumference = 2 * math.pi * radius;
    final dashCount = (circumference / (gap + strokeWidth)).floor();
    final dashAngle = (2 * math.pi) / dashCount;

    for (int i = 0; i < dashCount; i++) {
      final startAngle = i * dashAngle;
      final sweepAngle = (strokeWidth / circumference) * 2 * math.pi;

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        sweepAngle,
        false,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(DottedCirclePainter oldDelegate) => false;
}

class CircularProgressPainter extends CustomPainter {
  final double progress;
  final Color color;

  CircularProgressPainter({
    required this.progress,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    // Background circle - use a darker color for dark mode if needed
    final backgroundPaint = Paint()
      ..color = Color(0xFFE0E0E0) // Light gray that works in both modes
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8;

    canvas.drawCircle(center, radius - 4, backgroundPaint);

    // Progress arc
    final progressPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8
      ..strokeCap = StrokeCap.round;

    final sweepAngle = 2 * math.pi * progress;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius - 4),
      -math.pi / 2,
      sweepAngle,
      false,
      progressPaint,
    );
  }

  @override
  bool shouldRepaint(CircularProgressPainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.color != color;
  }
}
