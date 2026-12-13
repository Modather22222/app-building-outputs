import 'package:flutter_test/flutter_test.dart';

import 'package:mass_mass0044/data/sample_recipes.dart';
import 'package:mass_mass0044/main.dart';
import 'package:mass_mass0044/state/recipe_box.dart';

void main() {
  testWidgets('renders the recipe list with seeded recipes', (tester) async {
    await tester.pumpWidget(MassMass0044App(box: RecipeBox(seed: sampleRecipes)));

    expect(find.text('Recipe Box'), findsOneWidget);
    expect(find.text(sampleRecipes.first.title), findsOneWidget);
  });
}
