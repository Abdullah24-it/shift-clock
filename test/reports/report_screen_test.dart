import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:toko_frederik_clock/core/db/app_database.dart';
import 'package:toko_frederik_clock/core/providers.dart';
import 'package:toko_frederik_clock/core/time/amsterdam.dart';
import 'package:toko_frederik_clock/core/time/clock.dart';
import 'package:toko_frederik_clock/features/admin/presentation/admin_shell.dart';
import 'package:toko_frederik_clock/features/demo/demo_seed.dart';
import 'package:toko_frederik_clock/l10n/app_localizations.dart';

import '../helpers.dart';

void main() {
  Amsterdam.init();

  late AppDatabase db;
  late FixedClock clock;

  setUpAll(() => initializeDateFormatting());

  setUp(() async {
    db = memoryDatabase();
    clock = FixedClock(ams(2026, 11, 3, 12));
    await DemoSeed(db, nowUtc: clock.nowUtc()).run();
  });

  tearDown(() => db.close());

  testWidgets('export warns about unfixed shifts and can jump to them', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          clockProvider.overrideWithValue(clock),
        ],
        child: const MaterialApp(
          locale: Locale('nl'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: AdminShell(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Rapporten'));
    await tester.pumpAndSettle();
    // Opens on last month (October), which has no problems.
    expect(find.text('oktober 2026'), findsOneWidget);
    expect(find.text('Sari'), findsOneWidget);

    // November has Dewi's long break and Rizal's open shift.
    await tester.tap(find.byTooltip('Volgende maand'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('exportXlsx')));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('2 diensten moeten hersteld worden'),
      ),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const Key('goFix')));
    await tester.pumpAndSettle();
    // Attendance tab, on November.
    expect(find.text('Dienst toevoegen'), findsOneWidget);
    expect(find.text('november 2026'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });
}
