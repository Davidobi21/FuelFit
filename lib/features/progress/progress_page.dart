import 'package:flutter/material.dart';
import 'dart:math' as math;
import 'package:opennutritracker/features/progress/chart_painters.dart';

class ProgressPage extends StatefulWidget {
  const ProgressPage({super.key});

  @override
  State<ProgressPage> createState() => _ProgressPageState();
}

class _ProgressPageState extends State<ProgressPage> {
  String _selectedWeek = 'This wk';

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor =
        isDark ? Theme.of(context).scaffoldBackgroundColor : Color(0xFFF5F5F5);
    final textColor = isDark ? Color(0xFFE2E3DD) : Colors.black;

    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(16, 16, 16, 120),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Title
              Padding(
                padding: const EdgeInsets.only(left: 8, top: 16, bottom: 24),
                child: Text(
                  'Progress',
                  style: TextStyle(
                    fontSize: 36,
                    fontWeight: FontWeight.w900,
                    color: textColor,
                  ),
                ),
              ),

              // Day Streak and Badges Row
              Row(
                children: [
                  Expanded(child: _buildDayStreakCard()),
                  SizedBox(width: 16),
                  Expanded(child: _buildBadgesCard()),
                ],
              ),

              SizedBox(height: 16),
              _buildCurrentWeightCard(),
              SizedBox(height: 16),
              _buildWeightProgressCard(),
              SizedBox(height: 16),
              _buildWeightChangesCard(),
              SizedBox(height: 16),
              _buildProgressPhotosCard(),
              SizedBox(height: 16),
              _buildDailyAverageCaloriesCard(),
              SizedBox(height: 16),
              _buildWeeklyEnergyCard(),
              SizedBox(height: 16),
              _buildExpenditureChangesCard(),
              SizedBox(height: 16),
              _buildBMICard(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDayStreakCard() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = isDark ? Color(0xFF2A2D2A) : Colors.white;
    final subtitleColor = isDark ? Color(0xFFB8C1B5) : Colors.grey[600]!;

    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        children: [
          Text('🔥', style: TextStyle(fontSize: 48)),
          SizedBox(height: 12),
          Text(
            'Day Streak',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: subtitleColor,
            ),
          ),
          SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: ['S', 'M', 'T', 'W', 'T', 'F', 'S']
                .asMap()
                .entries
                .map((entry) {
              final isChecked = entry.key == 1;
              return Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: isChecked
                      ? Color(0xFFFF9500)
                      : (isDark ? Color(0xFF3A3D3A) : Colors.grey[200]),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: isChecked
                      ? Icon(Icons.check, size: 16, color: Colors.white)
                      : Text(
                          entry.value,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: subtitleColor,
                          ),
                        ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildBadgesCard() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = isDark ? Color(0xFF2A2D2A) : Colors.white;
    final subtitleColor = isDark ? Color(0xFFB8C1B5) : Colors.grey[600]!;

    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: Color(0xFF4A4A5E),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                '5',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          SizedBox(height: 12),
          Text(
            'Badges Earned',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: subtitleColor,
            ),
          ),
          SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildBadge(Colors.blue),
              _buildBadge(Colors.pink),
              _buildBadge(Colors.green),
              _buildBadge(Colors.orange),
              _buildBadge(Colors.cyan),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBadge(Color color) {
    return Container(
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
      ),
    );
  }

  Widget _buildCurrentWeightCard() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = isDark ? Color(0xFF2A2D2A) : Colors.white;
    final textColor = isDark ? Color(0xFFE2E3DD) : Colors.black;
    final subtitleColor = isDark ? Color(0xFFB8C1B5) : Colors.grey[600]!;

    return Container(
      padding: EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Current Weight',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: subtitleColor,
                ),
              ),
              Text(
                'Next weigh-in: 7d',
                style: TextStyle(
                  fontSize: 14,
                  color: subtitleColor,
                ),
              ),
            ],
          ),
          SizedBox(height: 8),
          Text(
            '85 kg',
            style: TextStyle(
              fontSize: 48,
              fontWeight: FontWeight.w900,
              color: textColor,
            ),
          ),
          SizedBox(height: 16),
          Container(
            height: 8,
            decoration: BoxDecoration(
              color: isDark ? Color(0xFF3A3D3A) : Colors.grey[200],
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Start: 85 kg',
                style: TextStyle(fontSize: 14, color: subtitleColor),
              ),
              Text(
                'Goal: 80 kg',
                style: TextStyle(fontSize: 14, color: subtitleColor),
              ),
            ],
          ),
          SizedBox(height: 8),
          Text(
            'At your goal by Mar 31, 2026.',
            style: TextStyle(fontSize: 14, color: subtitleColor),
          ),
        ],
      ),
    );
  }

  Widget _buildWeightProgressCard() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = isDark ? Color(0xFF2A2D2A) : Colors.white;
    final textColor = isDark ? Color(0xFFE2E3DD) : Colors.black;
    final subtitleColor = isDark ? Color(0xFFB8C1B5) : Colors.grey[600]!;

    return Container(
      padding: EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Weight Progress',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                  color: textColor,
                ),
              ),
              Row(
                children: [
                  Icon(Icons.flag_outlined, size: 16, color: subtitleColor),
                  SizedBox(width: 4),
                  Text(
                    '0% of goal',
                    style: TextStyle(fontSize: 14, color: subtitleColor),
                  ),
                ],
              ),
            ],
          ),
          SizedBox(height: 24),
          SizedBox(
            height: 200,
            child: CustomPaint(
              painter: WeightProgressPainter(isDark: isDark),
              size: Size.infinite,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWeightChangesCard() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = isDark ? Color(0xFF2A2D2A) : Colors.white;
    final textColor = isDark ? Color(0xFFE2E3DD) : Colors.black;
    final subtitleColor = isDark ? Color(0xFFB8C1B5) : Colors.grey[600]!;

    final changes = [
      {'period': '3 day', 'value': '0.0 lbs', 'change': 'No change'},
      {'period': '7 day', 'value': '0.0 lbs', 'change': 'No change'},
      {'period': '14 day', 'value': '0.0 lbs', 'change': 'No change'},
      {'period': '30 day', 'value': '0.0 lbs', 'change': 'No change'},
      {'period': '90 day', 'value': '0.0 lbs', 'change': 'No change'},
      {'period': 'All Time', 'value': '0.0 lbs', 'change': 'No change'},
    ];

    return Container(
      padding: EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Weight Changes',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w900,
              color: textColor,
            ),
          ),
          SizedBox(height: 16),
          ...changes.map((change) => Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Row(
                  children: [
                    SizedBox(
                      width: 80,
                      child: Text(
                        change['period']!,
                        style: TextStyle(
                          fontSize: 16,
                          color: subtitleColor,
                        ),
                      ),
                    ),
                    SizedBox(width: 16),
                    Container(
                      width: 40,
                      height: 24,
                      decoration: BoxDecoration(
                        color: Colors.blue.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    SizedBox(width: 16),
                    Expanded(
                      child: Text(
                        change['value']!,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                          color: textColor,
                        ),
                      ),
                    ),
                    Row(
                      children: [
                        Icon(Icons.arrow_forward, size: 16, color: Colors.blue),
                        SizedBox(width: 4),
                        Text(
                          change['change']!,
                          style: TextStyle(
                            fontSize: 14,
                            color: subtitleColor,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              )),
        ],
      ),
    );
  }

  Widget _buildProgressPhotosCard() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = isDark ? Color(0xFF2A2D2A) : Colors.white;
    final textColor = isDark ? Color(0xFFE2E3DD) : Colors.black;
    final subtitleColor = isDark ? Color(0xFFB8C1B5) : Colors.grey[600]!;

    return Container(
      padding: EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Progress Photos',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w900,
              color: textColor,
            ),
          ),
          SizedBox(height: 16),
          Row(
            children: [
              Container(
                width: 80,
                height: 100,
                decoration: BoxDecoration(
                  color: isDark ? Color(0xFF3A3D3A) : Colors.grey[200],
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.person_outline,
                  size: 40,
                  color: subtitleColor,
                ),
              ),
              SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Want to add a photo to\ntrack your progress?',
                      style: TextStyle(
                        fontSize: 16,
                        color: subtitleColor,
                      ),
                    ),
                    SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: () {},
                      icon: Icon(Icons.add, size: 18),
                      label: Text('Upload a Photo'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: textColor,
                        side: BorderSide(
                          color: isDark ? Color(0xFF3A3D3A) : Colors.grey[300]!,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDailyAverageCaloriesCard() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = isDark ? Color(0xFF2A2D2A) : Colors.white;
    final textColor = isDark ? Color(0xFFE2E3DD) : Colors.black;
    final subtitleColor = isDark ? Color(0xFFB8C1B5) : Colors.grey[600]!;

    return Container(
      padding: EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Daily Average Calories',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w900,
              color: textColor,
            ),
          ),
          SizedBox(height: 8),
          Row(
            children: [
              Text(
                '74',
                style: TextStyle(
                  fontSize: 48,
                  fontWeight: FontWeight.w900,
                  color: textColor,
                ),
              ),
              SizedBox(width: 8),
              Text(
                'cals',
                style: TextStyle(
                  fontSize: 20,
                  color: subtitleColor,
                ),
              ),
            ],
          ),
          SizedBox(height: 24),
          SizedBox(
            height: 150,
            child: CustomPaint(
              painter: DailyCaloriesChartPainter(isDark: isDark),
              size: Size.infinite,
            ),
          ),
          SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildLegendItem('🥩 Protein', Colors.red),
              SizedBox(width: 16),
              _buildLegendItem('🌾 Carbs', Colors.orange),
              SizedBox(width: 16),
              _buildLegendItem('🧈 Fats', Colors.blue),
            ],
          ),
          SizedBox(height: 16),
          _buildWeekSelector(),
        ],
      ),
    );
  }

  Widget _buildWeeklyEnergyCard() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = isDark ? Color(0xFF2A2D2A) : Colors.white;
    final textColor = isDark ? Color(0xFFE2E3DD) : Colors.black;
    final subtitleColor = isDark ? Color(0xFFB8C1B5) : Colors.grey[600]!;

    return Container(
      padding: EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Weekly Energy',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w900,
              color: textColor,
            ),
          ),
          SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildEnergyMetric('Burned', '135', 'cal'),
              _buildEnergyMetric('Consumed', '74', 'cal'),
              _buildEnergyMetric('Energy', '-61', 'cal'),
            ],
          ),
          SizedBox(height: 24),
          SizedBox(
            height: 200,
            child: CustomPaint(
              painter: WeeklyEnergyChartPainter(isDark: isDark),
              size: Size.infinite,
            ),
          ),
          SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildLegendItem('🔥 Burned', Color(0xFFFF9500)),
              SizedBox(width: 24),
              _buildLegendItem('🍏 Consumed', Color(0xFF34C759)),
            ],
          ),
          SizedBox(height: 16),
          _buildWeekSelector(),
        ],
      ),
    );
  }

  Widget _buildEnergyMetric(String label, String value, String unit) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Color(0xFFE2E3DD) : Colors.black;
    final subtitleColor = isDark ? Color(0xFFB8C1B5) : Colors.grey[600]!;

    return Column(
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            color: subtitleColor,
          ),
        ),
        SizedBox(height: 4),
        Row(
          children: [
            Text(
              value,
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w900,
                color: textColor,
              ),
            ),
            SizedBox(width: 4),
            Text(
              unit,
              style: TextStyle(
                fontSize: 14,
                color: subtitleColor,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildExpenditureChangesCard() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = isDark ? Color(0xFF2A2D2A) : Colors.white;
    final textColor = isDark ? Color(0xFFE2E3DD) : Colors.black;
    final subtitleColor = isDark ? Color(0xFFB8C1B5) : Colors.grey[600]!;

    final changes = [
      {'period': '3 day', 'value': '45.0 cal', 'change': 'Increase'},
      {'period': '7 day', 'value': '19.3 cal', 'change': 'Increase'},
      {'period': '14 day', 'value': '9.6 cal', 'change': 'Increase'},
      {'period': '30 day', 'value': '4.5 cal', 'change': 'Increase'},
      {'period': '90 day', 'value': '1.5 cal', 'change': 'Increase'},
    ];

    return Container(
      padding: EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Expenditure Changes',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w900,
              color: textColor,
            ),
          ),
          SizedBox(height: 16),
          ...changes.map((change) => Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Row(
                  children: [
                    SizedBox(
                      width: 80,
                      child: Text(
                        change['period']!,
                        style: TextStyle(
                          fontSize: 16,
                          color: subtitleColor,
                        ),
                      ),
                    ),
                    SizedBox(width: 16),
                    Container(
                      width: 40,
                      height: 24,
                      decoration: BoxDecoration(
                        color: Colors.orange.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    SizedBox(width: 16),
                    Expanded(
                      child: Text(
                        change['value']!,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                          color: textColor,
                        ),
                      ),
                    ),
                    Row(
                      children: [
                        Icon(Icons.trending_up, size: 16, color: Colors.orange),
                        SizedBox(width: 4),
                        Text(
                          change['change']!,
                          style: TextStyle(
                            fontSize: 14,
                            color: subtitleColor,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              )),
        ],
      ),
    );
  }

  Widget _buildBMICard() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = isDark ? Color(0xFF2A2D2A) : Colors.white;
    final textColor = isDark ? Color(0xFFE2E3DD) : Colors.black;
    final subtitleColor = isDark ? Color(0xFFB8C1B5) : Colors.grey[600]!;

    return Container(
      padding: EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Your BMI',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                  color: textColor,
                ),
              ),
              Container(
                padding: EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: isDark ? Color(0xFF3A3D3A) : Colors.grey[200],
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.help_outline,
                  size: 20,
                  color: subtitleColor,
                ),
              ),
            ],
          ),
          SizedBox(height: 16),
          Row(
            children: [
              Text(
                '19.4',
                style: TextStyle(
                  fontSize: 48,
                  fontWeight: FontWeight.w900,
                  color: textColor,
                ),
              ),
              SizedBox(width: 16),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Your weight is',
                    style: TextStyle(fontSize: 14, color: subtitleColor),
                  ),
                  Text(
                    'Healthy',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF34C759),
                    ),
                  ),
                ],
              ),
            ],
          ),
          SizedBox(height: 24),
          Container(
            height: 12,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(6),
            ),
            child: Row(
              children: [
                Expanded(
                  flex: 37,
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.blue,
                      borderRadius:
                          BorderRadius.horizontal(left: Radius.circular(6)),
                    ),
                  ),
                ),
                Expanded(
                  flex: 38,
                  child: Container(color: Color(0xFF34C759)),
                ),
                Expanded(
                  flex: 25,
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.orange,
                      borderRadius:
                          BorderRadius.horizontal(right: Radius.circular(6)),
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildBMILabel('● Underweight', '<18.5', Colors.blue),
              _buildBMILabel('● Healthy', '18.5-24.9', Color(0xFF34C759)),
              _buildBMILabel('● Overweight', '25.0-29.9', Colors.orange),
              _buildBMILabel('● Obese', '>30.0', Colors.red),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBMILabel(String label, String range, Color color) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final subtitleColor = isDark ? Color(0xFFB8C1B5) : Colors.grey[600]!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            color: subtitleColor,
          ),
        ),
        Text(
          range,
          style: TextStyle(
            fontSize: 10,
            color: subtitleColor,
          ),
        ),
      ],
    );
  }

  Widget _buildLegendItem(String label, Color color) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final subtitleColor = isDark ? Color(0xFFB8C1B5) : Colors.grey[600]!;

    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        SizedBox(width: 6),
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            color: subtitleColor,
          ),
        ),
      ],
    );
  }

  Widget _buildWeekSelector() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final weeks = ['This wk', 'Last wk', '2 wk ago', '3 wk ago'];

    return Container(
      padding: EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: isDark ? Color(0xFF3A3D3A) : Colors.grey[200],
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: weeks.map((week) {
          final isSelected = week == _selectedWeek;
          return Expanded(
            child: GestureDetector(
              onTap: () {
                setState(() {
                  _selectedWeek = week;
                });
              },
              child: Container(
                padding: EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(
                  color: isSelected
                      ? (isDark ? Color(0xFF1C1C1C) : Colors.white)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Center(
                  child: Text(
                    week,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight:
                          isSelected ? FontWeight.w700 : FontWeight.w500,
                      color: isDark ? Color(0xFFE2E3DD) : Colors.black,
                    ),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
