# Zakker

A simple study planner app built with Flutter. Organize your subjects, track the tasks inside each one, and see your progress at a glance.

## Features

- **Manage subjects:** add, edit, and delete subjects.
- **Manage tasks:** add, edit, and delete tasks inside each subject.
- **Mark tasks as done:** completed tasks move below the unfinished ones.
- **Search:** quickly find a subject by typing part of its name.
- **Progress overview:** the subjects screen shows, for each subject, how many tasks it has and how many are completed.
- **Local storage:** all data is saved with a local SQLite database (sqflite).

## Screenshots

![Subjects screen](screenshots/subjects.jpeg.png)

![Tasks screen](screenshots/tasks.jpeg.png)

![Search](screenshots/search.jpeg.pmg)

## Tech Stack

- Flutter and Dart
- sqflite (SQLite) for local data persistence

## Project Structure

```
lib/
├── database/    # Database helper
├── models/      # Subject and Task models
├── screens/     # Subjects screen and Tasks screen
└── main.dart    # App entry point
```

## Getting Started

1. Install Flutter: https://docs.flutter.dev/get-started/install
2. Clone the repository:
   git clone https://github.com/khaledElsayed21/Zakker.git
3. Install dependencies: `flutter pub get`
4. Run the app: `flutter run`

## Author

**Khaled El Sayed**
Computer Science student at Benha University
GitHub: https://github.com/khaledElsayed21
```
