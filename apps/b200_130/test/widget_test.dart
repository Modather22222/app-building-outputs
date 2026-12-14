import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bound_b200_130/main.dart';

void main() {
  testWidgets('renders the workout log home screen', (tester) async {
    await tester.pumpWidget(const WorkoutApp());

    expect(find.text('Bound'), findsOneWidget);
    expect(find.text('Push Day'), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsOneWidget);
  });
}
