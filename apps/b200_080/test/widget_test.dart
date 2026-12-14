import 'package:flutter_test/flutter_test.dart';

import 'package:bound_b200_080/main.dart';

void main() {
  testWidgets('shows the workout log and its empty state', (tester) async {
    await tester.pumpWidget(const WorkoutLogApp());

    expect(find.text('Workout Log'), findsOneWidget);
    expect(find.text('No exercises yet'), findsOneWidget);
    expect(find.text('Sets'), findsOneWidget);
  });
}
