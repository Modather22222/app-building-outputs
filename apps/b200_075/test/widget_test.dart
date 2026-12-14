import 'package:flutter_test/flutter_test.dart';
import 'package:bound_b200_075/main.dart';

void main() {
  testWidgets('workout log renders its summary and entries', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const WorkoutLogApp());

    expect(find.text('Workout Log'), findsOneWidget);
    expect(find.text('Recent sets'), findsOneWidget);
    expect(find.text('Bench Press'), findsOneWidget);
  });
}
