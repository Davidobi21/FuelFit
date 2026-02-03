import 'package:flutter/material.dart';
import 'package:opennutritracker/core/utils/responsive_utils.dart';
import 'package:opennutritracker/features/home/presentation/widgets/painters/cut_circle_progress_painter.dart';
import 'package:opennutritracker/features/home/presentation/widgets/macro_card.dart';
import 'package:opennutritracker/features/water_tracking/presentation/widgets/water_logging_widget.dart';
import 'package:opennutritracker/features/home/presentation/widgets/animated_number_ticker.dart';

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
  });

  @override
  State<NutritionPager> createState() => _NutritionPagerState();
}

class _NutritionPagerState extends State<NutritionPager> {
  late PageController _pageController;
  int _currentSlide = 0;
  bool _showingCaloriesLeft = true;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  void _toggleCaloriesView() {
    setState(() {
      _showingCaloriesLeft = !_showingCaloriesLeft;
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  double _getPageHeight() {
    // Return different heights based on current page
    switch (_currentSlide) {
      case 0: // Page 1: Calorie card + Macros
        return 360;
      case 1: // Page 2: Sodium, Fiber, Sugar, Health Score
        return 320;
      case 2: // Page 3: Apple Health, Steps, Water
        return 300;
      default:
        return 360;
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = context.responsive;

    return Column(
      children: [
        // Horizontal PageView with animated dynamic height
        AnimatedContainer(
          duration: Duration(milliseconds: 300),
          curve: Curves.easeInOut,
          height: _getPageHeight(),
          child: PageView(
            controller: _pageController,
            onPageChanged: (index) {
              setState(() {
                _currentSlide = index;
              });
            },
            children: [
              // Page 1: Calorie card + Macro cards
              SingleChildScrollView(
                physics: NeverScrollableScrollPhysics(),
                child: _buildPage1(),
              ),
              // Page 2: Sodium, Fiber, Sugar, Health Score
              SingleChildScrollView(
                physics: NeverScrollableScrollPhysics(),
                child: _buildPage2(),
              ),
              // Page 3: Apple Health, Steps, Water
              SingleChildScrollView(
                physics: NeverScrollableScrollPhysics(),
                child: _buildPage3(),
              ),
            ],
          ),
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

  Widget _buildPage3() {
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
                  child: Row(
                    children: [
                      // Left side: Water info
                      Expanded(
                        flex: 2,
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
                              '${(widget.waterIntake / 8).toStringAsFixed(1)} fl oz (${(widget.waterIntake / 8).toStringAsFixed(0)} cups)',
                              style: TextStyle(
                                fontSize: r.fontSize(14, min: 12, max: 16),
                                fontWeight: FontWeight.w700,
                                color: Theme.of(context)
                                    .textTheme
                                    .bodyLarge
                                    ?.color,
                              ),
                            ),
                            r.heightBox(8, min: 6, max: 10),
                            Row(
                              children: [
                                GestureDetector(
                                  onTap: () => widget.onWaterLog(-8),
                                  child: Icon(Icons.remove_circle_outline,
                                      size: 24, color: Colors.grey),
                                ),
                                Spacer(),
                                GestureDetector(
                                  onTap: () => widget.onWaterLog(8),
                                  child: Icon(Icons.add_circle,
                                      size: 24, color: Colors.blue),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      r.widthBox(16, min: 12, max: 20),
                      // Right side: Water progress circle
                      SizedBox(
                        width: 80,
                        height: 80,
                        child: CustomPaint(
                          painter: CutCircleProgressPainter(
                            progress: (widget.waterIntake / widget.waterGoal)
                                .clamp(0.0, 1.0),
                            color: Color(0xFF64B5F6),
                            backgroundColor:
                                Theme.of(context).brightness == Brightness.dark
                                    ? Colors.grey.withOpacity(0.3)
                                    : Colors.grey.withOpacity(0.2),
                            cutPercentage: 0.25,
                            strokeWidth: 8.0,
                          ),
                          child: Center(
                            child: Text(
                              '${((widget.waterIntake / widget.waterGoal) * 100).toInt()}%',
                              style: TextStyle(
                                fontSize: r.fontSize(16, min: 14, max: 18),
                                fontWeight: FontWeight.w700,
                                color: Theme.of(context)
                                    .textTheme
                                    .bodyLarge
                                    ?.color,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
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
}
