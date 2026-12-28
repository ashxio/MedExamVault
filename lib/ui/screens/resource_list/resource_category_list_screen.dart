import 'package:flutter/material.dart';

import '../../../model/study_resource.dart';
import '../../../model/subject.dart';
import '../../../service/quiz_progress_service.dart';
import '../../../service/study_resource_service.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_header.dart';
import '../../widgets/empty_state_widget.dart';
import '../../widgets/resource_card.dart';
import '../pdf_viewer/pdf_viewer_screen.dart';
import '../paper_detail/paper_detail_screen.dart';

class ResourceCategoryListScreen extends StatelessWidget {
  final SubjectType subject;
  final ResourceType resourceType;
  final StudyResourceService resourceService;
  final QuizProgressService quizProgressService;

  const ResourceCategoryListScreen({
    super.key,
    required this.subject,
    required this.resourceType,
    required this.resourceService,
    required this.quizProgressService,
  });

  String get categoryTitle {
    switch (resourceType) {
      case ResourceType.pastExamPaper:
        return 'Past Examination Papers';
      case ResourceType.practicePaper:
        return 'Practice Papers';
      case ResourceType.textbook:
        return 'Textbooks';
    }
  }

  String get resourceDescription {
    switch (resourceType) {
      case ResourceType.pastExamPaper:
      case ResourceType.practicePaper:
        return 'Paper + answer key available';
      case ResourceType.textbook:
        return 'Locally stored PDF';
    }
  }

  IconData get resourceIcon {
    switch (resourceType) {
      case ResourceType.pastExamPaper:
        return Icons.description_outlined;
      case ResourceType.practicePaper:
        return Icons.assignment_outlined;
      case ResourceType.textbook:
        return Icons.menu_book_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    final resources = resourceService
        .getResourcesBySubject(subject)
        .where((resource) => resource.type == resourceType)
        .toList();

    return Scaffold(
      appBar: AppHeader(title: categoryTitle),
      body: resources.isEmpty
          ? _buildEmptyList(context)
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(
                  subject.name,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 16),
                for (final resource in resources)
                  ResourceCard(
                    title: resource.title,
                    description: resourceDescription,
                    icon: resourceIcon,
                    onTap: () => _openResource(context, resource),
                  ),
                const SizedBox(height: 12),
                AppButton(
                  label: 'Back to resource categories',
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
    );
  }

  void _openResource(BuildContext context, StudyResource resource) {
    final navigator = Navigator.of(context);
    final categoryRoute = ModalRoute.of(context);
    void backToCategories() {
      if (categoryRoute == null) {
        navigator.popUntil((route) => route.isFirst);
      } else {
        navigator.popUntil((route) => identical(route, categoryRoute));
      }
    }

    final Widget screen;
    if (resource.type == ResourceType.textbook) {
      screen = PDFViewerScreen(
        resourceTitle: resource.title,
        resourceTypeLabel: 'Textbook',
        assetPath: resource.filePath,
        onBackToCategories: backToCategories,
      );
    } else {
      screen = PaperDetailScreen(
        resource: resource,
        onBackToCategories: backToCategories,
        quizProgressService: quizProgressService,
      );
    }

    navigator.push(
      MaterialPageRoute<void>(builder: (_) => screen),
    );
  }

  Widget _buildEmptyList(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          EmptyStateWidget(
            title: 'No $categoryTitle available.',
            message: 'There are no ${categoryTitle.toLowerCase()} for '
                '${subject.name} yet.',
            icon: Icons.folder_off_outlined,
          ),
          const SizedBox(height: 24),
          AppButton(
            label: 'Back to resource categories',
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }
}
