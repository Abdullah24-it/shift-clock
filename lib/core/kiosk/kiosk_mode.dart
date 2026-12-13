import 'package:flutter/services.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

/// Keeps the tablet usable as a fixed clock terminal.
abstract final class KioskMode {
  /// Screen stays on while the app is in the foreground.
  static Future<void> keepScreenOn() => WakelockPlus.enable();

  /// Hides the status and navigation bars; a swipe from the edge shows them
  /// briefly. For full lock-down use Android screen pinning (see README).
  static Future<void> enterImmersive() =>
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
}
