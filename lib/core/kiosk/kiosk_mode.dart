import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

/// Keeps the tablet usable as a fixed clock terminal.
abstract final class KioskMode {
  static DateTime? _lastWakeRequest;

  /// Screen stays on while the app is in the foreground. Never fails: a
  /// browser only allows this after a tap, see [onUserActivity].
  static Future<void> keepScreenOn() async {
    try {
      await WakelockPlus.enable();
    } catch (_) {
      // Not allowed (yet); retried on the next tap in the browser.
    }
  }

  /// Browsers drop the screen-on lock whenever the page is hidden and only
  /// grant it after a user gesture, so ask again on taps (at most once a
  /// minute).
  static void onUserActivity() {
    if (!kIsWeb) return;
    final now = DateTime.now();
    final last = _lastWakeRequest;
    if (last != null && now.difference(last) < const Duration(minutes: 1)) {
      return;
    }
    _lastWakeRequest = now;
    keepScreenOn();
  }

  /// Hides the status and navigation bars; a swipe from the edge shows them
  /// briefly. For full lock-down use Android screen pinning or iPad Guided
  /// Access (see README).
  static Future<void> enterImmersive() async {
    try {
      await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    } catch (_) {
      // Not supported on this platform.
    }
  }
}
