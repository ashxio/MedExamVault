import 'package:flutter/material.dart';

import '../../../model/quiz.dart';
import '../../../model/question.dart';
import '../../../service/quiz_service.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_header.dart';
import 'incomplete_quiz_screen.dart';
import 'quiz_result_screen.dart';

class QuizScreen extends StatefulWidget {
  final Quiz quiz;
  final VoidCallback onBackToPaper;
  final Future<void> Function() onQuizCompleted;

  const QuizScreen({
    super.key,
    required this.quiz,
    required this.onBackToPaper,
    required this.onQuizCompleted,
  });

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  final Map<String, String> _answers = {};
  int _currentQuestionIndex = 0;

  Question get _currentQuestion => widget.quiz.questions[_currentQuestionIndex];

  @override
  Widget build(BuildContext context) {
    final question = _currentQuestion;
    final questionCount = widget.quiz.questions.length;

    return Scaffold(
      appBar: AppHeader(title: widget.quiz.title),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Question ${_currentQuestionIndex + 1} of $questionCount',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 12),
          LinearProgressIndicator(
            value: (_currentQuestionIndex + 1) / questionCount,
          ),
          const SizedBox(height: 24),
          Text(
            question.questionText,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 20),
          for (final option in question.options)
            _buildAnswerOption(
                context, question, option.optionId, option.optionText),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: _currentQuestionIndex > 0
                      ? () => setState(() => _currentQuestionIndex--)
                      : null,
                  child: const Text('‹ Previous'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton(
                  onPressed: _currentQuestionIndex < questionCount - 1
                      ? () => setState(() => _currentQuestionIndex++)
                      : null,
                  child: const Text('Next ›'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          AppButton(
            label: 'Submit Answers',
            onPressed: _submitAnswers,
          ),
        ],
      ),
    );
  }

  Widget _buildAnswerOption(
    BuildContext context,
    Question question,
    String optionId,
    String optionText,
  ) {
    final selected = _answers[question.questionId] == optionId;
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      color: selected ? colorScheme.primaryContainer : colorScheme.surface,
      margin: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          setState(() => _answers[question.questionId] = optionId);
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Container(
                width: 22,
                height: 22,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: selected ? colorScheme.primary : Colors.transparent,
                  border: Border.all(
                    color: selected ? colorScheme.primary : colorScheme.outline,
                    width: 1.5,
                  ),
                ),
                child: selected
                    ? Icon(
                        Icons.check,
                        size: 14,
                        color: colorScheme.onPrimary,
                      )
                    : null,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  '$optionId. $optionText',
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _submitAnswers() async {
    final hasUnansweredQuestion = widget.quiz.questions.any(
      (question) => !_answers.containsKey(question.questionId),
    );

    if (hasUnansweredQuestion) {
      Navigator.push(
        context,
        MaterialPageRoute<void>(
          builder: (_) => IncompleteQuizScreen(
            quizTitle: widget.quiz.title,
            onReturnToQuiz: () => Navigator.pop(context),
          ),
        ),
      );
      return;
    }

    final result = QuizService().submitQuiz(
      quiz: widget.quiz,
      answers: _answers,
    );
    try {
      await widget.onQuizCompleted();
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not save quiz completion: $error')),
        );
      }
    }

    if (!mounted) {
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => QuizResultScreen(
          quiz: widget.quiz,
          result: result,
          onBackToPaper: widget.onBackToPaper,
        ),
      ),
    );
  }
}
