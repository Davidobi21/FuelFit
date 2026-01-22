import 'package:flutter/material.dart';
import 'package:opennutritracker/features/add_meal/presentation/add_meal_type.dart';
import 'package:opennutritracker/features/add_meal/presentation/widgets/nigerian_foods_suggestions_widget.dart';
import 'package:opennutritracker/core/utils/responsive_utils.dart';

class DefaultsResultsWidget extends StatelessWidget {
  final DateTime day;
  final AddMealType addMealType;
  final bool usesImperialUnits;

  const DefaultsResultsWidget({
    super.key,
    required this.day,
    required this.addMealType,
    required this.usesImperialUnits,
  });

  @override
  Widget build(BuildContext context) {
    final r = context.responsive;

    return NigerianFoodsSuggestionsWidget(
      day: day,
      addMealType: addMealType,
      usesImperialUnits: usesImperialUnits,
    );
  }
}
