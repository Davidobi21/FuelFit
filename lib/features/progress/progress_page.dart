import 'package:flutter/material.dart';
import 'dart:math' as math;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:opennutritracker/core/domain/entity/user_bmi_entity.dart';
import 'package:opennutritracker/core/domain/entity/user_entity.dart';
import 'package:opennutritracker/core/utils/locator.dart';
import 'package:opennutritracker/features/profile/presentation/bloc/profile_bloc.dart';
import 'package:opennutritracker/features/progress/chart_painters.dart';
import 'package:opennutritracker/core/utils/responsive_utils.dart';

class ProgressPage extends StatefulWidget {
  const ProgressPage({super.key});

  @override
  State<ProgressPage> createState() => _ProgressPageState();
}

class _ProgressPageState extends State<ProgressPage> {
  String _selectedWeek = 'This wk';
  late ProfileBloc _profileBloc;

  @override
  void initState() {
    super.initState();
    _profileBloc = locator<ProfileBloc>();
    _profileBloc.add(LoadProfileEvent());
  }

  @override
  Widget build(BuildContext context) {
    final r = context.responsive;

    return BlocBuilder<ProfileBloc, ProfileState>(
      bloc: _profileBloc,
      builder: (context, profileState) {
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
                    fontSize: context.responsive.fontSize(36, min: 27, max: 41),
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

              context.responsive.heightBox(16, min: 12, max: 18),
              _buildCurrentWeightCard(),
              context.responsive.heightBox(16, min: 12, max: 18),
              _buildWeightProgressCard(),
              context.responsive.heightBox(16, min: 12, max: 18),
              _buildWeightChangesCard(),
              context.responsive.heightBox(16, min: 12, max: 18),
              _buildProgressPhotosCard(),
              context.responsive.heightBox(16, min: 12, max: 18),
              _buildDailyAverageCaloriesCard(),
              context.responsive.heightBox(16, min: 12, max: 18),
              _buildWeeklyEnergyCard(),
              context.responsive.heightBox(16, min: 12, max: 18),
              _buildExpenditureChangesCard(),
              context.responsive.heightBox(16, min: 12, max: 18),
              _buildBMICard(profileState),
            ],
          ),
        ),
      ),
    );
      },
    );
  }

  Widget _buildDayStreakCard() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = isDark ? Color(0xFF2A2D2A) : Colors.white;
    final subtitleColor = isDark ? Color(0xFFB8C1B5) : Colors.grey[600]!;

    return Container(
      padding: context.responsive.paddingAll(20, min: 15, max: 23),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(
            context.responsive.radius(24, min: 22, max: 26)),
      ),
      child: Column(
        children: [
          Text('🔥',
              style: TextStyle(
                  fontSize: context.responsive.fontSize(48, min: 36, max: 55))),
          context.responsive.heightBox(12, min: 9, max: 13),
          Text(
            'Day Streak',
            style: TextStyle(
              fontSize: context.responsive.fontSize(16, min: 12, max: 18),
              fontWeight: FontWeight.w700,
              color: subtitleColor,
            ),
          ),
          context.responsive.heightBox(12, min: 9, max: 13),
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
                            fontSize: context.responsive
                                .fontSize(12, min: 9, max: 13),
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
      padding: context.responsive.paddingAll(20, min: 15, max: 23),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(
            context.responsive.radius(24, min: 22, max: 26)),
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
                  fontSize: context.responsive.fontSize(32, min: 24, max: 36),
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          context.responsive.heightBox(12, min: 9, max: 13),
          Text(
            'Badges Earned',
            style: TextStyle(
              fontSize: context.responsive.fontSize(16, min: 12, max: 18),
              fontWeight: FontWeight.w700,
              color: subtitleColor,
            ),
          ),
          context.responsive.heightBox(12, min: 9, max: 13),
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
      padding: context.responsive.paddingAll(24, min: 18, max: 27),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(
            context.responsive.radius(24, min: 22, max: 26)),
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
                  fontSize: context.responsive.fontSize(16, min: 12, max: 18),
                  fontWeight: FontWeight.w600,
                  color: subtitleColor,
                ),
              ),
              Text(
                'Next weigh-in: 7d',
                style: TextStyle(
                  fontSize: context.responsive.fontSize(14, min: 10, max: 16),
                  color: subtitleColor,
                ),
              ),
            ],
          ),
          context.responsive.heightBox(8, min: 6, max: 9),
          Text(
            '85 kg',
            style: TextStyle(
              fontSize: context.responsive.fontSize(48, min: 36, max: 55),
              fontWeight: FontWeight.w900,
              color: textColor,
            ),
          ),
          context.responsive.heightBox(16, min: 12, max: 18),
          Container(
            height: 8,
            decoration: BoxDecoration(
              color: isDark ? Color(0xFF3A3D3A) : Colors.grey[200],
              borderRadius: BorderRadius.circular(
                  context.responsive.radius(4, min: 3, max: 4)),
            ),
          ),
          context.responsive.heightBox(12, min: 9, max: 13),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Start: 85 kg',
                style: TextStyle(
                    fontSize: context.responsive.fontSize(14, min: 10, max: 16),
                    color: subtitleColor),
              ),
              Text(
                'Goal: 80 kg',
                style: TextStyle(
                    fontSize: context.responsive.fontSize(14, min: 10, max: 16),
                    color: subtitleColor),
              ),
            ],
          ),
          context.responsive.heightBox(8, min: 6, max: 9),
          Text(
            'At your goal by Mar 31, 2026.',
            style: TextStyle(
                fontSize: context.responsive.fontSize(14, min: 10, max: 16),
                color: subtitleColor),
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
      padding: context.responsive.paddingAll(24, min: 18, max: 27),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(
            context.responsive.radius(24, min: 22, max: 26)),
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
                  fontSize: context.responsive.fontSize(20, min: 15, max: 23),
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
                    style: TextStyle(
                        fontSize:
                            context.responsive.fontSize(14, min: 10, max: 16),
                        color: subtitleColor),
                  ),
                ],
              ),
            ],
          ),
          context.responsive.heightBox(24, min: 20, max: 27),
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
      padding: context.responsive.paddingAll(24, min: 18, max: 27),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(
            context.responsive.radius(24, min: 22, max: 26)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Weight Changes',
            style: TextStyle(
              fontSize: context.responsive.fontSize(20, min: 15, max: 23),
              fontWeight: FontWeight.w900,
              color: textColor,
            ),
          ),
          context.responsive.heightBox(16, min: 12, max: 18),
          ...changes.map((change) => Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Row(
                  children: [
                    SizedBox(
                      width: 80,
                      child: Text(
                        change['period']!,
                        style: TextStyle(
                          fontSize:
                              context.responsive.fontSize(16, min: 12, max: 18),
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
                        borderRadius: BorderRadius.circular(
                            context.responsive.radius(4, min: 3, max: 4)),
                      ),
                    ),
                    SizedBox(width: 16),
                    Expanded(
                      child: Text(
                        change['value']!,
                        style: TextStyle(
                          fontSize:
                              context.responsive.fontSize(18, min: 13, max: 20),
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
                            fontSize: context.responsive
                                .fontSize(14, min: 10, max: 16),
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
      padding: context.responsive.paddingAll(24, min: 18, max: 27),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(
            context.responsive.radius(24, min: 22, max: 26)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Progress Photos',
            style: TextStyle(
              fontSize: context.responsive.fontSize(20, min: 15, max: 23),
              fontWeight: FontWeight.w900,
              color: textColor,
            ),
          ),
          context.responsive.heightBox(16, min: 12, max: 18),
          Row(
            children: [
              Container(
                width: 80,
                height: 100,
                decoration: BoxDecoration(
                  color: isDark ? Color(0xFF3A3D3A) : Colors.grey[200],
                  borderRadius: BorderRadius.circular(
                      context.responsive.radius(12, min: 10, max: 13)),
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
                        fontSize:
                            context.responsive.fontSize(16, min: 12, max: 18),
                        color: subtitleColor,
                      ),
                    ),
                    context.responsive.heightBox(12, min: 9, max: 13),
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
                          borderRadius: BorderRadius.circular(
                              context.responsive.radius(20, min: 18, max: 22)),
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
      padding: context.responsive.paddingAll(24, min: 18, max: 27),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(
            context.responsive.radius(24, min: 22, max: 26)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Daily Average Calories',
            style: TextStyle(
              fontSize: context.responsive.fontSize(20, min: 15, max: 23),
              fontWeight: FontWeight.w900,
              color: textColor,
            ),
          ),
          context.responsive.heightBox(8, min: 6, max: 9),
          Row(
            children: [
              Text(
                '74',
                style: TextStyle(
                  fontSize: context.responsive.fontSize(48, min: 36, max: 55),
                  fontWeight: FontWeight.w900,
                  color: textColor,
                ),
              ),
              SizedBox(width: 8),
              Text(
                'cals',
                style: TextStyle(
                  fontSize: context.responsive.fontSize(20, min: 15, max: 23),
                  color: subtitleColor,
                ),
              ),
            ],
          ),
          context.responsive.heightBox(24, min: 20, max: 27),
          SizedBox(
            height: 150,
            child: CustomPaint(
              painter: DailyCaloriesChartPainter(isDark: isDark),
              size: Size.infinite,
            ),
          ),
          context.responsive.heightBox(16, min: 12, max: 18),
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
          context.responsive.heightBox(16, min: 12, max: 18),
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
      padding: context.responsive.paddingAll(24, min: 18, max: 27),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(
            context.responsive.radius(24, min: 22, max: 26)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Weekly Energy',
            style: TextStyle(
              fontSize: context.responsive.fontSize(20, min: 15, max: 23),
              fontWeight: FontWeight.w900,
              color: textColor,
            ),
          ),
          context.responsive.heightBox(16, min: 12, max: 18),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildEnergyMetric('Burned', '135', 'cal'),
              _buildEnergyMetric('Consumed', '74', 'cal'),
              _buildEnergyMetric('Energy', '-61', 'cal'),
            ],
          ),
          context.responsive.heightBox(24, min: 20, max: 27),
          SizedBox(
            height: 200,
            child: CustomPaint(
              painter: WeeklyEnergyChartPainter(isDark: isDark),
              size: Size.infinite,
            ),
          ),
          context.responsive.heightBox(16, min: 12, max: 18),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildLegendItem('🔥 Burned', Color(0xFFFF9500)),
              SizedBox(width: 24),
              _buildLegendItem('🍏 Consumed', Color(0xFF34C759)),
            ],
          ),
          context.responsive.heightBox(16, min: 12, max: 18),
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
            fontSize: context.responsive.fontSize(14, min: 10, max: 16),
            color: subtitleColor,
          ),
        ),
        context.responsive.heightBox(4, min: 3, max: 4),
        Row(
          children: [
            Text(
              value,
              style: TextStyle(
                fontSize: context.responsive.fontSize(28, min: 21, max: 32),
                fontWeight: FontWeight.w900,
                color: textColor,
              ),
            ),
            SizedBox(width: 4),
            Text(
              unit,
              style: TextStyle(
                fontSize: context.responsive.fontSize(14, min: 10, max: 16),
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
      padding: context.responsive.paddingAll(24, min: 18, max: 27),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(
            context.responsive.radius(24, min: 22, max: 26)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Expenditure Changes',
            style: TextStyle(
              fontSize: context.responsive.fontSize(20, min: 15, max: 23),
              fontWeight: FontWeight.w900,
              color: textColor,
            ),
          ),
          context.responsive.heightBox(16, min: 12, max: 18),
          ...changes.map((change) => Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Row(
                  children: [
                    SizedBox(
                      width: 80,
                      child: Text(
                        change['period']!,
                        style: TextStyle(
                          fontSize:
                              context.responsive.fontSize(16, min: 12, max: 18),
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
                        borderRadius: BorderRadius.circular(
                            context.responsive.radius(4, min: 3, max: 4)),
                      ),
                    ),
                    SizedBox(width: 16),
                    Expanded(
                      child: Text(
                        change['value']!,
                        style: TextStyle(
                          fontSize:
                              context.responsive.fontSize(18, min: 13, max: 20),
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
                            fontSize: context.responsive
                                .fontSize(14, min: 10, max: 16),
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

  Widget _buildBMICard(ProfileState profileState) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = isDark ? Color(0xFF2A2D2A) : Colors.white;
    final textColor = isDark ? Color(0xFFE2E3DD) : Colors.black;
    final subtitleColor = isDark ? Color(0xFFB8C1B5) : Colors.grey[600]!;

    return Container(
      padding: context.responsive.paddingAll(24, min: 18, max: 27),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(
            context.responsive.radius(24, min: 22, max: 26)),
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
                  fontSize: context.responsive.fontSize(20, min: 15, max: 23),
                  fontWeight: FontWeight.w900,
                  color: textColor,
                ),
              ),
              Container(
                padding: context.responsive.paddingAll(8, min: 6, max: 9),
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
          context.responsive.heightBox(16, min: 12, max: 18),
          Row(
            children: [
              Text(
                profileState is ProfileLoadedState
                    ? profileState.userBMI.bmiValue.toStringAsFixed(1)
                    : '19.4',
                style: TextStyle(
                  fontSize: context.responsive.fontSize(48, min: 36, max: 55),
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
                    style: TextStyle(
                        fontSize:
                            context.responsive.fontSize(14, min: 10, max: 16),
                        color: subtitleColor),
                  ),
                  Text(
                    profileState is ProfileLoadedState
                        ? profileState.userBMI.nutritionalStatus.getName(context)
                        : 'Healthy',
                    style: TextStyle(
                      fontSize:
                          context.responsive.fontSize(18, min: 13, max: 20),
                      fontWeight: FontWeight.w700,
                      color: profileState is ProfileLoadedState
                          ? _getBMIStatusColor(profileState.userBMI.nutritionalStatus)
                          : Color(0xFF34C759),
                    ),
                  ),
                ],
              ),
            ],
          ),
          context.responsive.heightBox(24, min: 20, max: 27),
          Container(
            height: 12,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(
                  context.responsive.radius(6, min: 5, max: 6)),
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
          context.responsive.heightBox(12, min: 9, max: 13),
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
            fontSize: context.responsive.fontSize(11, min: 8, max: 12),
            color: subtitleColor,
          ),
        ),
        Text(
          range,
          style: TextStyle(
            fontSize: context.responsive.fontSize(10, min: 7, max: 11),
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
            fontSize: context.responsive.fontSize(13, min: 9, max: 14),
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
      padding: context.responsive.paddingAll(4, min: 3, max: 4),
      decoration: BoxDecoration(
        color: isDark ? Color(0xFF3A3D3A) : Colors.grey[200],
        borderRadius: BorderRadius.circular(
            context.responsive.radius(20, min: 18, max: 22)),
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
                  borderRadius: BorderRadius.circular(
                      context.responsive.radius(16, min: 14, max: 17)),
                ),
                child: Center(
                  child: Text(
                    week,
                    style: TextStyle(
                      fontSize:
                          context.responsive.fontSize(13, min: 9, max: 14),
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

  Color _getBMIStatusColor(UserNutritionalStatus status) {
    switch (status) {
      case UserNutritionalStatus.underWeight:
        return Colors.blue;
      case UserNutritionalStatus.normalWeight:
        return Color(0xFF34C759);
      case UserNutritionalStatus.preObesity:
        return Colors.orange;
      case UserNutritionalStatus.obesityClassI:
        return Colors.red;
      case UserNutritionalStatus.obesityClassII:
        return Colors.red;
      case UserNutritionalStatus.obesityClassIII:
        return Colors.red;
    }
  }
}
