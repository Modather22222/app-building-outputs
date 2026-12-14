import 'package:flutter/widgets.dart';

import 'expense_store.dart';

/// Makes an [ExpenseStore] available to the widget tree and rebuilds
/// dependents whenever the store notifies.
class ExpenseScope extends InheritedNotifier<ExpenseStore> {
  const ExpenseScope({
    Key? key,
    required ExpenseStore store,
    required Widget child,
  }) : super(key: key, notifier: store, child: child);

  static ExpenseStore of(BuildContext context) {
    final ExpenseScope? scope =
        context.dependOnInheritedWidgetOfExactType<ExpenseScope>();
    assert(scope != null, 'No ExpenseScope found in the widget tree');
    return scope!.notifier!;
  }
}
