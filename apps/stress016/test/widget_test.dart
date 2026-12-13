import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:stress_stress016/main.dart';
import 'package:stress_stress016/state/notes_store.dart';

void main() {
  testWidgets('smoke test: app renders and a new note can be added',
      (tester) async {
    await tester.pumpWidget(NotesApp(store: NotesStore()));

    expect(find.byType(Scaffold), findsOneWidget);
    expect(find.byKey(const Key('add_note_fab')), findsOneWidget);
    expect(find.text('Welcome'), findsOneWidget);

    await tester.tap(find.byKey(const Key('add_note_fab')));
    await tester.pumpAndSettle();

    await tester.enterText(
        find.byKey(const Key('title_field')), 'Smoke test note');
    await tester.enterText(
        find.byKey(const Key('body_field')), 'Added from widget_test.dart');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text('Smoke test note'), findsOneWidget);
  });
}
