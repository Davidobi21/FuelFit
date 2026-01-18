import 'package:flutter/material.dart';
import 'package:opennutritracker/features/onboarding/domain/entity/user_goal_selection_entity.dart';
import 'package:opennutritracker/generated/l10n.dart';

class OnboardingGoalPage extends StatefulWidget {
  final Function(bool active, UserGoalSelectionEntity? selectedGoal)
      setButtonContent;

  const OnboardingGoalPage({super.key, required this.setButtonContent});

  @override
  State<OnboardingGoalPage> createState() => _OnboardingGoalPageState();
}

class _OnboardingGoalPageState extends State<OnboardingGoalPage> {
  UserGoalSelectionEntity? _selectedGoal;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 80),
          Text(
            'What is your goal?',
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
            'This helps us generate a plan for your calorie intake.',
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey[600],
              height: 1.5,
            ),
          ),
          const SizedBox(height: 48),
          _buildGoalOption(
            UserGoalSelectionEntity.loseWeight,
            S.of(context).goalLoseWeight,
          ),
          const SizedBox(height: 16),
          _buildGoalOption(
            UserGoalSelectionEntity.maintainWeight,
            S.of(context).goalMaintainWeight,
          ),
          const SizedBox(height: 16),
          _buildGoalOption(
            UserGoalSelectionEntity.gainWeigh,
            S.of(context).goalGainWeight,
          ),
        ],
      ),
    );
  }

  Widget _buildGoalOption(
    UserGoalSelectionEntity goal,
    String title,
  ) {
    final isSelected = _selectedGoal == goal;

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedGoal = goal;
          widget.setButtonContent(true, goal);
        });
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: isSelected ? Color(0xFF1C1C1C) : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: Color(0xFF1C1C1C),
            width: 2,
          ),
        ),
        child: Text(
          title,
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w700,
            color: isSelected ? Colors.white : Color(0xFF1C1C1C),
          ),
        ),
      ),
    );
  }
}
