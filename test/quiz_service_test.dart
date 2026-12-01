import 'package:flutter_test/flutter_test.dart';
import '../lib/service/quiz_service.dart';
import 'test_data.dart';

void main() {
  group('QuizService', () {
    late QuizService service;
    late final quiz = sampleQuiz();
    setUp(() {
      service = QuizService();
    });

    test('gets the quiz associated with a resource', () {
      final resource = sampleSubjects().first.resources.first;

      expect(service.getQuizForResource(resource).quizId, 'quiz1');
    });

    test('calculates a full score when all answers are correct', () {
      final result = service.submitQuiz(
        quiz: quiz,
        answers: {'q1': 'a', 'q2': 'b'},
      );

      expect(result.score, 2);
      expect(result.totalQuestions, 2);
      expect(result.percentage, 100);
      expect(result.isPerfectScore, isTrue);
      expect(result.incorrectQuestionIds, isEmpty);
    });

    test('calculates a partial score when some answers are incorrect', () {
      final result = service.submitQuiz(
        quiz: quiz,
        answers: {'q1': 'a', 'q2': 'c'},
      );

      expect(result.score, 1);
      expect(result.percentage, 50);
      expect(result.incorrectQuestionIds, ['q2']);
    });

    test('rejects submission when an answer is missing', () {
      expect(
        () => service.submitQuiz(
          quiz: quiz,
          answers: {'q1': 'a'},
        ),
        throwsStateError,
      );
    });

    test('rejects an answer for a question outside the quiz', () {
      expect(
        () => service.submitQuiz(
          quiz: quiz,
          answers: {'q1': 'a', 'q2': 'b', 'q99': 'a'},
        ),
        throwsArgumentError,
      );
    });

    test('rejects an option that does not belong to its question', () {
      expect(
        () => service.submitQuiz(
          quiz: quiz,
          answers: {'q1': 'not-an-option', 'q2': 'b'},
        ),
        throwsArgumentError,
      );
    });

    test('returns zero when every selected answer is wrong', () {
      final result = service.submitQuiz(
        quiz: quiz,
        answers: {'q1': 'b', 'q2': 'c'},
      );

      expect(result.score, 0);
      expect(result.percentage, 0);
      expect(result.incorrectQuestionIds.length, 2);
    });
  });
}
