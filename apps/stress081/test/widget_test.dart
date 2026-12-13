import 'package:flutter_test/flutter_test.dart';

import 'package:stress_stress081/main.dart';

void main() {
  testWidgets('renders the notes list screen', (tester) async {
    await tester.pumpWidget(const StressStress081App());

    expect(find.text('My Notes'), findsOneWidget);
    expect(find.text('Welcome'), findsOneWidget);
    expect(find.byTooltip('Add note'), findsOneWidget);
  });
}
