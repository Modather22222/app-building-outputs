import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:stress_stress097/home_page.dart';
import 'package:stress_stress097/main.dart';

void main() {
  testWidgets('renders today’s checklist and toggles a habit',
      (WidgetTester tester) async {
    await tester.pumpWidget(const StressApp());

    expect(find.text("Today's Checklist"), findsOneWidget);
    expect(find.text('2 of 4 done today'), findsOneWidget);
    expect(find.byType(Checkbox), findsNWidgets(4));

    final tile = find.ancestor(
      of: find.text('Read 10 pages'),
      matching: find.byType(ListTile),
    );
    await tester.tap(find.descendant(of: tile, matching: find.byType(Checkbox)));
    await tester.pump();

    expect(find.text('3 of 4 done today'), findsOneWidget);
    expect(find.byType(HomePage), findsOneWidget);
  });
}
