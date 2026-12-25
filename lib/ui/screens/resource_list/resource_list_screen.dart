import 'package:flutter/material.dart';
import '../../../model/subject.dart';
import '../../../model/study_resource.dart';

class ResourceListScreen extends StatelessWidget {
  final SubjectType subject;

  const ResourceListScreen({
    super.key,
    required this.subject,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_getSubjectName()),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Study Resources',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          const Text('Choose a resource category to get started.'),
          const SizedBox(height: 20),

          _buildCategoryCard(
            context,
            ResourceType.pastExamPaper,
            'Past Examination Papers',
            'Review previous medical entrance examinations.',
            Icons.description_outlined,
          ),

          _buildCategoryCard(
            context,
            ResourceType.practicePaper,
            'Practice Papers',
            'Test your knowledge with practice questions.',
            Icons.assignment_outlined,
          ),

          _buildCategoryCard(
            context,
            ResourceType.textbook,
            'Textbooks',
            'Read your study materials and textbooks.',
            Icons.menu_book_outlined,
          ),
        ],
      ),
    );
  }

  String _getSubjectName() {
    switch (subject) {
      case SubjectType.math:
        return 'Mathematics';
      case SubjectType.biology:
        return 'Biology';
      case SubjectType.chemistry:
        return 'Chemistry';
    }
  }

  Widget _buildCategoryCard(
    BuildContext context,
    ResourceType type,
    String title,
    String description,
    IconData icon,
  ) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: Icon(
          icon,
          size: 32,
          color: Theme.of(context).colorScheme.primary,
        ),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Text(description),
        ),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: () {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('$title selected')),
          );
        },
      ),
    );
  }
}
