import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mass_mass0037/main.dart';

void main() {
  testWidgets('app builds and shows the daily checklist', (tester) async {
    await tester.pumpWidget(const MassApp());
    await tester.pumpAndSettle();

    expect(find.text('Mass'), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
  });
}
