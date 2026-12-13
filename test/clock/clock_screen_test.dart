import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:toko_frederik_clock/app.dart';
import 'package:toko_frederik_clock/core/db/app_database.dart';
import 'package:toko_frederik_clock/core/providers.dart';
import 'package:toko_frederik_clock/core/time/amsterdam.dart';
import 'package:toko_frederik_clock/core/time/clock.dart';
import 'package:toko_frederik_clock/features/workers/data/worker_repository.dart';

import '../helpers.dart';

void main() {
  Amsterdam.init();

  late AppDatabase db;
  late FixedClock clock;

  setUpAll(() => initializeDateFormatting());

  setUp(() async {
    db = memoryDatabase();
    clock = FixedClock(ams(2026, 3, 10, 9, 5));
    await WorkerRepository(db, clock: clock).add(name: 'Sari', code: '4821');
  });

  tearDown(() => db.close());

  Future<void> pumpApp(WidgetTester tester, Size size) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          clockProvider.overrideWithValue(clock),
        ],
        child: const TokoFrederikApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> typeCode(WidgetTester tester, String code) async {
    for (final d in code.split('')) {
      await tester.tap(find.text(d));
      await tester.pump();
    }
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
  }

  Future<void> finish(WidgetTester tester) async {
    // Dispose the app so timers (clock tick, auto-reset) are cancelled.
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  }

  for (final (name, size) in [
    ('landscape', const Size(1280, 800)),
    ('portrait', const Size(800, 1280)),
  ]) {
    testWidgets('clock in flow in Dutch ($name)', (tester) async {
      await pumpApp(tester, size);

      expect(find.text('Toko Frederik'), findsOneWidget);
      expect(find.text('09:05:00'), findsOneWidget);
      expect(find.text('dinsdag 10 maart 2026'), findsOneWidget);
      expect(find.text('Voer je persoonlijke code in'), findsOneWidget);

      await typeCode(tester, '4821');
      expect(find.text('Hoi Sari'), findsOneWidget);
      expect(find.text('Je bent niet ingeklokt'), findsOneWidget);

      await tester.tap(find.byKey(const Key('action_clockIn')));
      await tester.pumpAndSettle();
      expect(find.text('Ingeklokt'), findsOneWidget);
      expect(find.text('om 09:05'), findsOneWidget);

      // Back to the keypad after ~3 seconds.
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();
      expect(find.text('Voer je persoonlijke code in'), findsOneWidget);
      await finish(tester);
    });
  }

  testWidgets('unknown code shows a friendly error', (tester) async {
    await pumpApp(tester, const Size(1280, 800));
    await typeCode(tester, '1111');
    expect(find.text('Onbekende code. Probeer het opnieuw.'), findsOneWidget);
    await finish(tester);
  });

  testWidgets('on break shows End break and a smaller Clock out', (
    tester,
  ) async {
    await pumpApp(tester, const Size(1280, 800));
    await typeCode(tester, '4821');
    await tester.tap(find.byKey(const Key('action_clockIn')));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();

    clock.advance(const Duration(hours: 3));
    await typeCode(tester, '4821');
    expect(find.byKey(const Key('action_startBreak')), findsOneWidget);
    expect(find.byKey(const Key('action_clockOut')), findsOneWidget);
    await tester.tap(find.byKey(const Key('action_startBreak')));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();

    clock.advance(const Duration(minutes: 30));
    await typeCode(tester, '4821');
    expect(find.text('Je hebt pauze'), findsOneWidget);
    expect(find.byKey(const Key('action_endBreak')), findsOneWidget);
    expect(find.byKey(const Key('action_clockOut')), findsOneWidget);
    expect(find.byKey(const Key('action_startBreak')), findsNothing);
    await finish(tester);
  });

  testWidgets('first admin tap asks to choose a PIN', (tester) async {
    await pumpApp(tester, const Size(1280, 800));
    await tester.tap(find.byKey(const Key('adminButton')));
    await tester.pumpAndSettle();
    expect(find.text('Kies een eigenaar-PIN'), findsOneWidget);
    await finish(tester);
  });
}
