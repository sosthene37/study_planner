# My Study Planner

A Flutter app for creating study goals, tracking completion, and viewing study
statistics. Goals are stored locally in SQLite and remain available after the
app is closed.

## Run

```sh
flutter pub get
flutter run
```

The app creates `goals.db` on first launch, loads saved goals, and includes
three starter goals for a new installation. Use the add button to open the
validated goal form. The summary updates when goals are added, completed, or
deleted.

Run the widget tests with:

```sh
flutter test
```
