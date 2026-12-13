# Expense Tracker

A small Flutter app for tracking daily expenses, organised by category
(Food, Transport, Shopping, Bills, Fun, Other). It shows the total spent, a
per-category breakdown, and a swipe-to-delete list; new expenses are added
via a bottom-sheet form with validation and a date picker. State is held in
memory by a `ChangeNotifier`, so data resets on restart.

## Run

```
flutter pub get
flutter run
```
