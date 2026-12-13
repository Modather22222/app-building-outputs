import 'package:flutter_test/flutter_test.dart';

import 'package:stress_stress079/main.dart';

void main() {
  testWidgets('shows the recipe list and opens a detail screen', (tester) async {
    await tester.pumpWidget(const StressStress079App());

    expect(find.text('Recipe Box'), findsOneWidget);
    expect(find.text('Miso Salmon Bowl'), findsOneWidget);

    await tester.tap(find.text('Miso Salmon Bowl'));
    await tester.pumpAndSettle();

    expect(find.text('Ingredients'), findsOneWidget);
    expect(find.text('Steps'), findsOneWidget);
  });
}
