# Notes (stress_stress001)

A simple Material 3 notes app built with Flutter. Notes live in an in-memory
`ChangeNotifier` store: the home screen shows the list (with swipe-to-delete),
and the Add note screen lets you create or edit a note with a title and body.

Run it with `flutter pub get` followed by `flutter run`. The smoke test in
`test/widget_test.dart` runs via `flutter test`. Notes reset when the app
restarts; light and dark themes both work.
