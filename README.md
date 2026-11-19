# ExamVault - Milestone 2

This project contains the Model, Service, and Test layers for the ExamVault
offline medical-exam study library.

## Requirements

- Dart SDK 3.0 or later
- Internet connection for the first dependency download (`dart pub get`)

## Setup

Open a terminal in this project folder and run:

```bash
dart pub get
dart test
```

## Design overview

- `Subject` contains its study resources.
- `StudyResource` can optionally have an associated `Quiz`.
- `Quiz` contains its questions.
- `Question` contains its answer options.
- `QuizResult` stores the score and submitted answers.

The Subject -> StudyResource, Quiz -> Question, and Question -> AnswerOption
relationships are composition-style ownership relationships for this model.

Resource `filePath` and `answerKeyPath` values represent files packaged locally
with the app. The sample PDF paths are placeholders; add actual PDF files and
declare them as Flutter assets when you build the app UI.

## Service operations

`StudyResourceService`
- `getAvailableSubjects()`
- `getResourcesBySubject(subjectId)`
- `getResourceById(resourceId)`

`QuizService`
- `getQuizForResource(resource)`
- `submitQuiz(quiz, answers)`

## Business rules

- IDs and required text values cannot be empty.
- A question must have at least two options.
- The correct option must belong to the question.
- Exam and practice papers must have an answer-key path.
- A quiz must contain at least one question.
- Every quiz question must be answered before submission.
- Submitted options must belong to their corresponding questions.
