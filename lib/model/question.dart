import 'answer_option.dart';

class Question {
  final String questionId;
  final String questionText;
  final List<AnswerOption> options;
  final String correctOptionId;

  Question({
    required this.questionId,
    required this.questionText,
    required List<AnswerOption> options,
    required this.correctOptionId,
  }) : options = List.unmodifiable(options) {
    if (questionId.trim().isEmpty) {
      throw ArgumentError('Question ID cannot be empty.');
    }
    if (questionText.trim().isEmpty) {
      throw ArgumentError('Question text cannot be empty.');
    }
    if (this.options.length < 2) {
      throw ArgumentError('A multiple-choice question needs at least two options.');
    }
    final optionIds = this.options.map((option) => option.optionId).toSet();
    if (optionIds.length != this.options.length) {
      throw ArgumentError('Option IDs must be unique within a question.');
    }
    if (!optionIds.contains(correctOptionId)) {
      throw ArgumentError('Correct option must belong to this question.');
    }
  }

  bool isCorrect(String selectedOptionId) =>
      selectedOptionId == correctOptionId;

  bool containsOption(String optionId) =>
      options.any((option) => option.optionId == optionId);
}


