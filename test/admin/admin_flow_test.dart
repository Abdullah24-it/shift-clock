import 'package:drift/drift.dart' hide isNotNull, isNull;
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

  Future<void> pumpAdmin(WidgetTester tester) async {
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
  }

  Future<void> finish(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  }

  Finder inAttention(Finder f) =>
      find.descendant(of: find.byKey(const Key('needsAttention')), matching: f);

  testWidgets('dashboard lists the demo problems with a count', (tester) async {
    await pumpAdmin(tester);
    expect(inAttention(find.text('3')), findsOneWidget);
    expect(inAttention(find.textContaining('Rizal')), findsOneWidget);
    expect(inAttention(find.textContaining('Dewi')), findsOneWidget);
    expect(inAttention(find.textContaining('Anna')), findsOneWidget);
    expect(
      find.text('Vergeten uit te klokken · Dienst te lang open'),
      findsOneWidget,
    );
    await finish(tester);
  });

  testWidgets('fixing a forgotten clock-out removes it from the list', (
    tester,
  ) async {
    await pumpAdmin(tester);
    final rizal = find.ancestor(
      of: inAttention(find.textContaining('Rizal')),
      matching: find.byType(ListTile),
    );
    await tester.tap(
      find.descendant(of: rizal, matching: find.text('Bewerken')),
    );
    await tester.pumpAndSettle();

    // No suggested clock-out: date and time start empty.
    expect(
      find.text('Vul de echte uitkloktijd in. Er is bewust geen voorstel.'),
      findsOneWidget,
    );
    final clockOut = find.byKey(const Key('clockOutField'));
    expect(
      find.descendant(of: clockOut, matching: find.text('Kies datum')),
      findsOneWidget,
    );

    // Saving without a reason is refused.
    await tester.enterText(
      find.descendant(of: clockOut, matching: find.byType(TextField)),
      '21:00',
    );
    await tester.tap(
      find.descendant(of: clockOut, matching: find.text('Kies datum')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('saveShift')));
    await tester.tap(find.byKey(const Key('saveShift')));
    await tester.pumpAndSettle();
    expect(find.text('Vul een reden in voor deze wijziging.'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('reasonField')),
      'Vergeten uit te klokken',
    );
    await tester.ensureVisible(find.byKey(const Key('saveShift')));
    await tester.tap(find.byKey(const Key('saveShift')));
    await tester.pumpAndSettle();

    // Back on the dashboard: Rizal is fixed, two items left.
    expect(inAttention(find.textContaining('Rizal')), findsNothing);
    expect(inAttention(find.text('2')), findsOneWidget);

    final rizalShift =
        await (db.select(db.shifts)
              ..where((s) => s.workerId.equals(4))
              ..orderBy([(s) => OrderingTerm.desc(s.clockIn)])
              ..limit(1))
            .getSingle();
    expect(rizalShift.clockOut!.toUtc(), ams(2026, 11, 2, 21));
    expect(rizalShift.isManuallyEdited, isTrue);
    await finish(tester);
  });
}
