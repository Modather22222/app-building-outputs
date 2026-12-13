import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mass_mass0041/main.dart';

void main() {
  testWidgets('renders the notes list screen with add-note action',
      (WidgetTester tester) async {
    await tester.pumpWidget(const NotesApp());

    expect(find.text('Mass mass0041'), findsOneWidget);
    expect(find.text('No notes yet.\nTap + to add one.'), findsOneWidget);
    expect(find.byTooltip('Add note'), findsOneWidget);
    expect(find.byIcon(Icons.add), findsOneWidget);
  });
}
