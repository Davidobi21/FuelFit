import 'package:flutter/material.dart';
import 'dart:math' as math;

/// Custom painter for a circular progress indicator with a cut section at the bottom
/// Used for the calorie display on the home screen
class CutCircleProgressPainter extends CustomPainter {
  final double progress;
  final Color color;
  final Color backgroundColor;
  final double cutPercentage;
  final double strokeWidth;

  CutCircleProgressPainter({
    required this.progress,
    required this.color,
    Color? backgroundColor,
    this.cutPercentage = 0.3, // 30% cut by default
    this.strokeWidth = 8.0,
  }) : backgroundColor = backgroundColor ?? Colors.grey.withOpacity(0.2);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - strokeWidth) / 2;

    // Calculate the sweep angle (360° minus the cut percentage)
    final totalSweepAngle = 2 * math.pi * (1 - cutPercentage);

    // Start angle: position the cut at the bottom center
    // -90° (top) + half of the cut angle to center the gap at bottom
    final startAngle = -math.pi / 2 + (2 * math.pi * cutPercentage / 2);

    // Background arc
    final backgroundPaint = Paint()
      ..color = backgroundColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      totalSweepAngle,
      false,
      backgroundPaint,
    );

    // Progress arc
    if (progress > 0) {
      final progressPaint = Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round;

      final progressSweepAngle = totalSweepAngle * progress.clamp(0.0, 1.0);

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        progressSweepAngle,
        false,
        progressPaint,
      );
    }
  }

  @override
  bool shouldRepaint(CutCircleProgressPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.color != color ||
        oldDelegate.backgroundColor != backgroundColor ||
        oldDelegate.cutPercentage != cutPercentage ||
        oldDelegate.strokeWidth != strokeWidth;
  }
}
