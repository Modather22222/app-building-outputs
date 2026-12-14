import 'package:flutter_test/flutter_test.dart';

import 'package:bound_b200_067/main.dart';

void main() {
  testWidgets('renders the daily checklist with seeded habits', (tester) async {
    await tester.pumpWidget(const HabitApp());

    expect(find.text('Habit Tracker'), findsOneWidget);
    expect(find.text('Drink 8 glasses of water'), findsOneWidget);
    expect(find.text('New habit'), findsOneWidget);
  });
}
