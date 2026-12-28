import 'package:flutter/material.dart';

import '../../../model/study_note.dart';
import '../../../model/subject.dart';
import '../../../service/study_note_service.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_header.dart';
import '../../widgets/duration_chip.dart';
import '../../widgets/empty_state_widget.dart';
import '../../widgets/note_card.dart';
import 'note_detail_screen.dart';
import 'note_form_screen.dart';

class MyNotesScreen extends StatefulWidget {
  final StudyNoteService noteService;

  const MyNotesScreen({
    super.key,
    required this.noteService,
  });

  @override
  State<MyNotesScreen> createState() => _MyNotesScreenState();
}

class _MyNotesScreenState extends State<MyNotesScreen> {
  List<StudyNote> _notes = [];
  Object? _loadError;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadNotes();
  }

  Future<void> _loadNotes() async {
    if (mounted) {
      setState(() {
        _isLoading = true;
        _loadError = null;
      });
    }

    try {
      final notes = await widget.noteService.getAllNotes();
      if (mounted) {
        setState(() {
          _notes = notes;
          _isLoading = false;
        });
      }
    } catch (error) {
      if (mounted) {
        setState(() {
          _loadError = error;
          _isLoading = false;
        });
      }
    }
  }

  void _refreshNotes() {
    _loadNotes();
  }

  Future<void> _addNote() async {
    final note = await Navigator.push<StudyNote>(
      context,
      MaterialPageRoute<StudyNote>(
        builder: (_) => NoteFormScreen(noteService: widget.noteService),
      ),
    );
    if (note != null && mounted) {
      _refreshNotes();
    }
  }

  Future<void> _openNote(StudyNote note) async {
    await Navigator.push<void>(
      context,
      MaterialPageRoute<void>(
        builder: (_) => NoteDetailScreen(
          note: note,
          noteService: widget.noteService,
        ),
      ),
    );
    if (mounted) {
      _refreshNotes();
    }
  }

  Future<bool> _confirmDelete(StudyNote note) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete this note?'),
        content: Text('Delete "${note.title}"? This cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    return shouldDelete == true;
  }

  Future<void> _deleteNote(StudyNote note) async {
    try {
      await widget.noteService.deleteNote(note.id);
      if (!mounted) {
        return;
      }
      setState(() {
        _notes.removeWhere((item) => item.id == note.id);
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Deleted "${note.title}"')),
      );
    } catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not delete note: $error')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final totalStudyHours = _notes.fold<int>(
      0,
      (total, note) => total + note.studyDurationHours,
    );

    return Scaffold(
      appBar: AppHeader(
        title: 'My Notes',
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: DurationChip(durationInHours: totalStudyHours),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _loadError != null
              ? _buildLoadError(_loadError!)
              : _notes.isEmpty
                  ? _buildEmptyState()
                  : _buildNotesList(),
    );
  }

  Widget _buildNotesList() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          'Saved personal study notes',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 16),
        for (final note in _notes)
          Dismissible(
            key: ValueKey<String>(note.id),
            direction: DismissDirection.endToStart,
            confirmDismiss: (_) => _confirmDelete(note),
            onDismissed: (_) => _deleteNote(note),
            background: Container(
              margin: const EdgeInsets.only(bottom: 12),
              alignment: Alignment.centerRight,
              padding: const EdgeInsets.only(right: 20),
              decoration: BoxDecoration(
                color: Colors.red,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Delete',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(width: 8),
                  Icon(Icons.delete_outline, color: Colors.white),
                ],
              ),
            ),
            child: NoteCard(
              title: note.title,
              subject: note.subject.displayName,
              preview: _preview(note.content),
              durationInHours: note.studyDurationHours,
              onTap: () => _openNote(note),
            ),
          ),
        const SizedBox(height: 8),
        AppButton(
          label: 'Add Note',
          icon: Icons.add,
          onPressed: _addNote,
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const EmptyStateWidget(
            title: 'No notes yet.',
            message: 'Tap Add Note to write your first study note.',
            icon: Icons.description_outlined,
          ),
          const SizedBox(height: 24),
          AppButton(
            label: 'Add Note',
            onPressed: _addNote,
          ),
        ],
      ),
    );
  }

  Widget _buildLoadError(Object error) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          EmptyStateWidget(
            title: 'Could not load your notes.',
            message: error.toString(),
            icon: Icons.error_outline,
          ),
          const SizedBox(height: 24),
          AppButton(
            label: 'Try Again',
            onPressed: _refreshNotes,
          ),
        ],
      ),
    );
  }

  String _preview(String content) {
    final preview = content.replaceAll(RegExp(r'\s+'), ' ').trim();
    if (preview.length <= 80) {
      return preview;
    }
    return '${preview.substring(0, 80)}...';
  }
}
