import 'package:flutter/material.dart';
import 'package:opennutritracker/core/utils/responsive_utils.dart';

const String fontFamily = 'Poppins';

/// Generate responsive text theme based on screen size
TextTheme getResponsiveTextTheme(BuildContext context) {
  final r = ResponsiveUtils(context);

  return TextTheme(
    // Display styles - for very large text
    displayLarge: TextStyle(
      fontFamily: fontFamily,
      fontSize: r.fontSize(72, min: 48, max: 80),
      fontWeight: FontWeight.w900,
      letterSpacing: -1.5,
    ),
    displayMedium: TextStyle(
      fontFamily: fontFamily,
      fontSize: r.fontSize(48, min: 36, max: 56),
      fontWeight: FontWeight.w900,
      letterSpacing: -0.5,
    ),
    displaySmall: TextStyle(
      fontFamily: fontFamily,
      fontSize: r.fontSize(36, min: 28, max: 42),
      fontWeight: FontWeight.w800,
    ),

    // Headline styles - for section headers
    headlineLarge: TextStyle(
      fontFamily: fontFamily,
      fontSize: r.fontSize(32, min: 24, max: 36),
      fontWeight: FontWeight.w800,
      letterSpacing: 0.25,
    ),
    headlineMedium: TextStyle(
      fontFamily: fontFamily,
      fontSize: r.fontSize(28, min: 22, max: 32),
      fontWeight: FontWeight.w700,
    ),
    headlineSmall: TextStyle(
      fontFamily: fontFamily,
      fontSize: r.fontSize(24, min: 20, max: 28),
      fontWeight: FontWeight.w700,
    ),

    // Title styles - for card titles and important text
    titleLarge: TextStyle(
      fontFamily: fontFamily,
      fontSize: r.fontSize(20, min: 18, max: 22),
      fontWeight: FontWeight.w700,
      letterSpacing: 0.15,
    ),
    titleMedium: TextStyle(
      fontFamily: fontFamily,
      fontSize: r.fontSize(18, min: 16, max: 20),
      fontWeight: FontWeight.w600,
      letterSpacing: 0.15,
    ),
    titleSmall: TextStyle(
      fontFamily: fontFamily,
      fontSize: r.fontSize(16, min: 14, max: 18),
      fontWeight: FontWeight.w600,
      letterSpacing: 0.1,
    ),

    // Body styles - for regular text
    bodyLarge: TextStyle(
      fontFamily: fontFamily,
      fontSize: r.fontSize(16, min: 14, max: 18),
      fontWeight: FontWeight.w400,
      letterSpacing: 0.5,
    ),
    bodyMedium: TextStyle(
      fontFamily: fontFamily,
      fontSize: r.fontSize(14, min: 12, max: 16),
      fontWeight: FontWeight.w400,
      letterSpacing: 0.25,
    ),
    bodySmall: TextStyle(
      fontFamily: fontFamily,
      fontSize: r.fontSize(12, min: 11, max: 14),
      fontWeight: FontWeight.w400,
      letterSpacing: 0.4,
    ),

    // Label styles - for buttons and labels
    labelLarge: TextStyle(
      fontFamily: fontFamily,
      fontSize: r.fontSize(14, min: 12, max: 16),
      fontWeight: FontWeight.w600,
      letterSpacing: 1.25,
    ),
    labelMedium: TextStyle(
      fontFamily: fontFamily,
      fontSize: r.fontSize(12, min: 11, max: 14),
      fontWeight: FontWeight.w500,
      letterSpacing: 0.5,
    ),
    labelSmall: TextStyle(
      fontFamily: fontFamily,
      fontSize: r.fontSize(11, min: 10, max: 12),
      fontWeight: FontWeight.w500,
      letterSpacing: 1.5,
    ),
  );
}

/// Get responsive button theme
ButtonThemeData getResponsiveButtonTheme(BuildContext context) {
  final r = ResponsiveUtils(context);

  return ButtonThemeData(
    height: r.spacing(56, min: 48, max: 60),
    minWidth: r.spacing(88, min: 80, max: 96),
    padding:
        r.paddingSymmetric(horizontal: 16, vertical: 12, minH: 12, maxH: 20),
  );
}

/// Get responsive input decoration theme
InputDecorationTheme getResponsiveInputDecorationTheme(BuildContext context) {
  final r = ResponsiveUtils(context);

  return InputDecorationTheme(
    contentPadding:
        r.paddingSymmetric(horizontal: 16, vertical: 16, minH: 12, maxH: 20),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(r.radius(12, min: 10, max: 14)),
    ),
  );
}
