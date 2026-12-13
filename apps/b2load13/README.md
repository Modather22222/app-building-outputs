A grocery list app built with Flutter (Material 3). Type an item and tap
Add (or press Enter) to append it to the list; each row has a leading
checkbox to mark it as picked up, a delete icon to remove it, and a
"Clear checked" action to wipe everything already bought. A counter at
the bottom shows how many items remain.

Run it with `flutter run` (or `flutter test` for the smoke test) after
`flutter pub get`. All state is in-memory, so the list resets on restart.
