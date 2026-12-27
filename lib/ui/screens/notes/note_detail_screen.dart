import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';

import '../../../model/study_note.dart';
import '../../../model/subject.dart';
import '../../../service/study_note_service.dart';
import '../../widgets/duration_chip.dart';
import '../../widgets/app_header.dart';
import 'note_form_screen.dart';

class NoteDetailScreen extends StatefulWidget {
  final StudyNote note;
  final StudyNoteService noteService;

  const NoteDetailScreen({
    super.key,
    required this.note,
    required this.noteService,
  });

  @override
  State<NoteDetailScreen> createState() => _NoteDetailScreenState();
}

class _NoteDetailScreenState extends State<NoteDetailScreen> {
  late StudyNote _note = widget.note;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AppHeader(title: 'Note'),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            _note.title,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(child: Text('Subject: ${_note.subject.displayName}')),
              DurationChip(durationInHours: _note.studyDurationHours),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Updated ${_formatDate(_note.updatedAt)}',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 20),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: SelectableText(_note.content),
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: _editNote,
                  child: const Text('Edit'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton(
                  onPressed: _confirmDelete,
                  child: const Text('Delete'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _editNote() async {
    final updatedNote = await Navigator.push<StudyNote>(
      context,
      MaterialPageRoute<StudyNote>(
        builder: (_) => NoteFormScreen(
          noteService: widget.noteService,
          note: _note,
        ),
      ),
    );
    if (updatedNote != null && mounted) {
      setState(() => _note = updatedNote);
    }
  }

  Future<void> _confirmDelete() async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete this note?'),
        content: const Text('This cannot be undone.'),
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
    if (shouldDelete != true) {
      return;
    }
    if (!mounted) {
      return;
    }

    try {
      await widget.noteService.deleteNote(_note.id);
      if (mounted) {
        Navigator.pop<void>(context);
      }
    } on DatabaseException catch (error) {
      _showDeleteError(error);
    } on StateError catch (error) {
      _showDeleteError(error);
    }
  }

  void _showDeleteError(Object error) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Could not delete note: $error')),
    );
  }

  String _formatDate(DateTime date) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${date.day.toString().padLeft(2, '0')} '
        '${months[date.month - 1]} ${date.year}';
  }
}
