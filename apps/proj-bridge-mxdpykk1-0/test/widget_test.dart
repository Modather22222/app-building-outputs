import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tip_splitter_bridge/main.dart';

void main() {
  testWidgets('renders the tip splitter screen', (tester) async {
    await tester.pumpWidget(const TipSplitterBridgeApp());

    expect(find.text('Tip Splitter Bridge'), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);
    expect(find.byType(Slider), findsNWidgets(2));
    expect(find.text('Each person pays'), findsOneWidget);
  });
}
