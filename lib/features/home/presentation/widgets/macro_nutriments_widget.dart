import 'package:flutter/material.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';
import 'package:opennutritracker/generated/l10n.dart';
import 'package:opennutritracker/core/utils/responsive_utils.dart';

class MacroNutrientsView extends StatefulWidget {
  final double totalCarbsIntake;
  final double totalFatsIntake;
  final double totalProteinsIntake;
  final double totalCarbsGoal;
  final double totalFatsGoal;
  final double totalProteinsGoal;

  const MacroNutrientsView(
      {super.key,
      required this.totalCarbsIntake,
      required this.totalFatsIntake,
      required this.totalProteinsIntake,
      required this.totalCarbsGoal,
      required this.totalFatsGoal,
      required this.totalProteinsGoal});

  @override
  State<MacroNutrientsView> createState() => _MacroNutrientsViewState();
}

class _MacroNutrientsViewState extends State<MacroNutrientsView> {
  @override
  Widget build(BuildContext context) {
    final r = context.responsive;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        Expanded(
          child: _buildMacroItem(
            context,
            r,
            widget.totalCarbsIntake,
            widget.totalCarbsGoal,
            S.of(context).carbsLabel,
          ),
        ),
        Expanded(
          child: _buildMacroItem(
            context,
            r,
            widget.totalFatsIntake,
            widget.totalFatsGoal,
            S.of(context).fatLabel,
          ),
        ),
        Expanded(
          child: _buildMacroItem(
            context,
            r,
            widget.totalProteinsIntake,
            widget.totalProteinsGoal,
            S.of(context).proteinLabel,
          ),
        ),
      ],
    );
  }

  Widget _buildMacroItem(
    BuildContext context,
    ResponsiveUtils r,
    double intake,
    double goal,
    String label,
  ) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        CircularPercentIndicator(
          radius: r.spacing(15.0, min: 12.0, max: 16.0),
          lineWidth: r.spacing(6.0, min: 5.0, max: 7.0),
          animation: true,
          percent: getGoalPercentage(goal, intake),
          progressColor: Theme.of(context).colorScheme.primary,
          backgroundColor: Theme.of(context).colorScheme.primary.withAlpha(50),
          circularStrokeCap: CircularStrokeCap.round,
        ),
        SizedBox(width: r.spacing(4.0, min: 2.0, max: 6.0)),
        Flexible(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  '${intake.toInt()}/${goal.toInt()} g',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurface,
                        fontSize: r.fontSize(14, min: 11, max: 15),
                      ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurface,
                        fontSize: r.fontSize(12, min: 10, max: 13),
                      ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  double getGoalPercentage(double goal, double supplied) {
    if (supplied <= 0 || goal <= 0) {
      return 0;
    } else if (supplied > goal) {
      return 1;
    } else {
      return supplied / goal;
    }
  }
}
