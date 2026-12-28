import '../model/study_note.dart';
import '../model/subject.dart';

class StudyNoteService {
  static int _idSequence = 0;

  final List<StudyNote> _notes = [];

  Future<StudyNote> createNote({
    required String title,
    required SubjectType subject,
    required String content,
    required int studyDurationHours,
  }) async {
    _validate(title, content, studyDurationHours);

    final now = DateTime.now();
    final note = StudyNote(
      id: '${now.microsecondsSinceEpoch}-${_idSequence++}',
      title: title.trim(),
      subject: subject,
      content: content.trim(),
      studyDurationHours: studyDurationHours,
      createdAt: now,
      updatedAt: now,
    );

    _notes.add(note);
    return note;
  }

  Future<List<StudyNote>> getAllNotes() async {
    final notes = List<StudyNote>.of(_notes)
      ..sort((first, second) => second.updatedAt.compareTo(first.updatedAt));
    return List.unmodifiable(notes);
  }

  Future<StudyNote?> getNoteById(String id) async {
    for (final note in _notes) {
      if (note.id == id) {
        return note;
      }
    }
    return null;
  }

  Future<StudyNote> updateNote({
    required String id,
    required String title,
    required SubjectType subject,
    required String content,
    required int studyDurationHours,
  }) async {
    _validate(title, content, studyDurationHours);

    final index = _notes.indexWhere((note) => note.id == id);
    if (index == -1) {
      throw StateError('Note not found.');
    }

    final updatedNote = _notes[index].copyWith(
      title: title.trim(),
      subject: subject,
      content: content.trim(),
      studyDurationHours: studyDurationHours,
      updatedAt: DateTime.now(),
    );
    _notes[index] = updatedNote;
    return updatedNote;
  }

  Future<void> deleteNote(String id) async {
    final index = _notes.indexWhere((note) => note.id == id);
    if (index == -1) {
      throw StateError('Note not found.');
    }
    _notes.removeAt(index);
  }

  static void _validate(
    String title,
    String content,
    int studyDurationHours,
  ) {
    if (title.trim().isEmpty || content.trim().isEmpty) {
      throw ArgumentError('Title and content cannot be empty.');
    }
    if (studyDurationHours < 1 || studyDurationHours > 30) {
      throw ArgumentError('Study duration must be between 1 and 30 hours.');
    }
  }
}
