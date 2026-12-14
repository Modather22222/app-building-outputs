import 'package:flutter_test/flutter_test.dart';

import 'package:bound_b200_029/main.dart';

void main() {
  testWidgets('recipe box opens on the recipe list', (tester) async {
    await tester.pumpWidget(const RecipeBoxApp());
    await tester.pumpAndSettle();

    expect(find.text('Recipe Box'), findsOneWidget);
    expect(find.text('Lemon Herb Pasta'), findsOneWidget);
  });
}
