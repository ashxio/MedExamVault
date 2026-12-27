import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sqflite/sqflite.dart';

import '../../../model/study_note.dart';
import '../../../model/subject.dart';
import '../../../service/study_note_service.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_header.dart';

class NoteFormScreen extends StatefulWidget {
  final StudyNoteService noteService;
  final StudyNote? note;

  const NoteFormScreen({
    super.key,
    required this.noteService,
    this.note,
  });

  @override
  State<NoteFormScreen> createState() => _NoteFormScreenState();
}

class _NoteFormScreenState extends State<NoteFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _contentController;
  late final TextEditingController _durationController;
  late SubjectType _subject;
  bool _isSaving = false;

  bool get _isFormValid {
    final duration = int.tryParse(_durationController.text.trim());
    return _titleController.text.trim().isNotEmpty &&
        _contentController.text.trim().isNotEmpty &&
        duration != null &&
        duration >= 1 &&
        duration <= 30;
  }

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.note?.title ?? '');
    _contentController = TextEditingController(
      text: widget.note?.content ?? '',
    );
    _durationController = TextEditingController(
      text: widget.note?.studyDurationHours.toString() ?? '',
    );
    _subject = widget.note?.subject ?? SubjectType.mathematics;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    _durationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppHeader(title: widget.note == null ? 'New Note' : 'Edit Note'),
      body: Form(
        key: _formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _titleController,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'Title',
                hintText: 'Enter a title',
              ),
              onChanged: _handleFieldChanged,
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Title is required.'
                  : null,
            ),
            const SizedBox(height: 20),
            DropdownButtonFormField<SubjectType>(
              initialValue: _subject,
              decoration: const InputDecoration(labelText: 'Subject'),
              items: SubjectType.values
                  .map(
                    (subject) => DropdownMenuItem(
                      value: subject,
                      child: Text(subject.displayName),
                    ),
                  )
                  .toList(),
              onChanged: (subject) {
                if (subject != null) {
                  setState(() => _subject = subject);
                }
              },
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: _durationController,
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.next,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(2),
              ],
              decoration: const InputDecoration(
                labelText: 'Study duration',
                hintText: 'Enter 1 to 30',
                suffixText: 'hours',
              ),
              onChanged: _handleFieldChanged,
              validator: (value) {
                final duration = int.tryParse(value?.trim() ?? '');
                if (duration == null) {
                  return 'Enter the study duration in hours.';
                }
                if (duration < 1 || duration > 30) {
                  return 'Enter a duration between 1 and 30 hours.';
                }
                return null;
              },
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: _contentController,
              minLines: 8,
              maxLines: null,
              keyboardType: TextInputType.multiline,
              decoration: const InputDecoration(
                labelText: 'Content',
                hintText: 'Write your note here...',
                alignLabelWithHint: true,
              ),
              onChanged: _handleFieldChanged,
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Content is required.'
                  : null,
            ),
            const SizedBox(height: 24),
            AppButton(
              label: _isSaving ? 'Saving...' : 'Save Note',
              onPressed: _isSaving || !_isFormValid ? null : _saveNote,
            ),
          ],
        ),
      ),
    );
  }

  void _handleFieldChanged(String _) {
    setState(() {});
  }

  Future<void> _saveNote() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _isSaving = true);
    try {
      final note = widget.note == null
          ? await widget.noteService.createNote(
              title: _titleController.text,
              subject: _subject,
              content: _contentController.text,
              studyDurationHours: int.parse(_durationController.text),
            )
          : await widget.noteService.updateNote(
              id: widget.note!.id,
              title: _titleController.text,
              subject: _subject,
              content: _contentController.text,
              studyDurationHours: int.parse(_durationController.text),
            );
      if (mounted) {
        Navigator.pop(context, note);
      }
    } on DatabaseException catch (error) {
      _showSaveError(error);
    } on StateError catch (error) {
      _showSaveError(error);
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  void _showSaveError(Object error) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Could not save note: $error')),
    );
  }
}
