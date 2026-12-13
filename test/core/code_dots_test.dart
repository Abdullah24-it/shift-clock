import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shift_clock/core/widgets/numeric_keypad.dart';

void main() {
  int circles(WidgetTester tester) => tester
      .widgetList<Container>(find.byType(Container))
      .where((c) => (c.decoration as BoxDecoration?)?.shape == BoxShape.circle)
      .length;

  Future<void> pump(WidgetTester tester, int length) => tester.pumpWidget(
    MaterialApp(home: Center(child: CodeDots(length: length))),
  );

  testWidgets('shows 4 circles for 0-4 digits and grows up to 6', (
    tester,
  ) async {
    for (final (typed, shown) in [(0, 4), (3, 4), (4, 4), (5, 5), (6, 6)]) {
      await pump(tester, typed);
      expect(circles(tester), shown, reason: '$typed digits typed');
    }
  });
}
