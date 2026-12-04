import 'package:flutter/widgets.dart';

import '../controller/wallet_controller.dart';

class WalletScope extends InheritedNotifier<WalletController> {
  const WalletScope({
    super.key,
    required WalletController controller,
    required super.child,
  }) : super(notifier: controller);

  static WalletController of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<WalletScope>();
    assert(scope != null, 'WalletScope not found in widget tree');
    return scope!.notifier!;
  }
}
