import 'package:flutter_test/flutter_test.dart';

import 'package:nova_wallet/main.dart';

void main() {
  testWidgets('renders the wallet home screen with balance', (tester) async {
    await tester.pumpWidget(const NovaWalletApp());
    await tester.pumpAndSettle();

    expect(find.text('Nova Wallet'), findsOneWidget);
    expect(find.text('Total balance'), findsOneWidget);
    expect(find.text('Recent activity'), findsOneWidget);
  });
}
