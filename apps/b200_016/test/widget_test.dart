import 'package:flutter_test/flutter_test.dart';

import 'package:bound_b200_016/app.dart';

void main() {
  testWidgets('shows notes list and empty state', (tester) async {
    await tester.pumpWidget(const NotesApp());

    expect(find.text('Notes'), findsOneWidget);
    expect(find.text('No notes yet'), findsOneWidget);
    expect(find.text('Add note'), findsWidgets);
  });
}
