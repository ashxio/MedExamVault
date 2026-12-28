import 'package:flutter/material.dart';

import '../../../model/study_resource.dart';
import '../../../model/subject.dart';
import '../../../service/quiz_progress_service.dart';
import '../../../service/study_resource_service.dart';
import '../../widgets/app_header.dart';
import '../../widgets/resource_card.dart';
import 'resource_category_list_screen.dart';

class ResourceListScreen extends StatelessWidget {
  final SubjectType subject;
  final StudyResourceService resourceService;
  final QuizProgressService quizProgressService;

  const ResourceListScreen({
    super.key,
    required this.subject,
    required this.resourceService,
    required this.quizProgressService,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppHeader(title: subject.name),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Available resource categories',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 20),
          ResourceCard(
            title: 'Past Examination Papers',
            description: 'Browse previous exam papers',
            icon: Icons.description_outlined,
            onTap: () => _openCategory(context, ResourceType.pastExamPaper),
          ),
          ResourceCard(
            title: 'Practice Papers',
            description: 'Browse practice papers',
            icon: Icons.assignment_outlined,
            onTap: () => _openCategory(context, ResourceType.practicePaper),
          ),
          ResourceCard(
            title: 'Textbooks',
            description: 'Locally stored study materials',
            icon: Icons.menu_book_outlined,
            onTap: () => _openCategory(context, ResourceType.textbook),
          ),
        ],
      ),
    );
  }

  void _openCategory(BuildContext context, ResourceType type) {
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => ResourceCategoryListScreen(
          subject: subject,
          resourceType: type,
          resourceService: resourceService,
          quizProgressService: quizProgressService,
        ),
      ),
    );
  }
}
