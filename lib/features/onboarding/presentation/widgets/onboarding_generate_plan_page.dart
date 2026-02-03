import 'package:flutter/material.dart';
import 'package:opennutritracker/core/utils/responsive_utils.dart';

class OnboardingGeneratePlanPage extends StatelessWidget {
  final VoidCallback onContinue;

  const OnboardingGeneratePlanPage({
    super.key,
    required this.onContinue,
  });

  @override
  Widget build(BuildContext context) {
    final r = context.responsive;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Illustration
          Image.asset(
            'assets/gen2.png',
            width: 300,
            height: 300,
            fit: BoxFit.fill,
          ),
          context.responsive.heightBox(48, min: 44, max: 52),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.check_circle,
                color: Color(0xFFD4A373),
                size: 32,
              ),
              SizedBox(width: 12),
              Text(
                'All done!',
                style: TextStyle(
                  fontSize: context.responsive.fontSize(24, min: 18, max: 27),
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF1C1C1C),
                ),
              ),
            ],
          ),
          context.responsive.heightBox(24, min: 20, max: 27),
          Text(
            'Time to generate\nyour custom plan!',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: context.responsive.fontSize(42, min: 31, max: 48),
              fontWeight: FontWeight.w900,
              color: Color(0xFF1C1C1C),
              height: 1.1,
              letterSpacing: -1.0,
            ),
          ),
        ],
      ),
    );
  }
}
