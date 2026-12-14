import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bound_b200_099/main.dart';

void main() {
  testWidgets('recipe box shows the list and a recipe', (WidgetTester tester) async {
    await tester.pumpWidget(const RecipeBoxApp());

    expect(find.text('Recipe Box'), findsOneWidget);
    expect(find.byType(SearchBar), findsOneWidget);
    expect(find.text('Fluffy Pancakes'), findsOneWidget);
  });
}
