import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tip_splitter_two/main.dart';

void main() {
  testWidgets('renders and splits the bill', (tester) async {
    await tester.pumpWidget(const TipSplitterApp());

    expect(find.text('Tip Splitter Two'), findsOneWidget);
    expect(find.byKey(const Key('tip_slider')), findsOneWidget);

    await tester.enterText(find.byType(TextField), '100');
    await tester.pump();

    expect(find.text('\$15.00'), findsOneWidget);
    expect(find.text('\$115.00'), findsNWidgets(2));

    await tester.tap(find.byKey(const Key('add_person')));
    await tester.pump();

    expect(find.text('\$115.00'), findsOneWidget);
    expect(find.text('\$57.50'), findsOneWidget);
  });
}
