import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_app/main.dart';

void main() {
  testWidgets('smoke test: app renders and moves between core sections',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    tester.platformDispatcher.textScaleFactorTestValue = 1.35;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await tester.pumpWidget(const MatchesApp());
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('مباريات'), findsWidgets);
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('مباشر الآن'), findsOneWidget);

    await tester.tap(find.byTooltip('تحديث النتائج المباشرة'));
    await tester.pump(const Duration(seconds: 3));
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('الترتيب'));
    await tester.pumpAndSettle();
    expect(find.text('متصدر كرة القدم'), findsOneWidget);

    await tester.tap(find.text('الفرق'));
    await tester.pumpAndSettle();
    expect(find.text('الفرق واللاعبون'), findsOneWidget);
    expect(find.text('الهلال'), findsWidgets);

    await tester.tap(find.text('المفضلة'));
    await tester.pumpAndSettle();
    expect(find.text('مفضلتك فارغة حالياً'), findsOneWidget);

    await tester.tap(find.text('استكشف المباريات'));
    await tester.pumpAndSettle();
    expect(find.text('مباشر الآن'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
