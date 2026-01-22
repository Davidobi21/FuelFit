import 'package:flutter/material.dart';
import 'dart:async';
import 'package:opennutritracker/core/utils/responsive_utils.dart';

class OnboardingLoadingPage extends StatefulWidget {
  final VoidCallback onComplete;

  const OnboardingLoadingPage({
    super.key,
    required this.onComplete,
  });

  @override
  State<OnboardingLoadingPage> createState() => _OnboardingLoadingPageState();
}

class _OnboardingLoadingPageState extends State<OnboardingLoadingPage> {
  int _progress = 0;
  final List<bool> _completedItems = [false, false, false, false, false];
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _startLoading();
  }

  void _startLoading() {
    _timer = Timer.periodic(Duration(milliseconds: 50), (timer) {
      setState(() {
        if (_progress < 100) {
          _progress++;

          // Mark items as complete based on progress
          if (_progress >= 20 && !_completedItems[0]) _completedItems[0] = true;
          if (_progress >= 40 && !_completedItems[1]) _completedItems[1] = true;
          if (_progress >= 60 && !_completedItems[2]) _completedItems[2] = true;
          if (_progress >= 80 && !_completedItems[3]) _completedItems[3] = true;
          if (_progress >= 100 && !_completedItems[4])
            _completedItems[4] = true;
        } else {
          timer.cancel();
          // Wait a moment then move to next screen
          Future.delayed(Duration(milliseconds: 500), () {
            widget.onComplete();
          });
        }
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final r = context.responsive;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          context.responsive.heightBox(120, min: 116, max: 124),
          Center(
            child: Column(
              children: [
                Text(
                  '$_progress%',
                  style: TextStyle(
                    fontSize: context.responsive.fontSize(72, min: 60, max: 80),
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF1C1C1C),
                  ),
                ),
                context.responsive.heightBox(16, min: 12, max: 18),
                Text(
                  'We\'re setting\neverything up for you',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: context.responsive.fontSize(32, min: 24, max: 36),
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1C1C1C),
                    height: 1.2,
                  ),
                ),
                context.responsive.heightBox(32, min: 28, max: 36),
                // Progress bar
                Container(
                  height: 8,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(context.responsive.radius(4, min: 3, max: 4)),
                  ),
                  child: FractionallySizedBox(
                    alignment: Alignment.centerLeft,
                    widthFactor: _progress / 100,
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Color(0xFFE57373),
                            Color(0xFFBA68C8),
                            Color(0xFF64B5F6),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(context.responsive.radius(4, min: 3, max: 4)),
                      ),
                    ),
                  ),
                ),
                context.responsive.heightBox(24, min: 20, max: 27),
                Text(
                  'Finalizing results...',
                  style: TextStyle(
                    fontSize: context.responsive.fontSize(18, min: 13, max: 20),
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1C1C1C),
                  ),
                ),
              ],
            ),
          ),
          context.responsive.heightBox(64, min: 60, max: 68),
          Text(
            'Daily recommendation for',
            style: TextStyle(
              fontSize: context.responsive.fontSize(22, min: 16, max: 25),
              fontWeight: FontWeight.w700,
              color: Color(0xFF1C1C1C),
            ),
          ),
          context.responsive.heightBox(24, min: 20, max: 27),
          _buildChecklistItem('Calories', _completedItems[0]),
          context.responsive.heightBox(16, min: 12, max: 18),
          _buildChecklistItem('Carbs', _completedItems[1]),
          context.responsive.heightBox(16, min: 12, max: 18),
          _buildChecklistItem('Protein', _completedItems[2]),
          context.responsive.heightBox(16, min: 12, max: 18),
          _buildChecklistItem('Fats', _completedItems[3]),
          context.responsive.heightBox(16, min: 12, max: 18),
          _buildChecklistItem('Health Score', _completedItems[4]),
        ],
      ),
    );
  }

  Widget _buildChecklistItem(String title, bool isCompleted) {
    return Row(
      children: [
        Text(
          '• ',
          style: TextStyle(
            fontSize: context.responsive.fontSize(20, min: 15, max: 23),
            color: Color(0xFF1C1C1C),
          ),
        ),
        Text(
          title,
          style: TextStyle(
            fontSize: context.responsive.fontSize(18, min: 13, max: 20),
            color: Color(0xFF1C1C1C),
          ),
        ),
        Spacer(),
        if (isCompleted)
          Icon(
            Icons.check_circle,
            color: Color(0xFF1C1C1C),
            size: 24,
          ),
      ],
    );
  }
}
