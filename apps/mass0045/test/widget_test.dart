import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mass_mass0045/main.dart';

void main() {
  testWidgets('app builds and shows the workout log', (tester) async {
    await tester.pumpWidget(const MassApp());

    expect(find.byType(MaterialApp), findsOneWidget);
    expect(find.text('Mass'), findsOneWidget);
    expect(find.byKey(const Key('empty_state')), findsOneWidget);
  });
}
