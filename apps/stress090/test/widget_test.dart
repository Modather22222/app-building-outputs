import 'package:flutter_test/flutter_test.dart';

import 'package:stress_stress090/main.dart';

void main() {
  testWidgets('renders workout log home screen', (tester) async {
    await tester.pumpWidget(const StressApp());

    expect(find.text('Stress'), findsOneWidget);
    expect(find.textContaining('No exercises yet'), findsOneWidget);
  });
}
