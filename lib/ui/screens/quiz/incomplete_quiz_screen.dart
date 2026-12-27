import 'package:flutter/material.dart';

import '../../widgets/app_button.dart';
import '../../widgets/app_header.dart';
import '../../widgets/empty_state_widget.dart';

class IncompleteQuizScreen extends StatelessWidget {
  final String quizTitle;
  final VoidCallback onReturnToQuiz;

  const IncompleteQuizScreen({
    super.key,
    required this.quizTitle,
    required this.onReturnToQuiz,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppHeader(title: quizTitle),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const EmptyStateWidget(
              title: 'Please answer all questions before submitting.',
              message:
                  'One or more multiple-choice questions are still unanswered.',
              icon: Icons.error_outline,
            ),
            const SizedBox(height: 24),
            AppButton(
              label: 'Return to Quiz',
              onPressed: onReturnToQuiz,
            ),
          ],
        ),
      ),
    );
  }
}
