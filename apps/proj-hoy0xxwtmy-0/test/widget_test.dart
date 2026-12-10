import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:newsy/main.dart';
import 'package:newsy/models/article.dart';
import 'package:newsy/state/news_store.dart';

void main() {
  testWidgets('Newsy home screen renders core shell', (tester) async {
    final store = NewsStore(
      fetcher: () async => const [
        Article(
          title: 'خبر تجريبي',
          link: 'https://example.com/news/1',
          source: 'BBC عربي',
          language: 'ar',
          description: 'وصف تجريبي قصير للخبر.',
        ),
      ],
    );
    await tester.pumpWidget(NewsyApp(storeFactory: () => store));
    await tester.pump();

    expect(find.byType(Scaffold), findsWidgets);
    expect(find.text('نيوزي'), findsOneWidget);
    expect(find.text('خبر تجريبي'), findsOneWidget);
  });
}
