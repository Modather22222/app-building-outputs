import 'package:flutter/material.dart';

import 'recipe_store.dart';

/// Provides the [RecipeStore] to the widget tree below it.
class RecipeStoreScope extends InheritedNotifier<RecipeStore> {
  const RecipeStoreScope({
    super.key,
    required RecipeStore store,
    required super.child,
  }) : super(notifier: store);

  static RecipeStore of(BuildContext context) {
    final RecipeStoreScope? scope =
        context.dependOnInheritedWidgetOfExactType<RecipeStoreScope>();
    assert(scope != null, 'RecipeStoreScope is missing from the tree');
    return scope!.notifier!;
  }
}
