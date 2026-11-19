import '../model/quiz.dart';
import '../model/quiz_result.dart';
import '../model/study_resource.dart';

class QuizService {
  /// Gets the quiz attached to a study resource.
  Quiz getQuizForResource(StudyResource resource) {
    final quiz = resource.quiz;
    if (quiz == null) {
      throw StateError('This resource does not have an associated quiz.');
    }
    return quiz;
  }

  /// Validates submitted answers and calculates the student's result.
  ///
  /// The map key is questionId; the value is the selected optionId.
  QuizResult submitQuiz({
    required Quiz quiz,
    required Map<String, String> answers,
  }) {
    final questionIds =
        quiz.questions.map((question) => question.questionId).toSet();

    // Reject answers that refer to questions outside this quiz.
    final unknownQuestionIds =
        answers.keys.where((id) => !questionIds.contains(id));
    if (unknownQuestionIds.isNotEmpty) {
      throw ArgumentError('Answers contain a question not in this quiz.');
    }

    // Every question must be answered before submission.
    if (answers.length != quiz.questions.length ||
        quiz.questions.any((question) => !answers.containsKey(question.questionId))) {
      throw StateError('Please answer every question before submitting.');
    }

    var score = 0;
    final incorrectQuestionIds = <String>[];

    for (final question in quiz.questions) {
      final selectedOptionId = answers[question.questionId]!;

      if (!question.containsOption(selectedOptionId)) {
        throw ArgumentError(
          'Selected option does not belong to question ${question.questionId}.',
        );
      }

      if (question.isCorrect(selectedOptionId)) {
        score++;
      } else {
        incorrectQuestionIds.add(question.questionId);
      }
    }

    return QuizResult(
      quizId: quiz.quizId,
      score: score,
      totalQuestions: quiz.questions.length,
      submittedAnswers: answers,
      incorrectQuestionIds: incorrectQuestionIds,
    );
  }
}
