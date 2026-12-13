import 'package:flutter_test/flutter_test.dart';

import 'package:load_test_b2load17/main.dart';

void main() {
  testWidgets('shows the password note list with seeded entries', (
    tester,
  ) async {
    await tester.pumpWidget(const PasswordNoteKeeperApp());
    await tester.pump();

    expect(find.text('Password Notes'), findsOneWidget);
    expect(find.text('GitHub'), findsOneWidget);
    expect(find.text('New note'), findsOneWidget);

    // Passwords must be masked until revealed.
    expect(find.text('battery-staple-9!'), findsNothing);
  });
}
