import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bound_b200_200/main.dart';
import 'package:bound_b200_200/state/workout_log.dart';

void main() {
  testWidgets('shows the workout log and empty state', (tester) async {
    await tester.pumpWidget(BoundApp(log: WorkoutLog()));

    expect(find.text('Bound'), findsOneWidget);
    expect(find.text('No exercises yet'), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsOneWidget);
  });
}
