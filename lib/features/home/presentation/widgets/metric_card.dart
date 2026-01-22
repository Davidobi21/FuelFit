import 'package:flutter/material.dart';
import 'package:opennutritracker/core/utils/responsive_utils.dart';

/// A compact metric card for displaying health metrics
/// Used in the horizontally scrollable metrics section
class MetricCard extends StatelessWidget {
  final String emoji;
  final String label;
  final String value;
  final String unit;
  final double? progress; // Optional progress (0.0 to 1.0)
  final Color color;
  final VoidCallback? onTap;

  const MetricCard({
    super.key,
    required this.emoji,
    required this.label,
    required this.value,
    required this.unit,
    this.progress,
    required this.color,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final r = context.responsive;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: r.spacing(130, min: 120, max: 140),
        margin: EdgeInsets.only(right: r.spacing(12, min: 10, max: 14)),
        padding: r.paddingAll(8, min: 6, max: 10),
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
          mainAxisAlignment: MainAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Emoji icon
            Text(
              emoji,
              style: TextStyle(fontSize: r.fontSize(18, min: 16, max: 20)),
            ),

            r.heightBox(4, min: 3, max: 5),

            // Value and unit - wrapped in Expanded to prevent overflow
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        value,
                        style: TextStyle(
                          fontSize: r.fontSize(16, min: 14, max: 18),
                          fontWeight: FontWeight.w900,
                          color: Theme.of(context).textTheme.bodyLarge?.color,
                        ),
                        maxLines: 1,
                      ),
                    ),
                  ),
                  Text(
                    unit,
                    style: TextStyle(
                      fontSize: r.fontSize(8, min: 7, max: 9),
                      color: Theme.of(context)
                          .textTheme
                          .bodyMedium
                          ?.color
                          ?.withOpacity(0.6),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),

            r.heightBox(4, min: 3, max: 5),

            // Label
            Text(
              label,
              style: TextStyle(
                fontSize: r.fontSize(9, min: 8, max: 10),
                fontWeight: FontWeight.w600,
                color: Theme.of(context)
                    .textTheme
                    .bodyMedium
                    ?.color
                    ?.withOpacity(0.8),
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),

            // Progress bar (if provided)
            if (progress != null) ...[
              r.heightBox(4, min: 3, max: 5),
              ClipRRect(
                borderRadius:
                    BorderRadius.circular(r.radius(3, min: 2, max: 4)),
                child: LinearProgressIndicator(
                  value: progress!.clamp(0.0, 1.0),
                  backgroundColor: Colors.grey.withOpacity(0.2),
                  valueColor: AlwaysStoppedAnimation<Color>(color),
                  minHeight: r.spacing(2, min: 1.5, max: 2.5),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
