import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:opennutritracker/core/utils/calc/unit_calc.dart';
import 'package:opennutritracker/features/onboarding/domain/entity/user_goal_selection_entity.dart';
import 'package:opennutritracker/core/utils/responsive_utils.dart';

class OnboardingDesiredWeightPage extends StatefulWidget {
  final UserGoalSelectionEntity goal;
  final double currentWeight;
  final bool isImperial;
  final Function(bool active, double? desiredWeight) setButtonContent;

  const OnboardingDesiredWeightPage({
    super.key,
    required this.goal,
    required this.currentWeight,
    required this.isImperial,
    required this.setButtonContent,
  });

  @override
  State<OnboardingDesiredWeightPage> createState() =>
      _OnboardingDesiredWeightPageState();
}

class _OnboardingDesiredWeightPageState
    extends State<OnboardingDesiredWeightPage> {
  bool _isMetric = false;
  int _selectedPounds = 120;
  int _selectedKg = 60;

  @override
  void initState() {
    super.initState();
    _isMetric = !widget.isImperial;

    // Calculate initial desired weight based on goal
    double targetWeight;
    if (widget.goal == UserGoalSelectionEntity.loseWeight) {
      targetWeight = widget.currentWeight - 10;
    } else if (widget.goal == UserGoalSelectionEntity.gainWeigh) {
      targetWeight = widget.currentWeight + 10;
    } else {
      targetWeight = widget.currentWeight;
    }

    // Initialize values for both unit systems
    if (widget.isImperial) {
      _selectedPounds = targetWeight.clamp(50, 400).toInt();
      _selectedKg = UnitCalc.lbsToKg(_selectedPounds.toDouble()).toInt();
    } else {
      _selectedKg = targetWeight.clamp(30, 180).toInt();
      _selectedPounds = UnitCalc.kgToLbs(_selectedKg.toDouble()).toInt();
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _updateValues();
    });
  }

  void _updateValues() {
    if (_isMetric) {
      widget.setButtonContent(true, _selectedKg.toDouble());
    } else {
      final weightKg = UnitCalc.lbsToKg(_selectedPounds.toDouble());
      widget.setButtonContent(true, weightKg);
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = context.responsive;

    final goalText = widget.goal == UserGoalSelectionEntity.loseWeight
        ? 'Lose weight'
        : 'Gain weight';

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          context.responsive.heightBox(80, min: 76, max: 84),
          Text(
            'What is your\ndesired weight?',
            style: TextStyle(
              fontSize: context.responsive.fontSize(48, min: 36, max: 55),
              fontWeight: FontWeight.w900,
              color: Color(0xFF1C1C1C),
              height: 1.1,
              letterSpacing: -1.0,
            ),
          ),
          context.responsive.heightBox(48, min: 44, max: 52),
          // Toggle between Imperial and Metric
          Center(
            child: Container(
              decoration: BoxDecoration(
                color: Color(0xFF1C1C1C),
                borderRadius: BorderRadius.circular(context.responsive.radius(25, min: 23, max: 27)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildToggleOption('Imperial', !_isMetric),
                  _buildToggleOption('Metric', _isMetric),
                ],
              ),
            ),
          ),
          context.responsive.heightBox(32, min: 28, max: 36),
          Center(
            child: Column(
              children: [
                Text(
                  goalText,
                  style: TextStyle(
                    fontSize: context.responsive.fontSize(18, min: 13, max: 20),
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1C1C1C),
                  ),
                ),
                context.responsive.heightBox(16, min: 12, max: 18),
                SizedBox(
                  height: 200,
                  child: _isMetric ? _buildKgPicker() : _buildPoundsPicker(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildToggleOption(String label, bool isSelected) {
    return GestureDetector(
      onTap: () {
        setState(() {
          _isMetric = label == 'Metric';
          _updateValues();
        });
      },
      child: Container(
        padding: context.responsive.paddingSymmetric(horizontal: 32, vertical: 8, minH: 28, maxH: 36, minV: 6, maxV: 9),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(context.responsive.radius(25, min: 23, max: 27)),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: context.responsive.fontSize(16, min: 12, max: 18),
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
            color: isSelected ? Color(0xFF1C1C1C) : Colors.grey[400],
          ),
        ),
      ),
    );
  }

  Widget _buildPoundsPicker() {
    return CupertinoPicker(
      itemExtent: 40,
      scrollController:
          FixedExtentScrollController(initialItem: _selectedPounds - 50),
      onSelectedItemChanged: (index) {
        setState(() {
          _selectedPounds = index + 50;
          _updateValues();
        });
      },
      children: List.generate(
        350,
        (index) => Center(
          child: Text(
            '${index + 50} lb',
            style: TextStyle(fontSize: context.responsive.fontSize(20, min: 15, max: 23)),
          ),
        ),
      ),
    );
  }

  Widget _buildKgPicker() {
    return CupertinoPicker(
      itemExtent: 40,
      scrollController:
          FixedExtentScrollController(initialItem: _selectedKg - 30),
      onSelectedItemChanged: (index) {
        setState(() {
          _selectedKg = index + 30;
          _updateValues();
        });
      },
      children: List.generate(
        150,
        (index) => Center(
          child: Text(
            '${index + 30} kg',
            style: TextStyle(fontSize: context.responsive.fontSize(20, min: 15, max: 23)),
          ),
        ),
      ),
    );
  }
}
