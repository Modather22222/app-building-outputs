# Stress stress048

A small offline expense tracker built with Flutter and Material 3.

- Add expenses with a title, amount, category (Food, Transport, Shopping, Entertainment, Bills, Other), and date.
- See total spending plus a per-category breakdown with progress bars.
- Swipe an expense to delete it, with undo via the snackbar.

All data is in-memory (a ChangeNotifier store); no packages, platform channels, or network. Run with `flutter pub get && flutter run`, tests with `flutter test`.
