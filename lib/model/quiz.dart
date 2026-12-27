import 'question.dart';

class Quiz {
  final String quizId;
  final String title;
  final List<Question> questions;

  Quiz({
    required this.quizId,
    required this.title,
    required List<Question> questions,
  }) : questions = List.unmodifiable(questions) {
    if (quizId.trim().isEmpty) {
      throw ArgumentError('Quiz ID cannot be empty.');
    }

    if (title.trim().isEmpty) {
      throw ArgumentError('Quiz title cannot be empty.');
    }

    if (questions.isEmpty) {
      throw ArgumentError('A quiz must contain at least one question.');
    }

    final questionIds =
        questions.map((question) => question.questionId).toSet();

    if (questionIds.length != questions.length) {
      throw ArgumentError('Question IDs must be unique within a quiz.');
    }
  }
}


