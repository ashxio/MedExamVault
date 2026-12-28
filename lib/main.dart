import 'package:flutter/material.dart';

import 'data/study_catalog_repository.dart';
import 'model/subject.dart';
import 'service/quiz_progress_service.dart';
import 'service/study_note_service.dart';
import 'service/study_resource_service.dart';
import 'ui/app_theme.dart';
import 'ui/screens/home/homescreen.dart';

class _AppDependencies {
  final List<Subject> subjects;
  final StudyNoteService noteService;
  final QuizProgressService quizProgressService;

  const _AppDependencies({
    required this.subjects,
    required this.noteService,
    required this.quizProgressService,
  });
}

void main() {
  runApp(const ExamVaultApp());
}

class ExamVaultApp extends StatefulWidget {
  const ExamVaultApp({super.key});

  @override
  State<ExamVaultApp> createState() => _ExamVaultAppState();
}

class _ExamVaultAppState extends State<ExamVaultApp> {
  _AppDependencies? _dependencies;
  Object? _initializationError;

  @override
  void initState() {
    super.initState();
    _initializeApp();
  }

  Future<void> _initializeApp() async {
    try {
      final subjects = await const StudyCatalogRepository().loadSubjects();
      if (!mounted) return;
      setState(() {
        _dependencies = _AppDependencies(
          subjects: subjects,
          noteService: StudyNoteService(),
          quizProgressService: QuizProgressService(),
        );
      });
    } catch (error) {
      if (mounted) {
        setState(() => _initializationError = error);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final dependencies = _dependencies;
    if (dependencies != null) {
      return _buildApp(
        home: HomeScreen(
          resourceService: StudyResourceService(
            subjects: dependencies.subjects,
          ),
          noteService: dependencies.noteService,
          quizProgressService: dependencies.quizProgressService,
        ),
      );
    }
    if (_initializationError != null) {
      return _buildApp(
        home: Scaffold(
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                'Could not initialize ExamVault.\n$_initializationError',
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ),
      );
    }
    return _buildApp(
      home: const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      ),
    );
  }

  MaterialApp _buildApp({required Widget home}) {
    return MaterialApp(
      title: 'ExamVault',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: home,
    );
  }
}
