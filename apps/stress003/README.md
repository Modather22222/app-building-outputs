A small expense tracker with categories built as a compact Flutter MVP.

Expenses (title, amount, emoji-tagged category, date) are stored in memory
via a `ChangeNotifier` store seeded with a few sample rows. The home screen
shows the total spent, per-category totals, a category filter bar, and a
swipe-to-delete list; the FAB opens a bottom sheet form to add expenses.

## Run

```
flutter pub get
flutter run
flutter test   # smoke test
```

No network, platform channels, or assets are used — Material 3 icons/emoji only.
