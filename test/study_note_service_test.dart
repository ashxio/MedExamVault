import 'package:flutter_test/flutter_test.dart';
import '../lib/model/subject.dart';
import '../lib/service/study_note_service.dart';

void main() {
  late StudyNoteService service;

  setUp(() {
    service = StudyNoteService();
  });

  // CREATE
  test('Create a study note', () {
    final note = service.createNote(
      title: 'Cell Division',
      subject: SubjectType.biology,
      content: 'Mitosis and meiosis notes.',
    );

    expect(note.title, 'Cell Division');
    expect(note.subject, SubjectType.biology);
    expect(note.content, 'Mitosis and meiosis notes.');
  });

  // READ ALL
  test('Read all study notes', () {
    service.createNote(
      title: 'Cell Division',
      subject: SubjectType.biology,
      content: 'Mitosis and meiosis.',
    );

    final notes = service.getAllNotes();

    expect(notes.length, 1);
    expect(notes.first.title, 'Cell Division');
  });

  // READ ONE
  test('Read a note by ID', () {
    final created = service.createNote(
      title: 'Algebra',
      subject: SubjectType.math,
      content: 'Quadratic equations.',
    );

    final note = service.getNoteById(created.id);

    expect(note, isNotNull);
    expect(note!.title, 'Algebra');
    expect(note.subject, SubjectType.math);
  });

  // UPDATE
  test('Update a study note', () {
    final created = service.createNote(
      title: 'Old Title',
      subject: SubjectType.biology,
      content: 'Old content.',
    );

    final updated = service.updateNote(
      id: created.id,
      title: 'New Title',
      subject: SubjectType.chemistry,
      content: 'New content.',
    );

    expect(updated.title, 'New Title');
    expect(updated.subject, SubjectType.chemistry);
    expect(updated.content, 'New content.');

    final savedNote = service.getNoteById(created.id);

    expect(savedNote, isNotNull);
    expect(savedNote!.title, 'New Title');
  });

  // DELETE
  test('Delete a study note', () {
    final created = service.createNote(
      title: 'Mathematics',
      subject: SubjectType.math,
      content: 'Study content.',
    );

    service.deleteNote(created.id);

    final note = service.getNoteById(created.id);

    expect(note, isNull);
  });

  // VALIDATION
  test('Reject an empty title', () {
    expect(
      () => service.createNote(
        title: '',
        subject: SubjectType.biology,
        content: 'Some content.',
      ),
      throwsArgumentError,
    );
  });

  test('Reject updating a nonexistent note', () {
    expect(
      () => service.updateNote(
        id: 'nonexistent',
        title: 'Title',
        subject: SubjectType.biology,
        content: 'Content',
      ),
      throwsStateError,
    );
  });

  test('Reject deleting a nonexistent note', () {
    expect(
      () => service.deleteNote('nonexistent'),
      throwsStateError,
    );
  });
}
