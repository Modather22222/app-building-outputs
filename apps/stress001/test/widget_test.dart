import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:stress_stress001/main.dart';
import 'package:stress_stress001/note.dart';

void main() {
  testWidgets('renders the notes list screen with an empty state',
      (WidgetTester tester) async {
    await tester.pumpWidget(StressStress001App(store: NotesStore()));
    await tester.pumpAndSettle();

    expect(find.text('Notes'), findsOneWidget);
    expect(find.text('No notes yet'), findsOneWidget);
    expect(find.byKey(const Key('add_note_fab')), findsOneWidget);
  });
}
