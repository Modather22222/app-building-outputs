import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:pixel_jumper/main.dart';

void main() {
  testWidgets('app builds and shows level select', (tester) async {
    await tester.pumpWidget(const PixelJumperApp());
    await tester.pumpAndSettle();

    expect(find.text('Pixel Jumper'), findsOneWidget);
    expect(find.text('Green Meadows'), findsOneWidget);
    expect(find.text('Locked'), findsWidgets);
    expect(find.byIcon(Icons.lock), findsWidgets);
  });
}
