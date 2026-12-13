import 'package:flutter_test/flutter_test.dart';

import 'package:load_test_b2smoke01/main.dart';

void main() {
  testWidgets('shows the notes list screen on startup', (WidgetTester tester) async {
    await tester.pumpWidget(const NotesApp());

    expect(find.text('Notes'), findsOneWidget);
    expect(find.text('No notes yet'), findsOneWidget);
  });
}
