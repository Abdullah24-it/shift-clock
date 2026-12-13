import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'app.dart';
import 'core/db/app_database.dart';
import 'core/kiosk/kiosk_mode.dart';
import 'core/providers.dart';
import 'core/time/amsterdam.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  Amsterdam.init();
  await initializeDateFormatting();
  await KioskMode.keepScreenOn();
  await KioskMode.enterImmersive();
  runApp(
    ProviderScope(
      overrides: [databaseProvider.overrideWithValue(AppDatabase.open())],
      child: const TokoFrederikApp(),
    ),
  );
}
