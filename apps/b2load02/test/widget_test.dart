import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:load_test_b2load02/main.dart';

void main() {
  testWidgets('app builds and shows the home screen', (tester) async {
    await tester.pumpWidget(const LoadTestB2load02App());
    await tester.pumpAndSettle();

    expect(find.byType(MaterialApp), findsOneWidget);
    expect(find.text('Load test b2load02'), findsOneWidget);
    expect(find.text('Total spent'), findsOneWidget);
  });
}
