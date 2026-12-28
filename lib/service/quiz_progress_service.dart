class QuizProgressService {
  final Set<String> _completedQuizIds = {};

  bool isQuizCompleted(String quizId) => _completedQuizIds.contains(quizId);

  void markQuizCompleted(String quizId) {
    _completedQuizIds.add(quizId);
  }
}
