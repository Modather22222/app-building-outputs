import 'package:flutter_test/flutter_test.dart';

import 'package:load_test_b2load15/main.dart';

void main() {
  testWidgets('shows the first flashcard question', (tester) async {
    await tester.pumpWidget(const FlashcardApp());
    await tester.pumpAndSettle();

    expect(find.text('Flashcards'), findsOneWidget);
    expect(find.text('What is Flutter?'), findsOneWidget);

    await tester.tap(find.text('What is Flutter?'));
    await tester.pumpAndSettle();
    expect(find.textContaining('UI toolkit'), findsOneWidget);
  });
}
