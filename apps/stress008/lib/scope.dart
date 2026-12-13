import 'package:flutter/widgets.dart';

import 'store.dart';

class StoreScope extends InheritedNotifier<ExpenseStore> {
  const StoreScope({
    super.key,
    required ExpenseStore store,
    required super.child,
  }) : super(notifier: store);

  static ExpenseStore of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<StoreScope>()!.notifier!;
}
