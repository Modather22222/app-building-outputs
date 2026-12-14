import 'package:flutter_test/flutter_test.dart';

import 'package:bound_b200_124/main.dart';

void main() {
  testWidgets('lists recipes and opens a detail screen', (tester) async {
    await tester.pumpWidget(const RecipeBoxApp());

    expect(find.text('Recipe Box'), findsOneWidget);
    expect(find.text('Avocado Toast'), findsOneWidget);

    await tester.tap(find.text('Avocado Toast'));
    await tester.pumpAndSettle();

    expect(find.text('Ingredients'), findsOneWidget);
    expect(find.text('10 min'), findsOneWidget);
  });
}
