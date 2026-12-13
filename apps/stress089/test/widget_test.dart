import 'package:flutter_test/flutter_test.dart';

import 'package:stress_stress089/main.dart';

void main() {
  testWidgets('recipe list renders and opens the detail screen',
      (tester) async {
    await tester.pumpWidget(const StressStress089App());

    // The list screen shows the seeded recipes.
    expect(find.text('Recipe Box'), findsOneWidget);
    expect(find.text('Buttermilk Pancakes'), findsOneWidget);

    // Tapping a recipe opens its detail screen.
    await tester.tap(find.text('Buttermilk Pancakes'));
    await tester.pumpAndSettle();

    expect(find.text('Ingredients'), findsOneWidget);

    // Scroll down to the steps section of the detail screen.
    await tester.scrollUntilVisible(find.text('Steps'), 200);
    expect(find.text('2 cups all-purpose flour'), findsOneWidget);
  });
}
