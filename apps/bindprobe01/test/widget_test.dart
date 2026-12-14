import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:binding_probe/main.dart';

void main() {
  testWidgets('shows the notes list and can add a note', (WidgetTester tester) async {
    await tester.pumpWidget(const NotesApp());

    expect(find.text('Notes'), findsOneWidget);
    expect(find.text('No notes yet'), findsOneWidget);

    await tester.tap(find.text('New note'));
    await tester.pumpAndSettle();

    expect(find.text('New note'), findsWidgets);

    await tester.enterText(find.byType(TextFormField).first, 'Groceries');
    await tester.enterText(
      find.byType(TextFormField).last,
      'Milk, eggs, and bread',
    );

    await tester.tap(find.text('Add note'));
    await tester.pumpAndSettle();

    expect(find.text('Groceries'), findsOneWidget);
    expect(find.text('No notes yet'), findsNothing);
  });
}
