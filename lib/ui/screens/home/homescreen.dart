import 'package:flutter/material.dart';

import '../../../model/subject.dart';
import '../../../service/quiz_progress_service.dart';
import '../../../service/study_note_service.dart';
import '../../../service/study_resource_service.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_header.dart';
import '../../widgets/empty_state_widget.dart';
import '../../widgets/resource_card.dart';
import '../notes/my_notes_screen.dart';
import '../resource_list/resource_list_screen.dart';

class HomeScreen extends StatefulWidget {
  final StudyResourceService resourceService;
  final StudyNoteService noteService;
  final QuizProgressService quizProgressService;

  const HomeScreen({
    super.key,
    required this.resourceService,
    required this.noteService,
    required this.quizProgressService,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late List<Subject> _subjects;

  @override
  void initState() {
    super.initState();
    _subjects = widget.resourceService.getAvailableSubjects();
  }

  void _refreshSubjects() {
    setState(() {
      _subjects = widget.resourceService.getAvailableSubjects();
    });
  }

  void _openSubject(BuildContext context, SubjectType subject) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ResourceListScreen(
          subject: subject,
          resourceService: widget.resourceService,
          quizProgressService: widget.quizProgressService,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasSubjects = _subjects.isNotEmpty;

    return Scaffold(
      appBar: const AppHeader(title: 'ExamVault'),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Medical Exam Preparation',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            hasSubjects
                ? 'Choose a subject to get started.'
                : 'There are currently no medical study subjects to display.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 24),
          if (hasSubjects) ...[
            for (final subject in _subjects)
              ResourceCard(
                title: subject.name,
                description: 'Browse study materials',
                icon: _iconForSubject(subject.type),
                onTap: () => _openSubject(context, subject.type),
              ),
          ] else ...[
            const EmptyStateWidget(
              title: 'No subjects available.',
              message:
                  'There are currently no medical study subjects to display.',
              icon: Icons.folder_open_outlined,
            ),
            const SizedBox(height: 16),
            AppButton(
              label: 'Refresh Subjects',
              onPressed: _refreshSubjects,
            ),
          ],
          const SizedBox(height: 24),
          const Divider(height: 1),
          const SizedBox(height: 16),
          ResourceCard(
            title: 'My Notes',
            description: 'Personal study notes',
            icon: Icons.edit_note,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (_) => MyNotesScreen(
                    noteService: widget.noteService,
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  IconData _iconForSubject(SubjectType type) {
    switch (type) {
      case SubjectType.mathematics:
        return Icons.calculate_outlined;
      case SubjectType.biology:
        return Icons.biotech_outlined;
      case SubjectType.chemistry:
        return Icons.science_outlined;
    }
  }
}
