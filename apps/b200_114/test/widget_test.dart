import 'package:bound_b200_114/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('recipe box lists recipes and opens a detail screen',
      (tester) async {
    await tester.pumpWidget(const RecipeBoxApp());
    await tester.pumpAndSettle();

    expect(find.text('Recipe Box'), findsOneWidget);
    expect(find.text('Garlic Butter Pasta'), findsOneWidget);

    await tester.tap(find.text('Garlic Butter Pasta'));
    await tester.pumpAndSettle();

    expect(find.text('Ingredients'), findsOneWidget);
    expect(
      find.text('A 15-minute weeknight pasta tossed in garlicky butter.'),
      findsOneWidget,
    );
  });
}
