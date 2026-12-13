import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mass_mass0014/main.dart';

void main() {
  testWidgets('recipe list renders and opens a detail screen', (tester) async {
    await tester.pumpWidget(RecipeBoxApp());

    expect(find.text('Recipe Box'), findsOneWidget);
    expect(find.byType(ListTile), findsWidgets);

    await tester.tap(find.text('Blueberry Pancakes').first);
    await tester.pumpAndSettle();

    expect(find.text('Ingredients'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('Steps'), 200);
    expect(find.text('Steps'), findsOneWidget);
  });
}
