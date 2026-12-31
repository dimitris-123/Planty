import 'package:flutter/services.dart';

abstract final class FeedbackService {
  static Future<void> watered() async {
    try {
      await Future.wait([
        HapticFeedback.lightImpact(),
        SystemSound.play(SystemSoundType.click),
      ]);
    } on PlatformException {
      // The watering was already saved.
    } on MissingPluginException {
      // Some platforms have no haptic or sound implementation.
    }
  }
}
