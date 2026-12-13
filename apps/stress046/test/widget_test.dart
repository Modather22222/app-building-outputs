import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:stress_stress046/main.dart';

void main() {
  testWidgets('renders the notes list screen', (WidgetTester tester) async {
    await tester.pumpWidget(const NotesApp());

    expect(find.byType(MaterialApp), findsOneWidget);
    expect(find.text('My Notes'), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsOneWidget);
  });
}
