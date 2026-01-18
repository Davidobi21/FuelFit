import 'package:flutter/material.dart';
import 'dart:math' as math;

class WeightProgressPainter extends CustomPainter {
  final bool isDark;

  WeightProgressPainter({required this.isDark});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.black
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    // Draw grid lines
    final gridPaint = Paint()
      ..color =
          (isDark ? Color(0xFF3A3D3A) : Colors.grey[300]!).withOpacity(0.5)
      ..strokeWidth = 1;

    for (int i = 0; i <= 4; i++) {
      final y = size.height * i / 4;
      canvas.drawLine(
        Offset(0, y),
        Offset(size.width, y),
        gridPaint,
      );
    }

    // Draw weight line (example data)
    final linePaint = Paint()
      ..color = Colors.black
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;

    final path = Path();
    path.moveTo(0, size.height * 0.2);
    path.lineTo(size.width, size.height * 0.8);

    canvas.drawPath(path, linePaint);

    // Draw axis labels
    final textStyle = TextStyle(
      color: isDark ? Color(0xFFB8C1B5) : Colors.grey[600],
      fontSize: 12,
    );

    _drawText(canvas, 'Sun', Offset(0, size.height + 10), textStyle);
    _drawText(
        canvas, 'Mon', Offset(size.width - 30, size.height + 10), textStyle);
  }

  void _drawText(Canvas canvas, String text, Offset offset, TextStyle style) {
    final textPainter = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    textPainter.paint(canvas, offset);
  }

  @override
  bool shouldRepaint(WeightProgressPainter oldDelegate) => false;
}

class DailyCaloriesChartPainter extends CustomPainter {
  final bool isDark;

  DailyCaloriesChartPainter({required this.isDark});

  @override
  void paint(Canvas canvas, Size size) {
    final days = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];
    final barWidth = size.width / (days.length * 2);
    final spacing = barWidth;

    // Sample data (protein, carbs, fats)
    final data = [
      [0.0, 0.0, 0.0], // Sun
      [30.0, 40.0, 0.0], // Mon
      [0.0, 0.0, 0.0], // Tue
      [0.0, 0.0, 0.0], // Wed
      [0.0, 0.0, 0.0], // Thu
      [0.0, 0.0, 0.0], // Fri
      [0.0, 0.0, 0.0], // Sat
    ];

    for (int i = 0; i < days.length; i++) {
      final x = i * (barWidth + spacing) + spacing / 2;
      final proteinHeight = (data[i][0] / 100) * size.height;
      final carbsHeight = (data[i][1] / 100) * size.height;
      final fatsHeight = (data[i][2] / 100) * size.height;

      // Draw stacked bars
      double currentY = size.height;

      // Fats (blue) - bottom
      if (fatsHeight > 0) {
        final fatsPaint = Paint()..color = Colors.blue;
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(x, currentY - fatsHeight, barWidth, fatsHeight),
            Radius.circular(4),
          ),
          fatsPaint,
        );
        currentY -= fatsHeight;
      }

      // Protein (red) - middle
      if (proteinHeight > 0) {
        final proteinPaint = Paint()..color = Colors.red;
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(x, currentY - proteinHeight, barWidth, proteinHeight),
            Radius.circular(4),
          ),
          proteinPaint,
        );
        currentY -= proteinHeight;
      }

      // Carbs (orange) - top
      if (carbsHeight > 0) {
        final carbsPaint = Paint()..color = Colors.orange;
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(x, currentY - carbsHeight, barWidth, carbsHeight),
            Radius.circular(4),
          ),
          carbsPaint,
        );
      }
    }

    // Draw day labels
    final textStyle = TextStyle(
      color: isDark ? Color(0xFFB8C1B5) : Colors.grey[600],
      fontSize: 11,
    );

    for (int i = 0; i < days.length; i++) {
      final x = i * (barWidth + spacing) + spacing / 2 + barWidth / 2 - 10;
      _drawText(canvas, days[i], Offset(x, size.height + 5), textStyle);
    }
  }

  void _drawText(Canvas canvas, String text, Offset offset, TextStyle style) {
    final textPainter = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    textPainter.paint(canvas, offset);
  }

  @override
  bool shouldRepaint(DailyCaloriesChartPainter oldDelegate) => false;
}

class WeeklyEnergyChartPainter extends CustomPainter {
  final bool isDark;

  WeeklyEnergyChartPainter({required this.isDark});

  @override
  void paint(Canvas canvas, Size size) {
    final days = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];
    final barWidth = size.width / (days.length * 2);
    final spacing = barWidth / 2;

    // Sample data (burned, consumed)
    final data = [
      [140.0, 70.0], // Sun
      [80.0, 0.0], // Mon
      [0.0, 0.0], // Tue
      [0.0, 0.0], // Wed
      [0.0, 0.0], // Thu
      [0.0, 0.0], // Fri
      [0.0, 0.0], // Sat
    ];

    // Draw grid lines
    final gridPaint = Paint()
      ..color =
          (isDark ? Color(0xFF3A3D3A) : Colors.grey[300]!).withOpacity(0.5)
      ..strokeWidth = 1;

    for (int i = 0; i <= 3; i++) {
      final y = size.height * i / 3;
      canvas.drawLine(
        Offset(0, y),
        Offset(size.width, y),
        gridPaint,
      );
    }

    final maxValue = 150.0;

    for (int i = 0; i < days.length; i++) {
      final x = i * (barWidth + spacing) + spacing;
      final burnedHeight = (data[i][0] / maxValue) * size.height;
      final consumedHeight = (data[i][1] / maxValue) * size.height;

      // Draw burned bar (orange)
      if (burnedHeight > 0) {
        final burnedPaint = Paint()..color = Color(0xFFFF9500);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(
                x, size.height - burnedHeight, barWidth, burnedHeight),
            Radius.circular(4),
          ),
          burnedPaint,
        );
      }

      // Draw consumed bar (green) next to it
      if (consumedHeight > 0) {
        final consumedPaint = Paint()..color = Color(0xFF34C759);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(
                x, size.height - consumedHeight, barWidth, consumedHeight),
            Radius.circular(4),
          ),
          consumedPaint,
        );
      }
    }

    // Draw day labels
    final textStyle = TextStyle(
      color: isDark ? Color(0xFFB8C1B5) : Colors.grey[600],
      fontSize: 11,
    );

    for (int i = 0; i < days.length; i++) {
      final x = i * (barWidth + spacing) + spacing + barWidth / 2 - 10;
      _drawText(canvas, days[i], Offset(x, size.height + 5), textStyle);
    }

    // Draw value labels
    final valueLabelStyle = TextStyle(
      color: isDark ? Color(0xFFB8C1B5) : Colors.grey[600],
      fontSize: 10,
    );

    _drawText(canvas, '150', Offset(-30, -5), valueLabelStyle);
    _drawText(canvas, '100', Offset(-30, size.height / 3 - 5), valueLabelStyle);
    _drawText(
        canvas, '50', Offset(-25, size.height * 2 / 3 - 5), valueLabelStyle);
  }

  void _drawText(Canvas canvas, String text, Offset offset, TextStyle style) {
    final textPainter = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    textPainter.paint(canvas, offset);
  }

  @override
  bool shouldRepaint(WeeklyEnergyChartPainter oldDelegate) => false;
}
