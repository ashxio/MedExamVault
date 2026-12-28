class QuizProgressService {
  final Set<String> _completedQuizIds = {};

  static Future<QuizProgressService> open() async => QuizProgressService();

  bool isQuizCompleted(String quizId) => _completedQuizIds.contains(quizId);

  void markQuizCompleted(String quizId) {
    _completedQuizIds.add(quizId);
  }

  Future<void> close() async {}
}
