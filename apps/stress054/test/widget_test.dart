import 'package:flutter_test/flutter_test.dart';

import 'package:stress_stress054/main.dart';
import 'package:stress_stress054/recipe.dart';

void main() {
  testWidgets('recipe list renders and opens a detail screen', (tester) async {
    await tester.pumpWidget(StressStress054App(box: RecipeBox()));

    expect(find.text('Stress stress054'), findsOneWidget);
    expect(find.text('Classic Spaghetti Carbonara'), findsOneWidget);

    await tester.tap(find.text('Classic Spaghetti Carbonara'));
    await tester.pumpAndSettle();

    expect(find.text('Ingredients'), findsOneWidget);
    expect(find.text('Steps'), findsOneWidget);
  });
}
