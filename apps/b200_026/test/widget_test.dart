import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bound_b200_026/main.dart';

void main() {
  testWidgets('renders notes list and can open add screen', (WidgetTester tester) async {
    await tester.pumpWidget(const NotesApp());
    await tester.pumpAndSettle();

    expect(find.text('Notes'), findsWidgets);
    expect(find.text('No notes yet'), findsOneWidget);

    await tester.tap(find.text('Add note'));
    await tester.pumpAndSettle();

    expect(find.text('Add note'), findsWidgets);
    expect(find.byType(TextField), findsNWidgets(2));
  });
}
