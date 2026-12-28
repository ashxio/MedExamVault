import 'package:flutter_test/flutter_test.dart';

import '../lib/service/quiz_progress_service.dart';

void main() {
  test('tracks completed quizzes for the current app session', () {
    final service = QuizProgressService();

    expect(service.isQuizCompleted('quiz-1'), isFalse);

    service.markQuizCompleted('quiz-1');

    expect(service.isQuizCompleted('quiz-1'), isTrue);
    expect(service.isQuizCompleted('quiz-2'), isFalse);
  });
}
