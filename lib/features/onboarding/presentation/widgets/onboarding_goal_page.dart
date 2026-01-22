import 'package:flutter/material.dart';
import 'package:opennutritracker/features/onboarding/domain/entity/user_goal_selection_entity.dart';
import 'package:opennutritracker/generated/l10n.dart';
import 'package:opennutritracker/core/utils/responsive_utils.dart';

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
    final r = context.responsive;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          context.responsive.heightBox(80, min: 76, max: 84),
          Text(
            'What is your goal?',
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
            'This helps us generate a plan for your calorie intake.',
            style: TextStyle(
              fontSize: context.responsive.fontSize(16, min: 12, max: 18),
              color: Colors.grey[600],
              height: 1.5,
            ),
          ),
          context.responsive.heightBox(48, min: 44, max: 52),
          _buildGoalOption(
            UserGoalSelectionEntity.loseWeight,
            S.of(context).goalLoseWeight,
          ),
          context.responsive.heightBox(16, min: 12, max: 18),
          _buildGoalOption(
            UserGoalSelectionEntity.maintainWeight,
            S.of(context).goalMaintainWeight,
          ),
          context.responsive.heightBox(16, min: 12, max: 18),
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
        padding: context.responsive.paddingAll(24, min: 18, max: 27),
        decoration: BoxDecoration(
          color: isSelected ? Color(0xFF1C1C1C) : Colors.transparent,
          borderRadius: BorderRadius.circular(context.responsive.radius(16, min: 14, max: 17)),
          border: Border.all(
            color: Color(0xFF1C1C1C),
            width: 2,
          ),
        ),
        child: Text(
          title,
          style: TextStyle(
            fontSize: context.responsive.fontSize(24, min: 18, max: 27),
            fontWeight: FontWeight.w700,
            color: isSelected ? Colors.white : Color(0xFF1C1C1C),
          ),
        ),
      ),
    );
  }
}
