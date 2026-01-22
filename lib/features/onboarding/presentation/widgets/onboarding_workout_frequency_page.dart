import 'package:flutter/material.dart';
import 'package:opennutritracker/core/utils/responsive_utils.dart';

enum WorkoutFrequency {
  low, // 0-2
  medium, // 3-5
  high, // 6+
}

class OnboardingWorkoutFrequencyPage extends StatefulWidget {
  final Function(bool active, WorkoutFrequency? selectedFrequency)
      setPageContent;

  const OnboardingWorkoutFrequencyPage(
      {super.key, required this.setPageContent});

  @override
  State<OnboardingWorkoutFrequencyPage> createState() =>
      _OnboardingWorkoutFrequencyPageState();
}

class _OnboardingWorkoutFrequencyPageState
    extends State<OnboardingWorkoutFrequencyPage> {
  WorkoutFrequency? _selectedFrequency;

  @override
  Widget build(BuildContext context) {
    final r = context.responsive;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          context.responsive.heightBox(80, min: 76, max: 84),
          Text(
            'How many workouts\ndo you do per week?',
            style: TextStyle(
              fontSize: context.responsive.fontSize(48, min: 36, max: 55),
              fontWeight: FontWeight.w900,
              color: Color(0xFF1C1C1C),
              height: 1.1,
              letterSpacing: -1.0,
            ),
          ),
          context.responsive.heightBox(16, min: 12, max: 18),
          Text(
            'This will be used to calibrate your custom plan.',
            style: TextStyle(
              fontSize: context.responsive.fontSize(16, min: 12, max: 18),
              color: Colors.grey[600],
              height: 1.5,
            ),
          ),
          context.responsive.heightBox(48, min: 44, max: 52),
          _buildFrequencyOption(
            WorkoutFrequency.low,
            '0-2',
            'Workouts now and then',
            Icons.circle,
          ),
          context.responsive.heightBox(16, min: 12, max: 18),
          _buildFrequencyOption(
            WorkoutFrequency.medium,
            '3-5',
            'A few workouts per week',
            Icons.more_horiz,
          ),
          context.responsive.heightBox(16, min: 12, max: 18),
          _buildFrequencyOption(
            WorkoutFrequency.high,
            '6+',
            'Dedicated athlete',
            Icons.apps,
          ),
        ],
      ),
    );
  }

  Widget _buildFrequencyOption(
    WorkoutFrequency frequency,
    String range,
    String description,
    IconData icon,
  ) {
    final isSelected = _selectedFrequency == frequency;

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedFrequency = frequency;
          widget.setPageContent(true, frequency);
        });
      },
      child: Container(
        width: double.infinity,
        padding: context.responsive.paddingAll(20, min: 15, max: 23),
        decoration: BoxDecoration(
          color: isSelected ? Color(0xFF1C1C1C) : Colors.transparent,
          borderRadius: BorderRadius.circular(context.responsive.radius(16, min: 14, max: 17)),
          border: Border.all(
            color: Color(0xFF1C1C1C),
            width: 2,
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 32,
              color: isSelected ? Colors.white : Colors.black,
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    range,
                    style: TextStyle(
                      fontSize: context.responsive.fontSize(24, min: 18, max: 27),
                      fontWeight: FontWeight.w700,
                      color: isSelected ? Colors.white : Color(0xFF1C1C1C),
                    ),
                  ),
                  context.responsive.heightBox(4, min: 3, max: 4),
                  Text(
                    description,
                    style: TextStyle(
                      fontSize: context.responsive.fontSize(16, min: 12, max: 18),
                      color: isSelected ? Colors.white70 : Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
