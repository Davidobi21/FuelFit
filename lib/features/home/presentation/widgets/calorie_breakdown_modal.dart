import 'package:flutter/material.dart';
import 'package:opennutritracker/core/utils/responsive_utils.dart';

/// Modal that shows a detailed breakdown of calories
/// Displays consumed, burned, and net calories with visual indicators
class CalorieBreakdownModal extends StatelessWidget {
  final double caloriesConsumed;
  final double caloriesBurned;
  final double dailyGoal;

  const CalorieBreakdownModal({
    super.key,
    required this.caloriesConsumed,
    required this.caloriesBurned,
    required this.dailyGoal,
  });

  double get netCalories => caloriesConsumed - caloriesBurned;
  double get caloriesLeft => dailyGoal - netCalories;
  bool get isOverGoal => netCalories > dailyGoal;
  double get overAmount => isOverGoal ? netCalories - dailyGoal : 0;

  @override
  Widget build(BuildContext context) {
    final r = context.responsive;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? Color(0xFF1C1C1E) : Colors.white,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(r.radius(24, min: 22, max: 26)),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle bar
          Container(
            margin: EdgeInsets.only(top: 12),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey[400],
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          // Header
          Padding(
            padding: r.paddingAll(24, min: 20, max: 27),
            child: Column(
              children: [
                Text(
                  'Calorie Breakdown',
                  style: TextStyle(
                    fontSize: r.fontSize(24, min: 20, max: 27),
                    fontWeight: FontWeight.w900,
                    color: Theme.of(context).textTheme.bodyLarge?.color,
                  ),
                ),
                r.heightBox(8, min: 6, max: 9),
                Text(
                  'Today\'s Summary',
                  style: TextStyle(
                    fontSize: r.fontSize(14, min: 12, max: 16),
                    color: Theme.of(context)
                        .textTheme
                        .bodyMedium
                        ?.color
                        ?.withOpacity(0.6),
                  ),
                ),
              ],
            ),
          ),

          // Breakdown cards
          Padding(
            padding: r.paddingSymmetric(
              horizontal: 24,
              vertical: 0,
              minH: 20,
              maxH: 27,
            ),
            child: Column(
              children: [
                // Consumed
                _buildBreakdownItem(
                  context,
                  icon: '🍽️',
                  label: 'Calories Consumed',
                  value: caloriesConsumed.toInt(),
                  color: Color(0xFF69FF89),
                ),
                r.heightBox(12, min: 10, max: 14),

                // Burned
                _buildBreakdownItem(
                  context,
                  icon: '💪',
                  label: 'Calories Burned',
                  value: caloriesBurned.toInt(),
                  color: Color(0xFFFF9D69),
                ),
                r.heightBox(12, min: 10, max: 14),

                // Net calories
                _buildBreakdownItem(
                  context,
                  icon: '📊',
                  label: 'Net Calories',
                  value: netCalories.toInt(),
                  color: Color(0xFF64B5F6),
                ),
                r.heightBox(16, min: 14, max: 18),

                // Divider
                Divider(
                  color: Colors.grey.withOpacity(0.3),
                  thickness: 1,
                ),
                r.heightBox(16, min: 14, max: 18),

                // Goal status
                _buildGoalStatus(context),
              ],
            ),
          ),

          r.heightBox(32, min: 28, max: 36),
        ],
      ),
    );
  }

  Widget _buildBreakdownItem(
    BuildContext context, {
    required String icon,
    required String label,
    required int value,
    required Color color,
  }) {
    final r = context.responsive;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: r.paddingAll(16, min: 14, max: 18),
      decoration: BoxDecoration(
        color: isDark ? Color(0xFF2A2D2A) : Color(0xFFF5F5F5),
        borderRadius: BorderRadius.circular(r.radius(16, min: 14, max: 18)),
      ),
      child: Row(
        children: [
          // Icon
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              borderRadius:
                  BorderRadius.circular(r.radius(12, min: 10, max: 14)),
            ),
            child: Center(
              child: Text(
                icon,
                style: TextStyle(fontSize: r.fontSize(24, min: 20, max: 27)),
              ),
            ),
          ),
          r.widthBox(16, min: 12, max: 18),

          // Label and value
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: r.fontSize(14, min: 12, max: 16),
                    color: Theme.of(context)
                        .textTheme
                        .bodyMedium
                        ?.color
                        ?.withOpacity(0.7),
                  ),
                ),
                r.heightBox(4, min: 2, max: 5),
                Text(
                  '$value cal',
                  style: TextStyle(
                    fontSize: r.fontSize(20, min: 18, max: 22),
                    fontWeight: FontWeight.w700,
                    color: Theme.of(context).textTheme.bodyLarge?.color,
                  ),
                ),
              ],
            ),
          ),

          // Color indicator
          Container(
            width: 4,
            height: 48,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGoalStatus(BuildContext context) {
    final r = context.responsive;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: r.paddingAll(20, min: 18, max: 22),
      decoration: BoxDecoration(
        color: isOverGoal
            ? (isDark ? Color(0xFF3D2626) : Color(0xFFFFEBEE))
            : (isDark ? Color(0xFF263D26) : Color(0xFFE8F5E9)),
        borderRadius: BorderRadius.circular(r.radius(16, min: 14, max: 18)),
        border: Border.all(
          color: isOverGoal
              ? Color(0xFFFF6B6B).withOpacity(0.3)
              : Color(0xFF69FF89).withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          // Status icon
          Text(
            isOverGoal ? '⚠️' : '✅',
            style: TextStyle(fontSize: r.fontSize(32, min: 28, max: 36)),
          ),
          r.widthBox(16, min: 12, max: 18),

          // Status text
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isOverGoal ? 'Over Daily Goal' : 'Within Daily Goal',
                  style: TextStyle(
                    fontSize: r.fontSize(16, min: 14, max: 18),
                    fontWeight: FontWeight.w700,
                    color: isOverGoal ? Color(0xFFFF6B6B) : Color(0xFF69FF89),
                  ),
                ),
                r.heightBox(4, min: 2, max: 5),
                Text(
                  isOverGoal
                      ? 'You\'re ${overAmount.toInt()} cal over your goal'
                      : 'You have ${caloriesLeft.toInt()} cal remaining',
                  style: TextStyle(
                    fontSize: r.fontSize(13, min: 11, max: 15),
                    color: Theme.of(context)
                        .textTheme
                        .bodyMedium
                        ?.color
                        ?.withOpacity(0.7),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Helper function to show the calorie breakdown modal
void showCalorieBreakdown(
  BuildContext context, {
  required double caloriesConsumed,
  required double caloriesBurned,
  required double dailyGoal,
}) {
  showModalBottomSheet(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    builder: (context) => CalorieBreakdownModal(
      caloriesConsumed: caloriesConsumed,
      caloriesBurned: caloriesBurned,
      dailyGoal: dailyGoal,
    ),
  );
}
