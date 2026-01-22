import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:opennutritracker/core/utils/calc/unit_calc.dart';
import 'package:opennutritracker/core/utils/responsive_utils.dart';

class OnboardingHeightWeightPage extends StatefulWidget {
  final Function(bool active, double? selectedHeight, double? selectedWeight,
      bool usesImperialUnits) setButtonContent;

  const OnboardingHeightWeightPage({super.key, required this.setButtonContent});

  @override
  State<OnboardingHeightWeightPage> createState() =>
      _OnboardingHeightWeightPageState();
}

class _OnboardingHeightWeightPageState
    extends State<OnboardingHeightWeightPage> {
  bool _isMetric = false;

  // Imperial units
  int _selectedFeet = 5;
  int _selectedInches = 6;
  int _selectedPounds = 120;

  // Metric units
  int _selectedCm = 170;
  int _selectedKg = 60;

  @override
  void initState() {
    super.initState();
    // Auto-activate since we always have values
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _updateValues();
    });
  }

  void _updateValues() {
    if (_isMetric) {
      widget.setButtonContent(
        true,
        _selectedCm.toDouble(),
        _selectedKg.toDouble(),
        false,
      );
    } else {
      final heightCm =
          UnitCalc.feetToCm(_selectedFeet + (_selectedInches / 12));
      final weightKg = UnitCalc.lbsToKg(_selectedPounds.toDouble());
      widget.setButtonContent(true, heightCm, weightKg, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = context.responsive;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          context.responsive.heightBox(80, min: 76, max: 84),
          Text(
            'Height & weight',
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
          // Height and Weight pickers
          Row(
            children: [
              Expanded(
                child: Column(
                  children: [
                    Text(
                      'Height',
                      style: TextStyle(
                        fontSize: context.responsive.fontSize(18, min: 13, max: 20),
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF1C1C1C),
                      ),
                    ),
                    context.responsive.heightBox(16, min: 12, max: 18),
                    SizedBox(
                      height: 200,
                      child: _isMetric
                          ? _buildCmPicker()
                          : _buildFeetInchesPicker(),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 24),
              Expanded(
                child: Column(
                  children: [
                    Text(
                      'Weight',
                      style: TextStyle(
                        fontSize: context.responsive.fontSize(18, min: 13, max: 20),
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF1C1C1C),
                      ),
                    ),
                    context.responsive.heightBox(16, min: 12, max: 18),
                    SizedBox(
                      height: 200,
                      child:
                          _isMetric ? _buildKgPicker() : _buildPoundsPicker(),
                    ),
                  ],
                ),
              ),
            ],
          ),
          context.responsive.heightBox(32, min: 28, max: 36),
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

  Widget _buildFeetInchesPicker() {
    return Row(
      children: [
        Expanded(
          child: CupertinoPicker(
            itemExtent: 40,
            scrollController:
                FixedExtentScrollController(initialItem: _selectedFeet - 1),
            onSelectedItemChanged: (index) {
              setState(() {
                _selectedFeet = index + 1;
                _updateValues();
              });
            },
            children: List.generate(
              8,
              (index) => Center(
                child: Text(
                  '${index + 1} ft',
                  style: TextStyle(fontSize: context.responsive.fontSize(20, min: 15, max: 23)),
                ),
              ),
            ),
          ),
        ),
        Expanded(
          child: CupertinoPicker(
            itemExtent: 40,
            scrollController:
                FixedExtentScrollController(initialItem: _selectedInches),
            onSelectedItemChanged: (index) {
              setState(() {
                _selectedInches = index;
                _updateValues();
              });
            },
            children: List.generate(
              12,
              (index) => Center(
                child: Text(
                  '$index in',
                  style: TextStyle(fontSize: context.responsive.fontSize(20, min: 15, max: 23)),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCmPicker() {
    return CupertinoPicker(
      itemExtent: 40,
      scrollController:
          FixedExtentScrollController(initialItem: _selectedCm - 100),
      onSelectedItemChanged: (index) {
        setState(() {
          _selectedCm = index + 100;
          _updateValues();
        });
      },
      children: List.generate(
        150,
        (index) => Center(
          child: Text(
            '${index + 100} cm',
            style: TextStyle(fontSize: context.responsive.fontSize(20, min: 15, max: 23)),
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
