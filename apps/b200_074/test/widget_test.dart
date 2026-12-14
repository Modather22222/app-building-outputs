import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bound_b200_074/main.dart';

void main() {
  testWidgets('recipe box shows seeded recipes and search', (WidgetTester tester) async {
    await tester.pumpWidget(const RecipeBoxApp());
    await tester.pumpAndSettle();

    expect(find.text('Recipe Box'), findsOneWidget);
    expect(find.text('Chickpea Curry'), findsOneWidget);
    expect(find.byType(SearchBar), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'banana');
    await tester.pumpAndSettle();

    expect(find.text('Fluffy Banana Pancakes'), findsOneWidget);
    expect(find.text('Chickpea Curry'), findsNothing);
  });
}
