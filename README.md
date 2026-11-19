# ExamVault 📚

**ExamVault** is a medical entrance exam preparation resource library designed to help students access and organize study materials in one place.

The project focuses on providing a structured collection of medical exam resources, including past examination papers, practice papers, answer keys, textbooks, and quizzes.

## Project Overview

ExamVault aims to make medical entrance exam preparation more organized and accessible by bringing essential study materials together in one application.

## Planned Features

- **Browse Subjects** – Access available subjects such as Mathematics, Biology, and Chemistry.
- **Past Exam Papers** – Browse previous medical entrance examination papers with answer keys.
- **Practice Papers** – Access additional practice questions and papers with answer keys.
- **Textbooks** – Browse relevant Grade 12 learning materials.
- **MCQ Quizzes** – Test understanding through multiple-choice quizzes and receive scores.

## Technologies

- Dart
- Dart Test (`package:test`)

## Project Structure (for now)

```text
lib/
├── model/
│   ├── answer_option.dart
│   ├── question.dart
│   ├── quiz.dart
│   ├── quiz_result.dart
│   ├── study_resource.dart
│   └── subject.dart
│
└── service/
    ├── quiz_service.dart
    └── study_resource_service.dart

test/
├── quiz_service_test.dart
├── study_resource_service_test.dart
└── test_data.dart
```

## 🏗️ Architecture

The project is organized into three main layers:

- **Model Layer** – Defines the application's data structures, including subjects, study resources, quizzes, questions, and answer options.
- **Service Layer** – Handles resource retrieval, quiz operations, answer validation, and score calculation.
- **Test Layer** – Verifies model and service behavior through automated unit tests.

## 🚀 Getting Started

### Requirement

- [Dart SDK](https://dart.dev/get-dart)

### Installation

   ```bash
   dart pub get
   ```

### Running Tests

```bash
dart test
```

## 📌 Project Status

The current milestone focuses on implementing the model, service, and testing layers.
More features and application functionality will be developed in future stages.

---