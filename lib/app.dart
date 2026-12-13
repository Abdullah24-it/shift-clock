import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/app_info.dart';
import 'core/kiosk/kiosk_mode.dart';
import 'core/providers.dart';
import 'features/admin/presentation/admin_shell.dart';
import 'features/clock/presentation/clock_screen.dart';
import 'l10n/app_localizations.dart';

/// Set with --dart-define=APP_ENV=staging for test builds (see README).
const appEnv = String.fromEnvironment('APP_ENV', defaultValue: 'production');

class ShiftClockApp extends ConsumerWidget {
  const ShiftClockApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final localeCode = ref.watch(settingsProvider).value?.localeCode ?? 'nl';
    return MaterialApp(
      title: appName,
      debugShowCheckedModeBanner: false,
      locale: Locale(localeCode),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      theme: _theme(),
      // Any touch counts as activity for the admin auto-lock.
      builder: (context, child) {
        final app = Listener(
          behavior: HitTestBehavior.translucent,
          onPointerDown: (_) {
            ref.read(activityTrackerProvider).touch();
            KioskMode.onUserActivity();
          },
          child: child,
        );
        if (appEnv != 'staging') return app;
        // Paint-only ribbon so nobody mistakes the test app for the real one.
        return Banner(
          message: 'STAGING',
          location: BannerLocation.bottomStart,
          textDirection: TextDirection.ltr,
          layoutDirection: TextDirection.ltr,
          child: app,
        );
      },
      home: const ClockScreen(),
    );
  }

  static ThemeData _theme() {
    final scheme = ColorScheme.fromSeed(seedColor: const Color(0xFF8B3A1E));
    return ThemeData(
      colorScheme: scheme,
      useMaterial3: true,
      // Big touch targets everywhere: this runs on a shared tablet.
      materialTapTargetSize: MaterialTapTargetSize.padded,
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(160, 72),
          textStyle: const TextStyle(fontSize: 24, fontWeight: FontWeight.w600),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(160, 64),
          textStyle: const TextStyle(fontSize: 20),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
    );
  }
}
