import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

class Haptics {
  static Future<void> light() async {
    await HapticFeedback.lightImpact();
    if (defaultTargetPlatform == TargetPlatform.android) {
      await HapticFeedback.vibrate();
    }
  }

  static Future<void> medium() async {
    await HapticFeedback.mediumImpact();
    if (defaultTargetPlatform == TargetPlatform.android) {
      await HapticFeedback.vibrate();
    }
  }

  static Future<void> heavy() async {
    await HapticFeedback.heavyImpact();
    if (defaultTargetPlatform == TargetPlatform.android) {
      await HapticFeedback.vibrate();
    }
  }

  static Future<void> selection() async {
    await HapticFeedback.selectionClick();
    if (defaultTargetPlatform == TargetPlatform.android) {
      await HapticFeedback.vibrate();
    }
  }
}
