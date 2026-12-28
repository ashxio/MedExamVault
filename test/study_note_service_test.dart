import 'package:flutter_test/flutter_test.dart';

import '../lib/model/subject.dart';
import '../lib/service/study_note_service.dart';

void main() {
  late StudyNoteService service;

  setUp(() {
    service = StudyNoteService();
  });

  test('creates and reads a study note', () async {
    final note = await service.createNote(
      title: 'Cell Division',
      subject: SubjectType.biology,
      content: 'Mitosis and meiosis notes.',
      studyDurationHours: 2,
    );

    expect(note.title, 'Cell Division');
    expect(note.subject, SubjectType.biology);
    expect(note.content, 'Mitosis and meiosis notes.');
    expect(note.studyDurationHours, 2);
    expect(await service.getNoteById(note.id), note);

    final notes = await service.getAllNotes();
    expect(notes, [note]);
    expect(() => notes.add(note), throwsUnsupportedError);
  });

  test('updates a study note', () async {
    final created = await service.createNote(
      title: 'Old Title',
      subject: SubjectType.biology,
      content: 'Old content.',
      studyDurationHours: 2,
    );

    final updated = await service.updateNote(
      id: created.id,
      title: 'New Title',
      subject: SubjectType.chemistry,
      content: 'New content.',
      studyDurationHours: 12,
    );

    expect(updated.title, 'New Title');
    expect(updated.subject, SubjectType.chemistry);
    expect(updated.content, 'New content.');
    expect(updated.studyDurationHours, 12);
    expect(await service.getNoteById(created.id), updated);
  });

  test('deletes a study note', () async {
    final note = await service.createNote(
      title: 'Mathematics',
      subject: SubjectType.mathematics,
      content: 'Study content.',
      studyDurationHours: 1,
    );

    await service.deleteNote(note.id);

    expect(await service.getNoteById(note.id), isNull);
    expect(await service.getAllNotes(), isEmpty);
  });

  test('rejects empty titles and content', () async {
    for (final values in [
      ('', 'Some content.'),
      ('Study note', '   '),
    ]) {
      await expectLater(
        service.createNote(
          title: values.$1,
          subject: SubjectType.biology,
          content: values.$2,
          studyDurationHours: 1,
        ),
        throwsArgumentError,
      );
    }
  });

  test('rejects study durations outside the 1 to 30 hour range', () async {
    for (final duration in [0, 31]) {
      await expectLater(
        service.createNote(
          title: 'Study note',
          subject: SubjectType.biology,
          content: 'Some content.',
          studyDurationHours: duration,
        ),
        throwsArgumentError,
      );
    }
  });

  test('rejects updating a nonexistent note', () async {
    await expectLater(
      service.updateNote(
        id: 'nonexistent',
        title: 'Title',
        subject: SubjectType.biology,
        content: 'Content',
        studyDurationHours: 1,
      ),
      throwsStateError,
    );
  });

  test('rejects deleting a nonexistent note', () async {
    await expectLater(
      service.deleteNote('nonexistent'),
      throwsStateError,
    );
  });
}
