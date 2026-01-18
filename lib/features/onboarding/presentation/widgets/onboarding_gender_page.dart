import 'package:flutter/material.dart';
import 'package:opennutritracker/features/onboarding/domain/entity/user_gender_selection_entity.dart';
import 'package:opennutritracker/generated/l10n.dart';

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
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 80),
          Text(
            'Choose your Gender',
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
          _buildGenderOption(
            'Male',
            UserGenderSelectionEntity.genderMale,
          ),
          const SizedBox(height: 16),
          _buildGenderOption(
            'Female',
            UserGenderSelectionEntity.genderFemale,
          ),
          const SizedBox(height: 16),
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
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 20),
        decoration: BoxDecoration(
          color: isSelected ? Color(0xFF1C1C1C) : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: Colors.black,
            width: 2,
          ),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: isSelected ? Colors.white : Color(0xFF1C1C1C),
          ),
        ),
      ),
    );
  }
}
