import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart' as sqflite_ffi;
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart' as sqflite_web;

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

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  _configureDatabaseFactory();
  runApp(const ExamVaultApp());
}

void _configureDatabaseFactory() {
  if (kIsWeb) {
    databaseFactory = sqflite_web.databaseFactoryFfiWeb;
    return;
  }

  if (defaultTargetPlatform == TargetPlatform.windows ||
      defaultTargetPlatform == TargetPlatform.linux) {
    sqflite_ffi.sqfliteFfiInit();
    databaseFactory = sqflite_ffi.databaseFactoryFfi;
  }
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
    StudyNoteService? noteService;
    QuizProgressService? quizProgressService;
    try {
      final subjects = await const StudyCatalogRepository().loadSubjects();
      final openedNoteService = await StudyNoteService.open();
      noteService = openedNoteService;
      final openedQuizProgressService = await QuizProgressService.open();
      quizProgressService = openedQuizProgressService;
      if (!mounted) {
        await openedNoteService.close();
        await openedQuizProgressService.close();
        return;
      }
      setState(() {
        _dependencies = _AppDependencies(
          subjects: subjects,
          noteService: openedNoteService,
          quizProgressService: openedQuizProgressService,
        );
      });
    } catch (error) {
      if (noteService != null) {
        await noteService.close();
      }
      if (quizProgressService != null) {
        await quizProgressService.close();
      }
      if (mounted) {
        setState(() => _initializationError = error);
      }
    }
  }

  @override
  void dispose() {
    final noteService = _dependencies?.noteService;
    if (noteService != null) {
      unawaited(noteService.close());
    }
    final quizProgressService = _dependencies?.quizProgressService;
    if (quizProgressService != null) {
      unawaited(quizProgressService.close());
    }
    super.dispose();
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
