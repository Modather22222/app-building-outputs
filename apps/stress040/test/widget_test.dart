import 'package:flutter_test/flutter_test.dart';

import 'package:stress_stress040/main.dart';

void main() {
  testWidgets('workout log renders with seeded sets and reps', (tester) async {
    await tester.pumpWidget(const StressApp());

    expect(find.text('Stress stress040'), findsOneWidget);
    expect(find.text('Bench Press'), findsOneWidget);
    expect(find.text('3 sets × 8 reps'), findsOneWidget);
    expect(find.text('0 of 10 sets done'), findsOneWidget);

    await tester.tap(find.text('Log set').first);
    await tester.pump();

    expect(find.text('Set 2 of 3'), findsOneWidget);
    expect(find.text('1 of 10 sets done'), findsOneWidget);
  });
}
