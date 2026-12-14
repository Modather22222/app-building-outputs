import 'package:bound_b200_109/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('recipe box shows the list of recipes', (tester) async {
    await tester.pumpWidget(const RecipeBoxApp());

    expect(find.text('Recipe Box'), findsOneWidget);
    expect(find.text('Lemon Garlic Pasta'), findsWidgets);
    expect(find.byType(TextField), findsOneWidget);
  });
}
