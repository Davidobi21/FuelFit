import 'package:flutter/material.dart';
import 'dart:math' as math;

class OnboardingFinalOverviewPage extends StatefulWidget {
  final String goalStatement;
  final String caloriesGoal;
  final String carbsGoal;
  final String proteinGoal;
  final String fatsGoal;

  const OnboardingFinalOverviewPage({
    super.key,
    required this.goalStatement,
    required this.caloriesGoal,
    required this.carbsGoal,
    required this.proteinGoal,
    required this.fatsGoal,
  });

  @override
  State<OnboardingFinalOverviewPage> createState() =>
      _OnboardingFinalOverviewPageState();
}

class _OnboardingFinalOverviewPageState
    extends State<OnboardingFinalOverviewPage> {
  late String _caloriesGoal;
  late String _carbsGoal;
  late String _proteinGoal;
  late String _fatsGoal;

  @override
  void initState() {
    super.initState();
    _caloriesGoal = widget.caloriesGoal;
    _carbsGoal = widget.carbsGoal;
    _proteinGoal = widget.proteinGoal;
    _fatsGoal = widget.fatsGoal;
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0),
        child: Column(
          children: [
            const SizedBox(height: 60),
            // Checkmark icon
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: Color(0xFF1C1C1C),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.check,
                color: Colors.white,
                size: 40,
              ),
            ),
            const SizedBox(height: 24),
            // Title
            Text(
              'Congratulations\nyour custom plan\nis ready!',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 42,
                fontWeight: FontWeight.w900,
                color: Color(0xFF1C1C1C),
                height: 1.1,
                letterSpacing: -1.0,
              ),
            ),
            const SizedBox(height: 48),
            // Goal section
            Text(
              'You should lose:',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w700,
                color: Color(0xFF1C1C1C),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              widget.goalStatement,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: Color(0xFF1C1C1C),
              ),
            ),
            const SizedBox(height: 48),
            // Daily recommendation header
            Align(
              alignment: Alignment.centerLeft,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Daily recommendation',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF1C1C1C),
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'You can edit this anytime',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            // Macro circles grid
            Row(
              children: [
                Expanded(
                  child: _buildMacroCircle(
                    '🔥',
                    'Calories',
                    _caloriesGoal,
                    Color(0xFF1C1C1C),
                    0.75,
                    () => _editMacro('Calories', _caloriesGoal, ''),
                  ),
                ),
                SizedBox(width: 24),
                Expanded(
                  child: _buildMacroCircle(
                    '🌾',
                    'Carbs',
                    '${_carbsGoal}g',
                    Color(0xFFD4A373),
                    0.65,
                    () => _editMacro('Carbs', _carbsGoal, 'g'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: _buildMacroCircle(
                    '🍖',
                    'Protein',
                    '${_proteinGoal}g',
                    Color(0xFFE57373),
                    0.55,
                    () => _editMacro('Protein', _proteinGoal, 'g'),
                  ),
                ),
                SizedBox(width: 24),
                Expanded(
                  child: _buildMacroCircle(
                    '💧',
                    'Fats',
                    '${_fatsGoal}g',
                    Color(0xFF64B5F6),
                    0.60,
                    () => _editMacro('Fats', _fatsGoal, 'g'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Future<void> _editMacro(
      String label, String currentValue, String unit) async {
    final controller = TextEditingController(text: currentValue);
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Edit $label'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          autofocus: true,
          decoration: InputDecoration(
            labelText: label,
            suffix: Text(unit),
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, controller.text),
            child: Text('Save'),
          ),
        ],
      ),
    );

    if (result != null && result.isNotEmpty) {
      setState(() {
        switch (label) {
          case 'Calories':
            _caloriesGoal = result;
            break;
          case 'Carbs':
            _carbsGoal = result;
            break;
          case 'Protein':
            _proteinGoal = result;
            break;
          case 'Fats':
            _fatsGoal = result;
            break;
        }
      });
    }
  }

  Widget _buildMacroCircle(
    String emoji,
    String label,
    String value,
    Color color,
    double progress,
    VoidCallback onEdit,
  ) {
    return Column(
      children: [
        Row(
          children: [
            Text(emoji, style: TextStyle(fontSize: 20)),
            SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Color(0xFF1C1C1C),
              ),
            ),
          ],
        ),
        SizedBox(height: 16),
        Stack(
          alignment: Alignment.center,
          children: [
            SizedBox(
              width: 120,
              height: 120,
              child: CustomPaint(
                painter: CircularProgressPainter(
                  progress: progress,
                  color: color,
                ),
              ),
            ),
            Text(
              value,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w700,
                color: Color(0xFF1C1C1C),
              ),
            ),
            Positioned(
              right: 8,
              top: 8,
              child: GestureDetector(
                onTap: onEdit,
                child: Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: Colors.grey[200],
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.edit,
                    size: 16,
                    color: Color(0xFF1C1C1C),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class CircularProgressPainter extends CustomPainter {
  final double progress;
  final Color color;

  CircularProgressPainter({
    required this.progress,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    // Background circle
    final backgroundPaint = Paint()
      ..color = Colors.grey[200]!
      ..style = PaintingStyle.stroke
      ..strokeWidth = 12;

    canvas.drawCircle(center, radius - 6, backgroundPaint);

    // Progress arc
    final progressPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 12
      ..strokeCap = StrokeCap.round;

    final sweepAngle = 2 * math.pi * progress;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius - 6),
      -math.pi / 2, // Start from top
      sweepAngle,
      false,
      progressPaint,
    );
  }

  @override
  bool shouldRepaint(CircularProgressPainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.color != color;
  }
}
