# My Study Planner

## Project Overview

My Study Planner is a Flutter and Dart mobile application that helps students
organize study goals. Students can create goals, track their progress, mark
goals as completed, and view useful statistics. Goals are stored in a local
SQLite database so they are available after the app is closed and reopened.

This project was completed for the Mobile App Development (Dart & Flutter)
course at the University of Lay Adventists of Kigali (UNILAK). Development
followed five phases, progressing from a static screen to a functional study
planner with database persistence.

## Group Information

- **Group number:** 20
- **Group members:** Five students

The original report image below preserves the student IDs as supplied.

<details>
<summary>View the original project report</summary>

![Original project report, including group information](docs/project-report.png)

</details>

## Project Development Phases

### Phase 1: Static Screen

The initial screen established the app layout with a `MaterialApp`, `Scaffold`,
`AppBar`, heading, three study-goal cards, and a floating action button. This
phase focused on the user interface before adding interactive behavior.

### Phase 2: Working List

Study goals became dynamic data. The app displays goals in a list, lets students
mark goals as complete or delete them, and supports adding goals. State updates
keep the interface in sync with those actions.

### Phase 3: Statistics and Progress Tracking

A summary dashboard shows total study hours, completed goals, and remaining
goals. Reusable summary cards display the values, which update when goals
change. The screen also provides a friendly message when the list is empty.

### Phase 4: Goal Creation and Validation

A separate screen lets students enter a subject and planned study hours.
Validation rejects an empty subject or a non-positive/non-integer hour value.
The new goal is returned to the main screen through navigation.

### Phase 5: Database Persistence

The app uses SQLite through `sqflite` to create and manage a local database.
Goals are loaded when the app starts, and additions, completion changes, and
deletions are saved. Database operations are kept in `lib/database_helper.dart`
separate from the UI.

## Main Features

- Create study goals with a subject and planned hours
- View goals in an organized list
- Mark goals as completed or delete them
- Track total hours, completed goals, and remaining goals
- Validate goal input
- Store goals locally in SQLite and keep them after app restarts
- See a helpful empty state when there are no goals

## Technologies and Concepts

- Flutter and Dart
- SQLite with `sqflite`
- Material widgets
- `StatefulWidget` and `StatelessWidget`
- Navigation and form validation
- `ListView.builder` and reusable widgets
- Asynchronous database operations with `async` and `await`

## Learning Outcomes

- Building Flutter user interfaces
- Managing application state
- Creating reusable widgets
- Validating form input
- Navigating between screens and returning data
- Saving and loading data with SQLite
- Organizing UI and database responsibilities

## Run the App

```sh
flutter pub get
flutter run
```

On first launch, the app creates the database and includes three starter goals.

The default entry point is `lib/main.dart`. To explore a development phase,
run `flutter run -t lib/phase1.dart` and replace the number with 2 through 5.
Phase 1 is a static prototype. Phases 2 and 3 use in-memory goals. Phase 4
saves goals in SharedPreferences and phase 5 uses SQLite, preserving earlier
SharedPreferences goals on first load. The default app also uses SQLite.

SQLite requires a supported platform. The standard `sqflite` setup targets
Android and iOS. Use a suitable SQLite backend before running on web or Linux.

Run the widget tests with:

```sh
flutter test
```

## Conclusion

My Study Planner demonstrates Flutter and Dart concepts through a practical
mobile application. It progresses from a static interface to a study planner
with goal creation, validation, progress tracking, and persistent local data.

## SQLite verification

Run `flutter test test/sqlite_test.dart` to exercise a real SQLite database
on the host using the FFI backend. The test uses a temporary database.

For native device verification, connect an Android or iOS device or start
an emulator, then run `flutter test integration_test/sqlite_device_test.dart -d <device-id>`.
The test creates and removes its own uniquely named database.
