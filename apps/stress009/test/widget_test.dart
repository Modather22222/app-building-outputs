import 'package:flutter_test/flutter_test.dart';

import 'package:stress_stress009/main.dart';

void main() {
  testWidgets('app builds and shows the recipe list',
      (WidgetTester tester) async {
    await tester.pumpWidget(const StressStress009App());
    await tester.pumpAndSettle();

    expect(find.text('Recipe Box'), findsOneWidget);
    expect(find.text('Garlic Butter Pasta'), findsOneWidget);
  });
}
