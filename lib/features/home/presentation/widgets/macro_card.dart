import 'package:flutter/material.dart';
import 'package:opennutritracker/core/utils/responsive_utils.dart';
import 'package:opennutritracker/features/home/presentation/widgets/animated_number_ticker.dart';

/// A card widget for displaying macro nutrients (Protein, Carbs, Fat)
/// Shows icon, remaining/consumed grams value with toggle, and label
class MacroCard extends StatelessWidget {
  final String emoji;
  final String label;
  final double remaining;
  final double total;
  final Color color;
  final bool showingLeft;
  final VoidCallback onTap;

  const MacroCard({
    super.key,
    required this.emoji,
    required this.label,
    required this.remaining,
    required this.total,
    required this.color,
    required this.showingLeft,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final r = context.responsive;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final consumed = (total - remaining).clamp(0.0, total);
    final displayValue = showingLeft ? remaining : consumed;
    final labelText = showingLeft ? '$label left' : '$label consumed';

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: r.paddingAll(12, min: 10, max: 14),
        decoration: BoxDecoration(
          color: isDark ? Color(0xFF2A2D2A) : Colors.white,
          borderRadius: BorderRadius.circular(r.radius(20, min: 18, max: 22)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(isDark ? 0.2 : 0.06),
              blurRadius: 8,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Animated Value
            FittedBox(
              fit: BoxFit.scaleDown,
              child: AnimatedNumberTicker(
                value: displayValue,
                suffix: 'g',
                duration: Duration(milliseconds: 500),
                style: TextStyle(
                  fontSize: r.fontSize(24, min: 20, max: 28),
                  fontWeight: FontWeight.w900,
                  color: Theme.of(context).textTheme.bodyLarge?.color,
                ),
              ),
            ),
            r.heightBox(4, min: 3, max: 5),
            // Animated Label
            AnimatedSwitcher(
              duration: Duration(milliseconds: 200),
              child: Text(
                labelText,
                key: ValueKey(labelText),
                style: TextStyle(
                  fontSize: r.fontSize(12, min: 10, max: 14),
                  color: Theme.of(context)
                      .textTheme
                      .bodyMedium
                      ?.color
                      ?.withOpacity(0.6),
                ),
              ),
            ),
            r.heightBox(8, min: 6, max: 10),
            // Icon with circular background
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  emoji,
                  style: TextStyle(fontSize: r.fontSize(28, min: 24, max: 32)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
