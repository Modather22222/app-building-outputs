import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:load_test_b2load14/main.dart';

void main() {
  testWidgets('app renders with URL field and empty state', (tester) async {
    await tester.pumpWidget(const BookmarkApp());

    expect(find.text('Bookmarks'), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);
    expect(find.text('No bookmarks yet'), findsOneWidget);
  });
}
