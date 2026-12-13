import 'package:flutter_test/flutter_test.dart';

import 'package:mass_mass0034/main.dart';

void main() {
  testWidgets('shows the recipe box with seeded recipes', (tester) async {
    await tester.pumpWidget(const MassApp());

    expect(find.text('Mass mass0034'), findsOneWidget);
    expect(find.text('Midnight Chili'), findsOneWidget);
  });
}
