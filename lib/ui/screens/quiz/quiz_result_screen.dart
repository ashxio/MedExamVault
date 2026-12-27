import 'package:flutter/material.dart';

import '../../../model/question.dart';
import '../../../model/quiz.dart';
import '../../../model/quiz_result.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_header.dart';

class QuizResultScreen extends StatelessWidget {
  final Quiz quiz;
  final QuizResult result;
  final VoidCallback onBackToPaper;

  const QuizResultScreen({
    super.key,
    required this.quiz,
    required this.result,
    required this.onBackToPaper,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AppHeader(title: 'Quiz Result'),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Your Score',
            style: Theme.of(context).textTheme.titleMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            '${result.score}/${result.totalQuestions}',
            style: Theme.of(context).textTheme.displaySmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.primary,
                ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          const Divider(height: 1),
          const SizedBox(height: 20),
          Text(
            'Correct Answers',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          for (var index = 0; index < quiz.questions.length; index++)
            _buildCorrectAnswer(context, index, quiz.questions[index]),
          const SizedBox(height: 20),
          AppButton(
            label: 'Back to Paper',
            onPressed: onBackToPaper,
          ),
        ],
      ),
    );
  }

  Widget _buildCorrectAnswer(
    BuildContext context,
    int index,
    Question question,
  ) {
    final correctOption = question.options.firstWhere(
      (option) => option.optionId == question.correctOptionId,
    );

    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text('Question ${index + 1}'),
      subtitle: Text(
        '${correctOption.optionId}. ${correctOption.optionText}',
        style: Theme.of(context).textTheme.bodyLarge,
      ),
      trailing: result.incorrectQuestionIds.contains(question.questionId)
          ? const Icon(Icons.close, color: Colors.red)
          : const Icon(Icons.check, color: Colors.green),
    );
  }
}
