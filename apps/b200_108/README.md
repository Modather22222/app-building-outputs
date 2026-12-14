# Bound b200_108 — Expense Tracker

A small, offline expense tracker built with Flutter and Material 3. Add expenses
with a description, amount, category, and date, then filter the list by category
to see per-category totals. Swipe a row left to delete it.

State is kept in memory with a `ChangeNotifier`, so the data resets when the app
restarts. Light and dark themes follow the system setting.

Run it with `flutter pub get` followed by `flutter run`. Run the smoke test with
`flutter test`.
