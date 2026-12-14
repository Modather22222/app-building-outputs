import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bound_b200_039/main.dart';

void main() {
  testWidgets('shows the recipe list and opens a detail screen', (
    tester,
  ) async {
    await tester.pumpWidget(const RecipeBoxApp());

    expect(find.text('Recipe Box'), findsOneWidget);
    expect(find.text('Fluffy Pancakes'), findsOneWidget);

    await tester.tap(find.text('Fluffy Pancakes'));
    await tester.pumpAndSettle();

    expect(find.text('Ingredients'), findsOneWidget);
    expect(find.byIcon(Icons.favorite_border), findsWidgets);

    await tester.scrollUntilVisible(find.text('Method'), 300);
    expect(find.text('Method'), findsOneWidget);
  });
}
