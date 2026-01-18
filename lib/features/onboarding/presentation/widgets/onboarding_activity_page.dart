import 'package:flutter/material.dart';
import 'package:opennutritracker/features/onboarding/domain/entity/user_activity_selection_entity.dart';
import 'package:opennutritracker/generated/l10n.dart';

class OnboardingActivityPage extends StatefulWidget {
  final Function(bool active, UserActivitySelectionEntity? selectedActivity)
      setButtonContent;

  const OnboardingActivityPage({super.key, required this.setButtonContent});

  @override
  State<OnboardingActivityPage> createState() => _OnboardingActivityPageState();
}

class _OnboardingActivityPageState extends State<OnboardingActivityPage> {
  UserActivitySelectionEntity? _selectedActivity;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 80),
          Text(
            'How active are you?',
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
          _buildActivityOption(
            UserActivitySelectionEntity.sedentary,
            S.of(context).palSedentaryLabel,
            S.of(context).palSedentaryDescriptionLabel,
          ),
          const SizedBox(height: 16),
          _buildActivityOption(
            UserActivitySelectionEntity.lowActive,
            S.of(context).palLowLActiveLabel,
            S.of(context).palLowActiveDescriptionLabel,
          ),
          const SizedBox(height: 16),
          _buildActivityOption(
            UserActivitySelectionEntity.active,
            S.of(context).palActiveLabel,
            S.of(context).palActiveDescriptionLabel,
          ),
          const SizedBox(height: 16),
          _buildActivityOption(
            UserActivitySelectionEntity.veryActive,
            S.of(context).palVeryActiveLabel,
            S.of(context).palVeryActiveDescriptionLabel,
          ),
        ],
      ),
    );
  }

  Widget _buildActivityOption(
    UserActivitySelectionEntity activity,
    String title,
    String description,
  ) {
    final isSelected = _selectedActivity == activity;

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedActivity = activity;
          widget.setButtonContent(true, activity);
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
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w700,
                color: isSelected ? Colors.white : Color(0xFF1C1C1C),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              description,
              style: TextStyle(
                fontSize: 16,
                color: isSelected ? Colors.white70 : Colors.grey[600],
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
