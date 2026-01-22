import 'package:flutter/material.dart';
import 'package:opennutritracker/features/onboarding/domain/entity/user_gender_selection_entity.dart';
import 'package:opennutritracker/generated/l10n.dart';
import 'package:opennutritracker/core/utils/responsive_utils.dart';

class OnboardingGenderPage extends StatefulWidget {
  final Function(bool active, UserGenderSelectionEntity? gender) setPageContent;

  const OnboardingGenderPage({super.key, required this.setPageContent});

  @override
  State<OnboardingGenderPage> createState() => _OnboardingGenderPageState();
}

class _OnboardingGenderPageState extends State<OnboardingGenderPage> {
  UserGenderSelectionEntity? _selectedGender;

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
            'Choose your Gender',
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
          _buildGenderOption(
            'Male',
            UserGenderSelectionEntity.genderMale,
          ),
          context.responsive.heightBox(16, min: 12, max: 18),
          _buildGenderOption(
            'Female',
            UserGenderSelectionEntity.genderFemale,
          ),
          context.responsive.heightBox(16, min: 12, max: 18),
          _buildGenderOption(
            'Other',
            null,
          ),
        ],
      ),
    );
  }

  Widget _buildGenderOption(String label, UserGenderSelectionEntity? gender) {
    final isSelected = _selectedGender == gender;

    return InkWell(
      onTap: () {
        setState(() {
          _selectedGender = gender;
        });
        widget.setPageContent(true, gender);
      },
      borderRadius: BorderRadius.circular(context.responsive.radius(12, min: 10, max: 13)),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 20),
        decoration: BoxDecoration(
          color: isSelected ? Color(0xFF1C1C1C) : Colors.transparent,
          borderRadius: BorderRadius.circular(context.responsive.radius(12, min: 10, max: 13)),
          border: Border.all(
            color: Colors.black,
            width: 2,
          ),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: context.responsive.fontSize(18, min: 13, max: 20),
            fontWeight: FontWeight.w600,
            color: isSelected ? Colors.white : Color(0xFF1C1C1C),
          ),
        ),
      ),
    );
  }
}
