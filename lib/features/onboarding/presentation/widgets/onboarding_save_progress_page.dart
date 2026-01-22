import 'package:flutter/material.dart';
import 'package:opennutritracker/core/utils/responsive_utils.dart';

class OnboardingSaveProgressPage extends StatelessWidget {
  final VoidCallback? onAppleSignIn;
  final VoidCallback? onGoogleSignIn;
  final VoidCallback? onEmailSignUp;
  final VoidCallback onSkip;

  const OnboardingSaveProgressPage({
    super.key,
    this.onAppleSignIn,
    this.onGoogleSignIn,
    this.onEmailSignUp,
    required this.onSkip,
  });

  @override
  Widget build(BuildContext context) {
    final r = context.responsive;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          context.responsive.heightBox(40, min: 36, max: 44),
          // Skip button
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: onSkip,
              child: Text(
                'Skip',
                style: TextStyle(
                  fontSize: context.responsive.fontSize(16, min: 12, max: 18),
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF1C1C1C),
                ),
              ),
            ),
          ),
          context.responsive.heightBox(40, min: 36, max: 44),
          Text(
            'Save your progress',
            style: TextStyle(
              fontSize: context.responsive.fontSize(48, min: 36, max: 55),
              fontWeight: FontWeight.w900,
              color: Color(0xFF1C1C1C),
              height: 1.1,
              letterSpacing: -1.0,
            ),
          ),
          context.responsive.heightBox(160, min: 156, max: 164),
          // Sign up with Email button
          SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton(
              onPressed: onEmailSignUp ?? () {},
              style: ElevatedButton.styleFrom(
                backgroundColor: Color(0xFF4CAF50),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(context.responsive.radius(28, min: 26, max: 30)),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.email_outlined, size: 24),
                  SizedBox(width: 12),
                  Text(
                    'Sign up with Email',
                    style: TextStyle(
                      fontSize: context.responsive.fontSize(18, min: 13, max: 20),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
          context.responsive.heightBox(16, min: 12, max: 18),
          // Sign in with Apple button
          SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton(
              onPressed: onAppleSignIn ?? () {},
              style: ElevatedButton.styleFrom(
                backgroundColor: Color(0xFF1C1C1C),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(context.responsive.radius(28, min: 26, max: 30)),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.apple, size: 24),
                  SizedBox(width: 12),
                  Text(
                    'Sign in with Apple',
                    style: TextStyle(
                      fontSize: context.responsive.fontSize(18, min: 13, max: 20),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
          context.responsive.heightBox(16, min: 12, max: 18),
          // Sign in with Google button
          SizedBox(
            width: double.infinity,
            height: 56,
            child: OutlinedButton(
              onPressed: onGoogleSignIn ?? () {},
              style: OutlinedButton.styleFrom(
                foregroundColor: Color(0xFF1C1C1C),
                side: BorderSide(color: Colors.grey[300]!),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(context.responsive.radius(28, min: 26, max: 30)),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Google logo placeholder (you'd want to use an actual logo)
                  Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white,
                    ),
                    child: Center(
                      child: Text(
                        'G',
                        style: TextStyle(
                          fontSize: context.responsive.fontSize(16, min: 12, max: 18),
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF4285F4),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 12),
                  Text(
                    'Sign in with Google',
                    style: TextStyle(
                      fontSize: context.responsive.fontSize(18, min: 13, max: 20),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
          context.responsive.heightBox(80, min: 76, max: 84),
        ],
      ),
    );
  }
}
