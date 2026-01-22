import 'package:flutter/material.dart';
import 'dart:math' as math;

/// Responsive sizing utility that scales based on screen size
/// while respecting accessibility settings and clamping extremes.
class ResponsiveUtils {
  final BuildContext context;

  ResponsiveUtils(this.context);

  /// Get screen width
  double get screenWidth => MediaQuery.of(context).size.width;

  /// Get screen height
  double get screenHeight => MediaQuery.of(context).size.height;

  /// Get text scale factor (accessibility)
  double get textScaleFactor => MediaQuery.of(context).textScaleFactor;

  /// Base width for scaling calculations (iPhone 11 Pro width)
  static const double _baseWidth = 375.0;

  /// Base height for scaling calculations
  static const double _baseHeight = 812.0;

  /// Get width scale factor
  double get widthScale => screenWidth / _baseWidth;

  /// Get height scale factor
  double get heightScale => screenHeight / _baseHeight;

  /// Get average scale factor (balanced between width and height)
  double get scale => (widthScale + heightScale) / 2;

  /// Scale font size with min/max clamps
  /// Respects textScaleFactor but clamps to prevent extreme sizes
  double fontSize(double size, {double? min, double? max}) {
    // Apply screen scaling
    double scaled = size * math.min(widthScale, 1.2);

    // Apply text scale factor (accessibility) but clamp it
    double accessibilityScale = math.min(textScaleFactor, 1.3);
    scaled *= accessibilityScale;

    // Apply min/max clamps
    if (min != null) scaled = math.max(scaled, min);
    if (max != null) scaled = math.min(scaled, max);

    return scaled;
  }

  /// Scale spacing/padding with min/max clamps
  double spacing(double size, {double? min, double? max}) {
    double scaled = size * math.min(scale, 1.15);

    if (min != null) scaled = math.max(scaled, min);
    if (max != null) scaled = math.min(scaled, max);

    return scaled;
  }

  /// Scale radius with min/max clamps
  double radius(double size, {double? min, double? max}) {
    double scaled = size * math.min(scale, 1.1);

    if (min != null) scaled = math.max(scaled, min);
    if (max != null) scaled = math.min(scaled, max);

    return scaled;
  }

  /// Scale icon size with min/max clamps
  double iconSize(double size, {double? min, double? max}) {
    double scaled = size * math.min(scale, 1.15);

    if (min != null) scaled = math.max(scaled, min);
    if (max != null) scaled = math.min(scaled, max);

    return scaled;
  }

  /// Responsive EdgeInsets.all
  EdgeInsets paddingAll(double value, {double? min, double? max}) {
    return EdgeInsets.all(spacing(value, min: min, max: max));
  }

  /// Responsive EdgeInsets.symmetric
  EdgeInsets paddingSymmetric({
    double horizontal = 0,
    double vertical = 0,
    double? minH,
    double? maxH,
    double? minV,
    double? maxV,
  }) {
    return EdgeInsets.symmetric(
      horizontal: spacing(horizontal, min: minH, max: maxH),
      vertical: spacing(vertical, min: minV, max: maxV),
    );
  }

  /// Responsive EdgeInsets.only
  EdgeInsets paddingOnly({
    double left = 0,
    double top = 0,
    double right = 0,
    double bottom = 0,
    double? min,
    double? max,
  }) {
    return EdgeInsets.only(
      left: spacing(left, min: min, max: max),
      top: spacing(top, min: min, max: max),
      right: spacing(right, min: min, max: max),
      bottom: spacing(bottom, min: min, max: max),
    );
  }

  /// Responsive EdgeInsets.fromLTRB
  EdgeInsets paddingLTRB(
    double left,
    double top,
    double right,
    double bottom, {
    double? min,
    double? max,
  }) {
    return EdgeInsets.fromLTRB(
      spacing(left, min: min, max: max),
      spacing(top, min: min, max: max),
      spacing(right, min: min, max: max),
      spacing(bottom, min: min, max: max),
    );
  }

  /// Responsive SizedBox height
  SizedBox heightBox(double height, {double? min, double? max}) {
    return SizedBox(height: spacing(height, min: min, max: max));
  }

  /// Responsive SizedBox width
  SizedBox widthBox(double width, {double? min, double? max}) {
    return SizedBox(width: spacing(width, min: min, max: max));
  }

  /// Check if screen is small (width < 360)
  bool get isSmallScreen => screenWidth < 360;

  /// Check if screen is medium (360 <= width < 400)
  bool get isMediumScreen => screenWidth >= 360 && screenWidth < 400;

  /// Check if screen is large (width >= 400)
  bool get isLargeScreen => screenWidth >= 400;

  /// Check if screen is very small (width < 340)
  bool get isVerySmallScreen => screenWidth < 340;
}

/// Extension to easily access ResponsiveUtils from BuildContext
extension ResponsiveExtension on BuildContext {
  ResponsiveUtils get responsive => ResponsiveUtils(this);
}

/// Predefined responsive text styles
class ResponsiveTextStyles {
  final ResponsiveUtils r;

  ResponsiveTextStyles(this.r);

  /// Display large (72px base)
  TextStyle get displayLarge => TextStyle(
        fontSize: r.fontSize(72, min: 48, max: 80),
        fontWeight: FontWeight.w900,
      );

  /// Display medium (48px base)
  TextStyle get displayMedium => TextStyle(
        fontSize: r.fontSize(48, min: 36, max: 56),
        fontWeight: FontWeight.w900,
      );

  /// Display small (36px base)
  TextStyle get displaySmall => TextStyle(
        fontSize: r.fontSize(36, min: 28, max: 42),
        fontWeight: FontWeight.w900,
      );

  /// Headline large (32px base)
  TextStyle get headlineLarge => TextStyle(
        fontSize: r.fontSize(32, min: 24, max: 36),
        fontWeight: FontWeight.w800,
      );

  /// Headline medium (28px base)
  TextStyle get headlineMedium => TextStyle(
        fontSize: r.fontSize(28, min: 22, max: 32),
        fontWeight: FontWeight.w700,
      );

  /// Headline small (24px base)
  TextStyle get headlineSmall => TextStyle(
        fontSize: r.fontSize(24, min: 20, max: 28),
        fontWeight: FontWeight.w700,
      );

  /// Title large (20px base)
  TextStyle get titleLarge => TextStyle(
        fontSize: r.fontSize(20, min: 18, max: 22),
        fontWeight: FontWeight.w700,
      );

  /// Title medium (18px base)
  TextStyle get titleMedium => TextStyle(
        fontSize: r.fontSize(18, min: 16, max: 20),
        fontWeight: FontWeight.w600,
      );

  /// Title small (16px base)
  TextStyle get titleSmall => TextStyle(
        fontSize: r.fontSize(16, min: 14, max: 18),
        fontWeight: FontWeight.w600,
      );

  /// Body large (16px base)
  TextStyle get bodyLarge => TextStyle(
        fontSize: r.fontSize(16, min: 14, max: 18),
        fontWeight: FontWeight.w400,
      );

  /// Body medium (14px base)
  TextStyle get bodyMedium => TextStyle(
        fontSize: r.fontSize(14, min: 12, max: 16),
        fontWeight: FontWeight.w400,
      );

  /// Body small (12px base)
  TextStyle get bodySmall => TextStyle(
        fontSize: r.fontSize(12, min: 11, max: 14),
        fontWeight: FontWeight.w400,
      );

  /// Label large (14px base)
  TextStyle get labelLarge => TextStyle(
        fontSize: r.fontSize(14, min: 12, max: 16),
        fontWeight: FontWeight.w600,
      );

  /// Label medium (12px base)
  TextStyle get labelMedium => TextStyle(
        fontSize: r.fontSize(12, min: 11, max: 14),
        fontWeight: FontWeight.w500,
      );

  /// Label small (11px base)
  TextStyle get labelSmall => TextStyle(
        fontSize: r.fontSize(11, min: 10, max: 12),
        fontWeight: FontWeight.w500,
      );
}

/// Extension to easily access ResponsiveTextStyles
extension ResponsiveTextStylesExtension on ResponsiveUtils {
  ResponsiveTextStyles get textStyles => ResponsiveTextStyles(this);
}
