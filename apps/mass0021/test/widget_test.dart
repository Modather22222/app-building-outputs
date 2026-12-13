import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mass_mass0021/main.dart';

void main() {
  testWidgets('renders the notes list screen', (tester) async {
    await tester.pumpWidget(const NotesApp());

    expect(find.text('Notes'), findsOneWidget);
    expect(find.text('New note'), findsOneWidget);
    expect(find.text('No notes yet'), findsOneWidget);
  });

  testWidgets('adds a note from the add note screen', (tester) async {
    await tester.pumpWidget(const NotesApp());

    await tester.tap(find.text('New note'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextField, 'Title'),
      'Groceries',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Note'),
      'Buy milk and eggs',
    );
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text('Groceries'), findsOneWidget);
    expect(find.text('Buy milk and eggs'), findsOneWidget);
  });
}
