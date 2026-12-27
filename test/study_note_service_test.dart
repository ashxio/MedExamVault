import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as path;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../lib/model/subject.dart';
import '../lib/service/study_note_service.dart';

void main() {
  late StudyNoteService service;

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    service = await StudyNoteService.open(
      databasePath: inMemoryDatabasePath,
    );
  });

  tearDown(() async {
    await service.close();
  });

  test('creates a study note', () async {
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
  });

  test('reads all saved notes', () async {
    await service.createNote(
      title: 'Cell Division',
      subject: SubjectType.biology,
      content: 'Mitosis and meiosis.',
      studyDurationHours: 4,
    );

    final notes = await service.getAllNotes();

    expect(notes.length, 1);
    expect(notes.first.title, 'Cell Division');
  });

  test('reads a saved note by ID', () async {
    final created = await service.createNote(
      title: 'Algebra',
      subject: SubjectType.mathematics,
      content: 'Quadratic equations.',
      studyDurationHours: 3,
    );

    final note = await service.getNoteById(created.id);

    expect(note, isNotNull);
    expect(note!.title, 'Algebra');
    expect(note.subject, SubjectType.mathematics);
  });

  test('updates a saved study note', () async {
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
    expect((await service.getNoteById(created.id))?.title, 'New Title');
  });

  test('deletes a saved study note', () async {
    final created = await service.createNote(
      title: 'Mathematics',
      subject: SubjectType.mathematics,
      content: 'Study content.',
      studyDurationHours: 1,
    );

    await service.deleteNote(created.id);

    expect(await service.getNoteById(created.id), isNull);
  });

  test('rejects an empty title', () async {
    await expectLater(
      service.createNote(
        title: '',
        subject: SubjectType.biology,
        content: 'Some content.',
        studyDurationHours: 1,
      ),
      throwsArgumentError,
    );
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

  test('preserves notes after reopening the database', () async {
    final directory = await Directory.systemTemp.createTemp('examvault_notes');
    final databasePath = path.join(directory.path, 'notes.db');
    final firstService = await StudyNoteService.open(
      databasePath: databasePath,
    );
    final note = await firstService.createNote(
      title: 'Offline note',
      subject: SubjectType.mathematics,
      content: 'Saved before closing.',
      studyDurationHours: 8,
    );
    await firstService.close();

    final reopenedService = await StudyNoteService.open(
      databasePath: databasePath,
    );
    try {
      expect(
        (await reopenedService.getNoteById(note.id))?.content,
        'Saved before closing.',
      );
      expect(
        (await reopenedService.getNoteById(note.id))?.studyDurationHours,
        8,
      );
    } finally {
      await reopenedService.close();
      await directory.delete(recursive: true);
    }
  });

  test('upgrades existing notes with a default study duration', () async {
    final directory = await Directory.systemTemp.createTemp('examvault_notes');
    final databasePath = path.join(directory.path, 'legacy_notes.db');
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final legacyDatabase = await databaseFactory.openDatabase(
      databasePath,
      options: OpenDatabaseOptions(
        version: 1,
        onCreate: (database, version) async {
          await database.execute('''
            CREATE TABLE study_notes (
              id TEXT PRIMARY KEY,
              title TEXT NOT NULL,
              subject TEXT NOT NULL,
              content TEXT NOT NULL,
              created_at INTEGER NOT NULL,
              updated_at INTEGER NOT NULL
            )
          ''');
          await database.insert('study_notes', {
            'id': 'legacy-note',
            'title': 'Existing note',
            'subject': 'biology',
            'content': 'Keep this note during the upgrade.',
            'created_at': timestamp,
            'updated_at': timestamp,
          });
        },
      ),
    );
    await legacyDatabase.close();

    final upgradedService = await StudyNoteService.open(
      databasePath: databasePath,
    );
    try {
      final note = await upgradedService.getNoteById('legacy-note');

      expect(note?.title, 'Existing note');
      expect(note?.studyDurationHours, 1);
    } finally {
      await upgradedService.close();
      await directory.delete(recursive: true);
    }
  });
}
