import 'package:flutter/material.dart';
import 'package:opennutritracker/features/onboarding/domain/entity/user_activity_selection_entity.dart';
import 'package:opennutritracker/generated/l10n.dart';
import 'package:opennutritracker/core/utils/responsive_utils.dart';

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
    final r = context.responsive;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          context.responsive.heightBox(80, min: 76, max: 84),
          Text(
            'How active are you?',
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
          _buildActivityOption(
            UserActivitySelectionEntity.sedentary,
            S.of(context).palSedentaryLabel,
            S.of(context).palSedentaryDescriptionLabel,
          ),
          context.responsive.heightBox(16, min: 12, max: 18),
          _buildActivityOption(
            UserActivitySelectionEntity.lowActive,
            S.of(context).palLowLActiveLabel,
            S.of(context).palLowActiveDescriptionLabel,
          ),
          context.responsive.heightBox(16, min: 12, max: 18),
          _buildActivityOption(
            UserActivitySelectionEntity.active,
            S.of(context).palActiveLabel,
            S.of(context).palActiveDescriptionLabel,
          ),
          context.responsive.heightBox(16, min: 12, max: 18),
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
        padding: context.responsive.paddingAll(20, min: 15, max: 23),
        decoration: BoxDecoration(
          color: isSelected ? Color(0xFF1C1C1C) : Colors.transparent,
          borderRadius: BorderRadius.circular(context.responsive.radius(16, min: 14, max: 17)),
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
                fontSize: context.responsive.fontSize(24, min: 18, max: 27),
                fontWeight: FontWeight.w700,
                color: isSelected ? Colors.white : Color(0xFF1C1C1C),
              ),
            ),
            context.responsive.heightBox(8, min: 6, max: 9),
            Text(
              description,
              style: TextStyle(
                fontSize: context.responsive.fontSize(16, min: 12, max: 18),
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
