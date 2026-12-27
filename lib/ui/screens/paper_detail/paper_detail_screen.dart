import 'package:flutter/material.dart';

import '../../../model/study_resource.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_header.dart';
import '../../widgets/empty_state_widget.dart';
import '../pdf_viewer/pdf_viewer_screen.dart';
import '../quiz/quiz_screen.dart';

class PaperDetailScreen extends StatelessWidget {
  final StudyResource resource;
  final VoidCallback onBackToCategories;

  const PaperDetailScreen({
    super.key,
    required this.resource,
    required this.onBackToCategories,
  });

  String get resourceTypeLabel {
    switch (resource.type) {
      case ResourceType.pastExamPaper:
        return 'Past examination paper';
      case ResourceType.practicePaper:
        return 'Practice paper';
      case ResourceType.textbook:
        return 'Textbook';
    }
  }

  String get paperButtonLabel {
    switch (resource.type) {
      case ResourceType.pastExamPaper:
        return 'View Examination Paper';
      case ResourceType.practicePaper:
        return 'View Practice Paper';
      case ResourceType.textbook:
        return 'View Textbook';
    }
  }

  String get paperViewerTypeLabel {
    switch (resource.type) {
      case ResourceType.pastExamPaper:
        return 'Examination Paper';
      case ResourceType.practicePaper:
        return 'Practice Paper';
      case ResourceType.textbook:
        return 'Textbook';
    }
  }

  String get quizDescription {
    final quiz = resource.quiz;
    if (quiz == null) {
      return 'No quiz is available for this paper yet.';
    }
    return '${quiz.questions.length}-question multiple-choice quiz';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppHeader(title: resource.title),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Selected study material',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 6),
          Text(resourceTypeLabel),
          const SizedBox(height: 24),
          AppButton(
            label: paperButtonLabel,
            onPressed: () => _openPdf(
              context,
              assetPath: resource.filePath,
              typeLabel: paperViewerTypeLabel,
            ),
          ),
          const SizedBox(height: 12),
          AppButton(
            label: 'View Answer Key',
            onPressed: () => _openPdf(
              context,
              assetPath: resource.answerKeyPath!,
              typeLabel: 'Answer Key',
            ),
          ),
          const SizedBox(height: 24),
          const Divider(height: 1),
          const SizedBox(height: 20),
          Text(
            'Test Your Understanding',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 6),
          Text(
            quizDescription,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 16),
          AppButton(
            label: 'Take Quiz',
            onPressed: () => _openQuiz(context),
          ),
        ],
      ),
    );
  }

  void _openQuiz(BuildContext context) {
    final quiz = resource.quiz;
    if (quiz == null) {
      Navigator.push(
        context,
        MaterialPageRoute<void>(
          builder: (_) => NoQuizScreen(paperTitle: resource.title),
        ),
      );
      return;
    }

    final navigator = Navigator.of(context);
    final paperRoute = ModalRoute.of(context);
    void backToPaper() {
      if (paperRoute == null) {
        navigator.popUntil((route) => route.isFirst);
      } else {
        navigator.popUntil((route) => identical(route, paperRoute));
      }
    }

    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => QuizScreen(
          quiz: quiz,
          onBackToPaper: backToPaper,
        ),
      ),
    );
  }

  void _openPdf(
    BuildContext context, {
    required String assetPath,
    required String typeLabel,
  }) {
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => PDFViewerScreen(
          resourceTitle: resource.title,
          resourceTypeLabel: typeLabel,
          assetPath: assetPath,
          onBackToCategories: onBackToCategories,
        ),
      ),
    );
  }
}

class NoQuizScreen extends StatelessWidget {
  final String paperTitle;

  const NoQuizScreen({
    super.key,
    required this.paperTitle,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppHeader(title: paperTitle),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const EmptyStateWidget(
              title: 'No quiz available for this paper.',
              message: 'This selected paper does not have a related quiz.',
              icon: Icons.quiz_outlined,
            ),
            const SizedBox(height: 24),
            AppButton(
              label: 'Back to Paper',
              onPressed: () => Navigator.pop(context),
            ),
          ],
        ),
      ),
    );
  }
}
