import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:stress_stress050/main.dart';

void main() {
  testWidgets('app renders workout log home screen', (tester) async {
    await tester.pumpWidget(const WorkoutLogApp());

    expect(find.byType(MaterialApp), findsOneWidget);
    expect(find.text('Iron Log'), findsOneWidget);
    expect(find.byKey(const Key('add-exercise-fab')), findsOneWidget);
    expect(find.text('No exercises yet'), findsOneWidget);
  });
}
