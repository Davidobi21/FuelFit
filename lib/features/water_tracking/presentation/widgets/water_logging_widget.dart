import 'package:flutter/material.dart';
import 'package:opennutritracker/core/utils/responsive_utils.dart';

/// Widget for logging water intake
/// Displays current intake, goal, and provides buttons to add/remove water
class WaterLoggingWidget extends StatelessWidget {
  final double currentIntake; // in fl oz
  final double dailyGoal; // in fl oz
  final Function(double) onLog;

  const WaterLoggingWidget({
    super.key,
    required this.currentIntake,
    required this.dailyGoal,
    required this.onLog,
  });

  double get currentCups => currentIntake / 8.0;
  double get goalCups => dailyGoal / 8.0;
  double get progress =>
      dailyGoal > 0 ? (currentIntake / dailyGoal).clamp(0.0, 1.0) : 0.0;
  bool get goalReached => currentIntake >= dailyGoal;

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

          Padding(
            padding: r.paddingAll(24, min: 20, max: 27),
            child: Column(
              children: [
                // Header
                Text(
                  '💧 Water Intake',
                  style: TextStyle(
                    fontSize: r.fontSize(24, min: 20, max: 27),
                    fontWeight: FontWeight.w900,
                    color: Theme.of(context).textTheme.bodyLarge?.color,
                  ),
                ),
                r.heightBox(8, min: 6, max: 9),
                Text(
                  'Track your daily hydration',
                  style: TextStyle(
                    fontSize: r.fontSize(14, min: 12, max: 16),
                    color: Theme.of(context)
                        .textTheme
                        .bodyMedium
                        ?.color
                        ?.withOpacity(0.6),
                  ),
                ),

                r.heightBox(32, min: 28, max: 36),

                // Current intake display
                Container(
                  padding: r.paddingAll(24, min: 20, max: 27),
                  decoration: BoxDecoration(
                    color: isDark ? Color(0xFF2A2D2A) : Color(0xFFF5F5F5),
                    borderRadius:
                        BorderRadius.circular(r.radius(20, min: 18, max: 22)),
                  ),
                  child: Column(
                    children: [
                      // Progress circle or bar
                      SizedBox(
                        height: 120,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            // Circular progress
                            SizedBox(
                              width: 120,
                              height: 120,
                              child: CircularProgressIndicator(
                                value: progress,
                                strokeWidth: 12,
                                backgroundColor: Colors.grey.withOpacity(0.2),
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  goalReached
                                      ? Color(0xFF69FF89)
                                      : Color(0xFF64B5F6),
                                ),
                              ),
                            ),
                            // Center text
                            Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  '${currentCups.toStringAsFixed(1)}',
                                  style: TextStyle(
                                    fontSize: r.fontSize(32, min: 28, max: 36),
                                    fontWeight: FontWeight.w900,
                                    color: Theme.of(context)
                                        .textTheme
                                        .bodyLarge
                                        ?.color,
                                  ),
                                ),
                                Text(
                                  'cups',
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
                          ],
                        ),
                      ),

                      r.heightBox(16, min: 14, max: 18),

                      // Goal text
                      Text(
                        goalReached
                            ? '🎉 Goal reached!'
                            : 'Goal: ${goalCups.toStringAsFixed(1)} cups',
                        style: TextStyle(
                          fontSize: r.fontSize(16, min: 14, max: 18),
                          fontWeight: FontWeight.w600,
                          color: goalReached
                              ? Color(0xFF69FF89)
                              : Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.color
                                  ?.withOpacity(0.7),
                        ),
                      ),

                      r.heightBox(8, min: 6, max: 9),

                      // Fl oz display
                      Text(
                        '${currentIntake.toInt()} / ${dailyGoal.toInt()} fl oz',
                        style: TextStyle(
                          fontSize: r.fontSize(13, min: 11, max: 15),
                          color: Theme.of(context)
                              .textTheme
                              .bodyMedium
                              ?.color
                              ?.withOpacity(0.5),
                        ),
                      ),
                    ],
                  ),
                ),

                r.heightBox(24, min: 20, max: 27),

                // Quick add buttons
                Text(
                  'Quick Add',
                  style: TextStyle(
                    fontSize: r.fontSize(14, min: 12, max: 16),
                    fontWeight: FontWeight.w600,
                    color: Theme.of(context)
                        .textTheme
                        .bodyMedium
                        ?.color
                        ?.withOpacity(0.7),
                  ),
                ),
                r.heightBox(12, min: 10, max: 14),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildQuickAddButton(context, '1 cup', 8.0),
                    _buildQuickAddButton(context, '2 cups', 16.0),
                    _buildQuickAddButton(context, '3 cups', 24.0),
                  ],
                ),

                r.heightBox(24, min: 20, max: 27),

                // Add/Remove buttons
                Row(
                  children: [
                    // Remove button
                    Expanded(
                      child: _buildActionButton(
                        context,
                        icon: Icons.remove,
                        label: 'Remove',
                        color: Color(0xFFFF6B6B),
                        onTap: () => onLog(-8.0), // Remove 1 cup
                      ),
                    ),
                    SizedBox(width: 16),
                    // Add button
                    Expanded(
                      child: _buildActionButton(
                        context,
                        icon: Icons.add,
                        label: 'Add 1 Cup',
                        color: Color(0xFF64B5F6),
                        onTap: () => onLog(8.0), // Add 1 cup
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          r.heightBox(16, min: 14, max: 18),
        ],
      ),
    );
  }

  Widget _buildQuickAddButton(BuildContext context, String label, double flOz) {
    final r = context.responsive;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTap: () => onLog(flOz),
      child: Container(
        padding: r.paddingSymmetric(
          horizontal: 16,
          vertical: 12,
          minH: 14,
          maxH: 18,
          minV: 10,
          maxV: 14,
        ),
        decoration: BoxDecoration(
          color: isDark ? Color(0xFF2A2D2A) : Color(0xFFF5F5F5),
          borderRadius: BorderRadius.circular(r.radius(12, min: 10, max: 14)),
          border: Border.all(
            color: Color(0xFF64B5F6).withOpacity(0.3),
            width: 1,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: r.fontSize(13, min: 11, max: 15),
            fontWeight: FontWeight.w600,
            color: Color(0xFF64B5F6),
          ),
        ),
      ),
    );
  }

  Widget _buildActionButton(
    BuildContext context, {
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    final r = context.responsive;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: r.paddingSymmetric(
          horizontal: 0,
          vertical: 16,
          minV: 14,
          maxV: 18,
        ),
        decoration: BoxDecoration(
          color: color.withOpacity(0.15),
          borderRadius: BorderRadius.circular(r.radius(16, min: 14, max: 18)),
          border: Border.all(
            color: color.withOpacity(0.3),
            width: 1,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 20),
            SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                fontSize: r.fontSize(14, min: 12, max: 16),
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Helper function to show the water logging widget
void showWaterLoggingSheet(
  BuildContext context, {
  required double currentIntake,
  required double dailyGoal,
  required Function(double) onLog,
}) {
  showModalBottomSheet(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    builder: (context) => WaterLoggingWidget(
      currentIntake: currentIntake,
      dailyGoal: dailyGoal,
      onLog: onLog,
    ),
  );
}
