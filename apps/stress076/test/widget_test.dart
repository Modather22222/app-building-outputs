import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:stress_stress076/main.dart';
import 'package:stress_stress076/state/notes_store.dart';

void main() {
  testWidgets('smoke test: app builds and adding a note works', (tester) async {
    await tester.pumpWidget(const StressStress076App());

    expect(find.byType(MaterialApp), findsOneWidget);
    expect(find.text('Notes'), findsOneWidget);
    expect(find.text('No notes yet'), findsOneWidget);

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    expect(find.byType(TextFormField), findsNWidgets(2));

    await tester.enterText(find.byType(TextFormField).at(0), 'Groceries');
    await tester.enterText(find.byType(TextFormField).at(1), 'Milk and eggs');
    await tester.tap(find.byIcon(Icons.check));
    await tester.pumpAndSettle();

    expect(find.text('Groceries'), findsOneWidget);
    expect(find.textContaining('Milk and eggs'), findsOneWidget);
    expect(NotesScope.of(tester.element(find.byType(MaterialApp))).notes,
        hasLength(1));
  });
}
