import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:opennutritracker/core/domain/entity/intake_entity.dart';
import 'package:opennutritracker/core/domain/entity/intake_type_entity.dart';
import 'package:opennutritracker/core/utils/locator.dart';
import 'package:opennutritracker/features/home/presentation/bloc/home_bloc.dart';
import 'package:opennutritracker/features/profile/profile_page.dart';
import 'package:opennutritracker/features/progress/progress_page.dart';
import 'package:opennutritracker/features/exercise/log_exercise_page.dart';
import 'package:opennutritracker/features/food/scan_food_page.dart';
import 'package:opennutritracker/features/add_meal/presentation/add_meal_screen.dart';
import 'package:opennutritracker/features/add_meal/presentation/add_meal_type.dart';
import 'dart:ui';
import 'dart:math' as math;
import 'package:shared_preferences/shared_preferences.dart';

class NewHomePage extends StatefulWidget {
  const NewHomePage({super.key});

  @override
  State<NewHomePage> createState() => _NewHomePageState();
}

class _NewHomePageState extends State<NewHomePage>
    with SingleTickerProviderStateMixin {
  late HomeBloc _homeBloc;
  int _currentPage = 0;
  int _streakDays = 0;
  Set<DateTime> _loggedDays = {};
  int _selectedNavIndex = 0;
  AnimationController? _navAnimationController;
  Animation<double>? _navAnimation;
  bool _isActionSheetOpen = false;

  // Profile data for avatar in nav bar
  String? _firstName;
  String? _lastName;
  dynamic _avatarColor;

  @override
  void initState() {
    super.initState();
    _homeBloc = locator<HomeBloc>();
    _calculateStreak();
    _navAnimationController = AnimationController(
      duration: Duration(milliseconds: 300),
      vsync: this,
    );
    _navAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
          parent: _navAnimationController!, curve: Curves.easeInOut),
    );
    _loadProfileData();
  }

  Future<void> _loadProfileData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _firstName = prefs.getString('firstName');
      _lastName = prefs.getString('lastName');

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
    _navAnimationController?.dispose();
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
    }
  }

  void _calculateStreak() {
    // TODO: Implement actual streak calculation from database
    // For now using placeholder
    setState(() {
      _streakDays = 0;
    });
  }

  bool _isDayLogged(DateTime day) {
    // TODO: Check from actual data if day has logged meals
    // For now, only today is logged
    return DateUtils.isSameDay(day, DateTime.now());
  }

  @override
  Widget build(BuildContext context) {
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
      backgroundColor: Theme.of(context).brightness == Brightness.light
          ? Color(0xFFFFF9F0)
          : Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Stack(
          children: [
            // Main content based on selected tab
            _selectedNavIndex == 0
                ? Column(
                    children: [
                      // Sticky Header - doesn't scroll
                      _buildHeader(),
                      // Scrollable content
                      Expanded(
                        child: SingleChildScrollView(
                          child: Column(
                            children: [
                              // Week Calendar
                              _buildWeekCalendar(),
                              const SizedBox(height: 16),
                              // Calories Card
                              _buildCaloriesCard(
                                state.totalKcalLeft,
                                state.totalKcalSupplied,
                                state.totalKcalBurned,
                              ),
                              const SizedBox(height: 16),
                              // Macros Cards with PageView
                              _buildMacrosSection(
                                state.totalProteinsIntake,
                                state.totalProteinsGoal,
                                state.totalCarbsIntake,
                                state.totalCarbsGoal,
                                state.totalFatsIntake,
                                state.totalFatsGoal,
                              ),
                              const SizedBox(height: 24),
                              // Recently uploaded section
                              _buildRecentlyUploaded(recentMeals),
                              const SizedBox(
                                  height: 120), // Space for bottom nav
                            ],
                          ),
                        ),
                      ),
                    ],
                  )
                : _selectedNavIndex == 1
                    ? const ProgressPage()
                    : _selectedNavIndex == 3
                        ? ProfilePage(
                            onProfileUpdated: _loadProfileData,
                          )
                        : Center(
                            child: Text(
                              'Coming Soon',
                              style: TextStyle(
                                  fontSize: 24, fontWeight: FontWeight.w700),
                            ),
                          ),
            // Navigation Bar and FAB
            _buildBottomNavigation(),
            _buildFloatingActionButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 16, 16, 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // FuelFit Logo - matching splash screen proportions
          SizedBox(
            width: 64,
            height: 64,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.asset(
                'assets/icon/fuelfit_logo_square.png',
                fit: BoxFit.cover,
              ),
            ),
          ),
          Transform.translate(
            offset: const Offset(-12, 0),
            child: Text(
              'FuelFit',
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.w900,
                color: Theme.of(context).textTheme.bodyLarge?.color,
                letterSpacing: -1.0,
              ),
            ),
          ),
          Spacer(),
          // Streak counter
          Container(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 8,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              children: [
                Text('🔥', style: TextStyle(fontSize: 20)),
                SizedBox(width: 4),
                Text(
                  '$_streakDays',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: Theme.of(context).textTheme.bodyLarge?.color,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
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
              fontSize: 13,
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
          SizedBox(height: 8),
          Container(
            width: 64,
            height: 64,
            padding: EdgeInsets.all(6),
            decoration: isToday
                ? BoxDecoration(
                    color: Theme.of(context).brightness == Brightness.light
                        ? Colors.white
                        : Color(0xFF2C2C2E),
                    borderRadius: BorderRadius.circular(18),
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
                                    ? (Theme.of(context).brightness ==
                                            Brightness.dark
                                        ? Color(0xFF69FF89)
                                        : Color(0xFF1C1C1C))
                                    : (isFuture
                                        ? (Theme.of(context).brightness ==
                                                Brightness.dark
                                            ? Colors.grey[600]!
                                            : Colors.grey[300]!)
                                        : (isLogged
                                            ? (Theme.of(context).brightness ==
                                                    Brightness.dark
                                                ? Color(0xFF69FF89)
                                                : Color(0xFF1C1C1C))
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
                      fontSize: 22,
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

    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16),
      padding: EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.light
            ? Colors.white
            : Color(0xFF2A2D2A),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              // Large circular progress with number inside on the left
              SizedBox(
                width: 140,
                height: 140,
                child: CustomPaint(
                  painter: CircularProgressPainter(
                    progress: progress.clamp(0.0, 1.0),
                    color: Color(0xFF69FF89),
                  ),
                  child: Center(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        '${caloriesLeft.toInt()}',
                        style: TextStyle(
                          fontSize: 48,
                          fontWeight: FontWeight.w900,
                          color: Theme.of(context).textTheme.bodyLarge?.color,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(width: 32),
              // Over and Calories for workout stacked on right
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Over',
                          style: TextStyle(
                            fontSize: 11,
                            color: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.color
                                ?.withOpacity(0.6),
                          ),
                        ),
                        SizedBox(height: 2),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            '${supplied.toInt()}',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color:
                                  Theme.of(context).textTheme.bodyLarge?.color,
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 24),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Calories for\nworkout',
                          maxLines: 2,
                          style: TextStyle(
                            fontSize: 11,
                            height: 1.2,
                            color: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.color
                                ?.withOpacity(0.6),
                          ),
                        ),
                        SizedBox(height: 2),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            '${burned.toInt()}',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color:
                                  Theme.of(context).textTheme.bodyLarge?.color,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 12),
          // Bottom: Calories left text - aligned under circle
          Text(
            'Calories left',
            style: TextStyle(
              fontSize: 16,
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

  Widget _buildMacrosSection(
    double proteinIntake,
    double proteinGoal,
    double carbsIntake,
    double carbsGoal,
    double fatIntake,
    double fatGoal,
  ) {
    return Column(
      children: [
        SizedBox(
          height: 200,
          child: PageView(
            onPageChanged: (page) {
              setState(() {
                _currentPage = page;
              });
            },
            children: [
              _buildMacrosPage(proteinIntake, proteinGoal, carbsIntake,
                  carbsGoal, fatIntake, fatGoal),
              // Add more pages here if needed
            ],
          ),
        ),
        SizedBox(height: 16),
        // Page dots
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(
            1, // Number of pages
            (index) => Container(
              width: 8,
              height: 8,
              margin: EdgeInsets.symmetric(horizontal: 4),
              decoration: BoxDecoration(
                color: _currentPage == index
                    ? Color(0xFF1C1C1C)
                    : Colors.grey[300],
                shape: BoxShape.circle,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMacrosPage(
    double proteinIntake,
    double proteinGoal,
    double carbsIntake,
    double carbsGoal,
    double fatIntake,
    double fatGoal,
  ) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Expanded(
            child: _buildMacroCard('🍖', 'Protein left', proteinIntake,
                proteinGoal, Color(0xFFE57373)),
          ),
          SizedBox(width: 12),
          Expanded(
            child: _buildMacroCard(
                '🌾', 'Carbs left', carbsIntake, carbsGoal, Color(0xFFD4A373)),
          ),
          SizedBox(width: 12),
          Expanded(
            child: _buildMacroCard(
                '💧', 'Fat left', fatIntake, fatGoal, Color(0xFF64B5F6)),
          ),
        ],
      ),
    );
  }

  Widget _buildMacroCard(
      String emoji, String label, double intake, double goal, Color color) {
    final left = (goal - intake).clamp(0, goal);
    final progress = goal > 0 ? intake / goal : 0.0;

    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.light
            ? Colors.white
            : Color(0xFF2A2D2A),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Text(
            '${left.toInt()}g',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w900,
              color: Theme.of(context).textTheme.bodyLarge?.color,
            ),
          ),
          SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.color
                  ?.withOpacity(0.7),
            ),
          ),
          SizedBox(height: 16),
          SizedBox(
            width: 80,
            height: 80,
            child: CustomPaint(
              painter: CircularProgressPainter(
                progress: progress.clamp(0.0, 1.0),
                color: color,
              ),
              child: Center(
                child: Text(emoji, style: TextStyle(fontSize: 32)),
              ),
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
              fontSize: 24,
              fontWeight: FontWeight.w900,
              color: Theme.of(context).textTheme.bodyLarge?.color,
            ),
          ),
          SizedBox(height: 16),
          meals.isEmpty
              ? _buildEmptyMealCard()
              : Column(
                  children: meals
                      .take(3)
                      .map((meal) => Padding(
                            padding: EdgeInsets.only(bottom: 12),
                            child: _buildMealCard(meal),
                          ))
                      .toList(),
                ),
        ],
      ),
    );
  }

  Widget _buildEmptyMealCard() {
    return Container(
      padding: EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.light
            ? Colors.white
            : Color(0xFF2A2D2A),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: Text('🥗', style: TextStyle(fontSize: 32)),
            ),
          ),
          SizedBox(width: 16),
          Expanded(
            child: Text(
              'Tap + to add your first meal of the day',
              style: TextStyle(
                fontSize: 14,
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
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.light
            ? Colors.white
            : Color(0xFF2A2D2A),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: Text(_getMealEmoji(meal.type.name),
                  style: TextStyle(fontSize: 28)),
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
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Theme.of(context).textTheme.bodyLarge?.color,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  '${_getMealTypeName(meal.type)} • ${meal.totalKcal.toInt()} cal',
                  style: TextStyle(
                    fontSize: 14,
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
      left: 16,
      right: 90,
      bottom: 24,
      child: Container(
        height: 70,
        decoration: BoxDecoration(
          color: Theme.of(context).brightness == Brightness.light
              ? Colors.white
              : Color(0xFF2C2C2E),
          borderRadius: BorderRadius.circular(35),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.15),
              blurRadius: 16,
              offset: Offset(0, 4),
              spreadRadius: 0,
            ),
          ],
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Flexible(child: _buildNavItem(Icons.home, 'Home', 0, null)),
              Flexible(
                  child: _buildNavItem(
                      Icons.bar_chart_outlined, 'Progress', 1, null)),
              Flexible(
                  child:
                      _buildNavItem(Icons.people_outline, 'Groups', 2, null)),
              Flexible(
                child: _buildNavItem(
                  Icons.person_outline,
                  'Profile',
                  3,
                  _buildProfileAvatar(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFloatingActionButton() {
    return Positioned(
      right: 16,
      bottom: 24,
      child: Container(
        width: 70,
        height: 70,
        decoration: BoxDecoration(
          color: Color(0xFF1C1C1C),
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.25),
              blurRadius: 12,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: AnimatedRotation(
          turns: _isActionSheetOpen
              ? 0.125
              : 0, // 45 degrees (1/8 turn) for X shape
          duration: Duration(milliseconds: 400),
          child: IconButton(
            icon: Icon(Icons.add, color: Colors.white, size: 32),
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
    );
  }

  Widget? _buildProfileAvatar() {
    if (_firstName != null && _lastName != null && _avatarColor != null) {
      final initials = '${_firstName![0]}${_lastName![0]}'.toUpperCase();

      return Container(
        width: 28,
        height: 28,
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
              fontSize: 12,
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
    return GestureDetector(
      onTap: () => _onNavTap(index),
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: Duration(milliseconds: 250),
        curve: Curves.easeInOut,
        padding: EdgeInsets.symmetric(
          horizontal: isActive ? 16 : 6,
          vertical: 14,
        ),
        decoration: BoxDecoration(
          color: isActive
              ? (Theme.of(context).brightness == Brightness.light
                  ? Color(0xFFF0F0F0)
                  : Colors.white.withOpacity(0.15))
              : Colors.transparent,
          borderRadius: BorderRadius.circular(28),
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              customWidget ??
                  Icon(
                    icon,
                    color: isActive
                        ? (Theme.of(context).brightness == Brightness.light
                            ? Color(0xFF1C1C1C)
                            : Colors.white)
                        : (Theme.of(context).brightness == Brightness.light
                            ? Color(0xFF9E9E9E)
                            : Colors.white.withOpacity(0.5)),
                    size: 22,
                  ),
              if (isActive) ...[
                SizedBox(width: 6),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 13,
                    color: Theme.of(context).brightness == Brightness.light
                        ? Color(0xFF1C1C1C)
                        : Colors.white,
                    fontWeight: FontWeight.w600,
                    letterSpacing: -0.4,
                  ),
                ),
              ],
            ],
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
      barrierColor: Colors.black.withOpacity(0.5),
      isScrollControlled: true,
      builder: (context) => _buildActionSheet(),
    ).then((_) {
      setState(() {
        _isActionSheetOpen = false;
      });
    });
  }

  Widget _buildActionSheet() {
    return Padding(
      padding: EdgeInsets.only(bottom: 110), // Position above FAB
      child: Container(
        height: 270,
        padding: EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              children: [
                Expanded(
                  child: _buildActionCard(
                    Icons.fitness_center,
                    'Log exercise',
                    () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const LogExercisePage(),
                        ),
                      );
                    },
                  ),
                ),
                SizedBox(width: 16),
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
            SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildActionCard(
                    Icons.search,
                    'Food Database',
                    () {
                      Navigator.pop(context);
                      Navigator.push(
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
                    },
                  ),
                ),
                SizedBox(width: 16),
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
    );
  }

  Widget _buildActionCard(IconData icon, String label, VoidCallback onTap) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 110,
        decoration: BoxDecoration(
          color: isDark ? Color(0xFF2A2D2A) : Colors.white,
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(isDark ? 0.2 : 0.06),
              blurRadius: 10,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 36,
              color: isDark ? Color(0xFFE2E3DD) : Color(0xFF1C1C1C),
            ),
            SizedBox(height: 10),
            Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: isDark ? Color(0xFFE2E3DD) : Color(0xFF1C1C1C),
                letterSpacing: -0.2,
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
