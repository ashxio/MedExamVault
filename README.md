# ExamVault

ExamVault is a Flutter application for organizing medical entrance examination study materials. It allows students to browse subject resources, view bundled PDFs, take MCQ quizzes, and save personal study notes locally.

## Features

- Browse Mathematics, Biology, and Chemistry resources.
- Open past examination papers, practice papers, and textbooks in a PDF viewer.
- View answer-key PDFs for supported papers.
- Complete JSON-backed multiple-choice quizzes and view quiz results.
- Create, view, update, and delete personal study notes.
- Store notes locally with SQLite across app restarts.
- Track the combined study duration of saved notes.
- Handle missing resources, unavailable quizzes, and empty subject categories.

## Technologies

- Flutter and Dart
- Material 3
- SQLite through `sqflite`
- PDF viewing through `pdfx`
- JSON Flutter assets for the resource catalog and quizzes

## Project Structure

```text
lib/
├── data/
│   └── study_catalog_repository.dart
├── model/
│   ├── answer_option.dart
│   ├── question.dart
│   ├── quiz.dart
│   ├── quiz_result.dart
│   ├── study_note.dart
│   ├── study_resource.dart
│   └── subject.dart
├── service/
│   ├── quiz_service.dart
│   ├── study_note_service.dart
│   └── study_resource_service.dart
├── ui/
│   ├── screens/
│   └── widgets/
├── app_theme.dart
└── main.dart

assets/
├── catalog/
│   └── resources.json
├── pdfs/
└── quizzes/

test/
├── quiz_service_test.dart
├── study_catalog_repository_test.dart
├── study_note_service_test.dart
├── study_resource_service_test.dart
└── test_data.dart
```

## Architecture

The app uses separate model, data, service, and UI layers:

- **Models** represent subjects, resources, questions, quizzes, quiz results, and notes.
- **Data repository** loads subjects and linked quiz data from bundled JSON assets.
- **Services** provide resource lookup, quiz validation and scoring, and SQLite note operations.
- **UI screens** provide navigation and display for subjects, PDFs, quizzes, and notes.
- **State management** uses Flutter `StatefulWidget`, `setState`, constructor dependency injection, callbacks, and `Navigator`. No state-management package is used.

## Getting Started

### Requirements

- Flutter SDK
- Dart SDK, included with Flutter
- A supported Flutter device, emulator, or browser

### 1. Install dependencies

From the project root:

```bash
flutter pub get
```

### 2. Run the app

Run on a connected device or emulator:

```bash
flutter run
```

To run on Chrome:

```bash
flutter run -d chrome
```

To run on Windows:

```bash
flutter run -d windows
```

## Running Tests

Run all automated tests:

```bash
flutter test
```

Run static analysis:

```bash
flutter analyze
```

## Managing Study Resources

The complete resource catalog is in `assets/catalog/resources.json`.

Each subject contains a `type` and a `resources` array. A resource must include:

- `resourceId`
- `title`
- `type`
- `filePath`

The supported resource types are:

- `pastExamPaper`
- `practicePaper`
- `textbook`

Past examination and practice papers also require `answerKeyPath`. A resource can optionally include `quizPath`.

Example:

```json
{
  "resourceId": "mathematics-past-2024",
  "title": "Mathematics Paper 2024",
  "type": "pastExamPaper",
  "filePath": "assets/pdfs/mock_resource.pdf",
  "answerKeyPath": "assets/pdfs/mock_resource.pdf",
  "quizPath": "assets/quizzes/mathematics/past_papers/mathematics-past-2024.json"
}
```

After changing catalog or asset files, declare any new directories in `pubspec.yaml` before running the app.

## Adding a Quiz

Use the existing structure under `assets/quizzes/`:

```text
assets/quizzes/
└── mathematics/
    ├── past_papers/
    └── practice_papers/
```

Each quiz JSON contains:

- `quizId`
- `title`
- `questions`

Each question contains:

- `questionId`
- `questionText`
- `options`
- `correctOptionId`

Every `correctOptionId` must match an option's `optionId`. Link the quiz by adding its path as `quizPath` on the matching resource in `assets/catalog/resources.json`.

## Adding PDFs

Place PDF files inside `assets/pdfs/` or a new asset subdirectory. Add the directory to `pubspec.yaml`, then set the resource's `filePath` or `answerKeyPath` to the bundled asset path.

## Data Storage

Personal notes are saved in a local SQLite database named `exam_vault_notes.db`. The database stores note title, subject, content, study duration, creation time, and update time.

Database setup is handled by `StudyNoteService`. It creates the table on first use and upgrades existing databases when the study-duration column is introduced.

## Current Project Status

The core application is implemented and unit-tested. The repository currently includes:

- A working Flutter catalog and navigation flow
- PDF viewing for papers, answer keys, and textbooks
- MCQ quiz loading, submission, and result calculation
- SQLite-backed note CRUD operations
- Automated tests for catalog loading, resources, quizzes, and notes

The bundled catalog currently has Mathematics, Biology, and Chemistry subjects. Some categories may be empty or use placeholder/mock PDF assets. The Biology 2024 paper and answer key intentionally point to missing assets so the resource-unavailable screen can be demonstrated.
