import 'package:flutter_test/flutter_test.dart';
import 'package:icon_probe/main.dart';

void main() {
  testWidgets('notes list renders with the compose action', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const IconProbeApp());
    await tester.pumpAndSettle();

    expect(find.text('Your notes'), findsOneWidget);
    expect(find.text('Morning pages'), findsOneWidget);
    expect(find.text('New note'), findsOneWidget);
  });
}
