class QuizResult {
  final String quizId;
  final int score;
  final int totalQuestions;
  final Map<String, String> submittedAnswers;
  final List<String> incorrectQuestionIds;

  QuizResult({
    required this.quizId,
    required this.score,
    required this.totalQuestions,
    required Map<String, String> submittedAnswers,
    required List<String> incorrectQuestionIds,
  })  : submittedAnswers = Map.unmodifiable(submittedAnswers),
        incorrectQuestionIds = List.unmodifiable(incorrectQuestionIds) {
    if (totalQuestions <= 0) {
      throw ArgumentError('Total questions must be greater than zero.');
    }
    if (score < 0 || score > totalQuestions) {
      throw ArgumentError('Score must be between zero and total questions.');
    }
  }

  double get percentage => (score / totalQuestions) * 100;
  bool get isPerfectScore => score == totalQuestions;
}
