import '../model/study_note.dart';
import '../model/subject.dart';

class StudyNoteService {
  final List<StudyNote> _notes = [];

  // CREATE
  StudyNote createNote({
    required String title,
    required SubjectType subject,
    required String content,
  }) {
    if (title.trim().isEmpty || content.trim().isEmpty) {
      throw ArgumentError('Title and content cannot be empty.');
    }

    final now = DateTime.now();

    final note = StudyNote(
      id: now.microsecondsSinceEpoch.toString(),
      title: title.trim(),
      subject: subject,
      content: content.trim(),
      createdAt: now,
      updatedAt: now,
    );

    _notes.add(note);

    return note;
  }

  // READ ALL
  List<StudyNote> getAllNotes() {
    final notes = List<StudyNote>.from(_notes);

    notes.sort(
      (a, b) => b.updatedAt.compareTo(a.updatedAt),
    );

    return List.unmodifiable(notes);
  }

  // READ ONE
  StudyNote? getNoteById(String id) {
    for (final note in _notes) {
      if (note.id == id) {
        return note;
      }
    }

    return null;
  }

  // UPDATE
  StudyNote updateNote({
    required String id,
    required String title,
    required SubjectType subject,
    required String content,
  }) {
    if (title.trim().isEmpty || content.trim().isEmpty) {
      throw ArgumentError('Title and content cannot be empty.');
    }

    final index = _notes.indexWhere(
      (note) => note.id == id,
    );

    if (index == -1) {
      throw StateError('Note not found.');
    }

    final updatedNote = _notes[index].copyWith(
      title: title.trim(),
      subject: subject,
      content: content.trim(),
      updatedAt: DateTime.now(),
    );

    _notes[index] = updatedNote;

    return updatedNote;
  }

  // DELETE
  void deleteNote(String id) {
    final index = _notes.indexWhere(
      (note) => note.id == id,
    );

    if (index == -1) {
      throw StateError('Note not found.');
    }

    _notes.removeAt(index);
  }
}
