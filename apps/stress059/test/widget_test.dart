import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:stress_stress059/main.dart';

void main() {
  testWidgets('renders the recipe list with seeded recipes', (tester) async {
    await tester.pumpWidget(const RecipeBoxApp());

    expect(find.text('Recipe Box'), findsOneWidget);
    expect(find.text('Buttermilk Pancakes'), findsOneWidget);
    expect(find.text('Spaghetti Aglio e Olio'), findsOneWidget);
    expect(find.byIcon(Icons.favorite_border), findsWidgets);
  });
}
