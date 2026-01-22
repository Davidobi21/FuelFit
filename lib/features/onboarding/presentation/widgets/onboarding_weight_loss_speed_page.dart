import 'package:flutter/material.dart';
import 'package:opennutritracker/core/utils/responsive_utils.dart';

class OnboardingWeightLossSpeedPage extends StatefulWidget {
  final double desiredWeightLoss;
  final bool isImperial;
  final bool isGainingWeight;
  final Function(bool active, double lossPerWeek) setButtonContent;

  const OnboardingWeightLossSpeedPage({
    super.key,
    required this.desiredWeightLoss,
    required this.isImperial,
    this.isGainingWeight = false,
    required this.setButtonContent,
  });

  @override
  State<OnboardingWeightLossSpeedPage> createState() =>
      _OnboardingWeightLossSpeedPageState();
}

class _OnboardingWeightLossSpeedPageState
    extends State<OnboardingWeightLossSpeedPage> {
  double _lossPerWeek = 1.0; // Default to recommended 1.0 lbs/week

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      widget.setButtonContent(true, _lossPerWeek);
    });
  }

  String _getSpeedLabel() {
    if (_lossPerWeek <= 0.5) return 'Slow';
    if (_lossPerWeek >= 1.5) return 'Fast';
    return 'Recommended';
  }

  int _getMonthsToGoal() {
    if (_lossPerWeek <= 0) return 12;
    final weeks = widget.desiredWeightLoss / _lossPerWeek;
    return (weeks / 4.0).ceil();
  }

  int _getDailyCalories() {
    // Rough calculation: 500 cal deficit per pound per week
    final baseCalories = 2000;
    final deficit = (_lossPerWeek * 500).toInt();
    return baseCalories - deficit;
  }

  @override
  Widget build(BuildContext context) {
    final r = context.responsive;

    final unit = widget.isImperial ? 'lbs' : 'kg';
    final months = _getMonthsToGoal();
    final calories = _getDailyCalories();
    final titleText = widget.isGainingWeight
        ? 'How fast do you want to gain weight?'
        : 'How fast do you want to lose weight?';
    final speedLabel = widget.isGainingWeight
        ? 'Weight gain speed per week'
        : 'Weight loss speed per week';

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          context.responsive.heightBox(80, min: 76, max: 84),
          Text(
            titleText,
            style: TextStyle(
              fontSize: context.responsive.fontSize(48, min: 36, max: 55),
              fontWeight: FontWeight.w900,
              color: Color(0xFF1C1C1C),
              height: 1.1,
              letterSpacing: -1.0,
            ),
          ),
          context.responsive.heightBox(32, min: 28, max: 36),
          Center(
            child: Column(
              children: [
                Text(
                  speedLabel,
                  style: TextStyle(
                    fontSize: context.responsive.fontSize(18, min: 13, max: 20),
                    color: Colors.grey[600],
                  ),
                ),
                context.responsive.heightBox(16, min: 12, max: 18),
                Text(
                  '${_lossPerWeek.toStringAsFixed(1)} $unit',
                  style: TextStyle(
                    fontSize: context.responsive.fontSize(48, min: 36, max: 55),
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF1C1C1C),
                  ),
                ),
                context.responsive.heightBox(32, min: 28, max: 36),
                // Speed icons
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    Column(
                      children: [
                        Text('🦥', style: TextStyle(fontSize: context.responsive.fontSize(40, min: 30, max: 46))),
                        context.responsive.heightBox(8, min: 6, max: 9),
                        Text(
                          'Slow',
                          style: TextStyle(
                            fontSize: context.responsive.fontSize(16, min: 12, max: 18),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    Column(
                      children: [
                        Text('🐇', style: TextStyle(fontSize: context.responsive.fontSize(40, min: 30, max: 46))),
                        context.responsive.heightBox(8, min: 6, max: 9),
                        Text(
                          'Recommend...',
                          style: TextStyle(
                            fontSize: context.responsive.fontSize(16, min: 12, max: 18),
                            fontWeight: FontWeight.w600,
                            color: Color(0xFFD4A373),
                          ),
                        ),
                      ],
                    ),
                    Column(
                      children: [
                        Text('🐆', style: TextStyle(fontSize: context.responsive.fontSize(40, min: 30, max: 46))),
                        context.responsive.heightBox(8, min: 6, max: 9),
                        Text(
                          'Fast',
                          style: TextStyle(
                            fontSize: context.responsive.fontSize(16, min: 12, max: 18),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                context.responsive.heightBox(16, min: 12, max: 18),
                // Slider
                Slider(
                  value: _lossPerWeek,
                  min: 0.5,
                  max: 2.0,
                  divisions: 15,
                  activeColor: Color(0xFF1C1C1C),
                  inactiveColor: Colors.grey[300],
                  onChanged: (value) {
                    setState(() {
                      _lossPerWeek = value;
                      widget.setButtonContent(true, _lossPerWeek);
                    });
                  },
                ),
                context.responsive.heightBox(32, min: 28, max: 36),
                // Goal timeline info
                Container(
                  padding: context.responsive.paddingAll(20, min: 15, max: 23),
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(context.responsive.radius(16, min: 14, max: 17)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      RichText(
                        text: TextSpan(
                          style: TextStyle(
                            fontSize: context.responsive.fontSize(18, min: 13, max: 20),
                            color: Color(0xFF1C1C1C),
                          ),
                          children: [
                            TextSpan(text: 'You will reach your goal in '),
                            TextSpan(
                              text: '$months months',
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                color: Color(0xFFD4A373),
                              ),
                            ),
                          ],
                        ),
                      ),
                      context.responsive.heightBox(12, min: 9, max: 13),
                      Text(
                        'This is the most balanced pace, motivating and ideal for most users.',
                        style: TextStyle(
                          fontSize: context.responsive.fontSize(14, min: 10, max: 16),
                          color: Colors.grey[600],
                        ),
                      ),
                      context.responsive.heightBox(8, min: 6, max: 9),
                      Text(
                        'Daily calorie goal: ${calories} cal',
                        style: TextStyle(
                          fontSize: context.responsive.fontSize(14, min: 10, max: 16),
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
