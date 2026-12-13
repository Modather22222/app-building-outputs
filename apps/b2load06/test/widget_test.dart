import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:load_test_b2load06/main.dart';

void main() {
  testWidgets('app builds and shows the weather note form', (tester) async {
    await tester.pumpWidget(const WeatherNotesApp());

    expect(find.text('Weather Notes'), findsOneWidget);
    expect(find.byKey(const Key('note-field')), findsOneWidget);
    expect(find.byKey(const Key('temp-field')), findsOneWidget);
    expect(find.byKey(const Key('add-note-button')), findsOneWidget);
  });
}
