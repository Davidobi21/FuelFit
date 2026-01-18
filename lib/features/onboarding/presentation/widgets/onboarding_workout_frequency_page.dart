import 'package:flutter/material.dart';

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
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 80),
          Text(
            'How many workouts\ndo you do per week?',
            style: TextStyle(
              fontSize: 48,
              fontWeight: FontWeight.w900,
              color: Color(0xFF1C1C1C),
              height: 1.1,
              letterSpacing: -1.0,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'This will be used to calibrate your custom plan.',
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey[600],
              height: 1.5,
            ),
          ),
          const SizedBox(height: 48),
          _buildFrequencyOption(
            WorkoutFrequency.low,
            '0-2',
            'Workouts now and then',
            Icons.circle,
          ),
          const SizedBox(height: 16),
          _buildFrequencyOption(
            WorkoutFrequency.medium,
            '3-5',
            'A few workouts per week',
            Icons.more_horiz,
          ),
          const SizedBox(height: 16),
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
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: isSelected ? Color(0xFF1C1C1C) : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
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
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      color: isSelected ? Colors.white : Color(0xFF1C1C1C),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    description,
                    style: TextStyle(
                      fontSize: 16,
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
