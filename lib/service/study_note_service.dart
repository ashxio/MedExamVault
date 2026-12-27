import 'package:path/path.dart' as path;
import 'package:sqflite/sqflite.dart';

import '../model/study_note.dart';
import '../model/subject.dart';

class StudyNoteService {
  static const _tableName = 'study_notes';
  static int _idSequence = 0;

  final Database _database;

  StudyNoteService._(this._database);

  static Future<StudyNoteService> open({String? databasePath}) async {
    final resolvedPath = databasePath ??
        path.join(await getDatabasesPath(), 'exam_vault_notes.db');
    final database = await openDatabase(
      resolvedPath,
      version: 2,
      onCreate: (database, version) async {
        await database.execute('''
          CREATE TABLE $_tableName (
            id TEXT PRIMARY KEY,
            title TEXT NOT NULL,
            subject TEXT NOT NULL,
            content TEXT NOT NULL,
            study_duration_hours INTEGER NOT NULL,
            created_at INTEGER NOT NULL,
            updated_at INTEGER NOT NULL
          )
        ''');
      },
      onUpgrade: (database, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await database.execute(
            'ALTER TABLE $_tableName '
            'ADD COLUMN study_duration_hours INTEGER NOT NULL DEFAULT 1',
          );
        }
      },
    );

    return StudyNoteService._(database);
  }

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

    await _database.insert(_tableName, _toRow(note));
    return note;
  }

  Future<List<StudyNote>> getAllNotes() async {
    final rows = await _database.query(
      _tableName,
      orderBy: 'updated_at DESC',
    );
    return List.unmodifiable(rows.map(_fromRow));
  }

  Future<StudyNote?> getNoteById(String id) async {
    final rows = await _database.query(
      _tableName,
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    return rows.isEmpty ? null : _fromRow(rows.first);
  }

  Future<StudyNote> updateNote({
    required String id,
    required String title,
    required SubjectType subject,
    required String content,
    required int studyDurationHours,
  }) async {
    _validate(title, content, studyDurationHours);

    final existingNote = await getNoteById(id);
    if (existingNote == null) {
      throw StateError('Note not found.');
    }

    final updatedNote = existingNote.copyWith(
      title: title.trim(),
      subject: subject,
      content: content.trim(),
      studyDurationHours: studyDurationHours,
      updatedAt: DateTime.now(),
    );
    final updatedCount = await _database.update(
      _tableName,
      _toRow(updatedNote),
      where: 'id = ?',
      whereArgs: [id],
    );

    if (updatedCount == 0) {
      throw StateError('Note not found.');
    }
    return updatedNote;
  }

  Future<void> deleteNote(String id) async {
    final deletedCount = await _database.delete(
      _tableName,
      where: 'id = ?',
      whereArgs: [id],
    );
    if (deletedCount == 0) {
      throw StateError('Note not found.');
    }
  }

  Future<void> close() => _database.close();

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

  static Map<String, Object?> _toRow(StudyNote note) {
    return {
      'id': note.id,
      'title': note.title,
      'subject': note.subject.name,
      'content': note.content,
      'study_duration_hours': note.studyDurationHours,
      'created_at': note.createdAt.millisecondsSinceEpoch,
      'updated_at': note.updatedAt.millisecondsSinceEpoch,
    };
  }

  static StudyNote _fromRow(Map<String, Object?> row) {
    final subjectValue = row['subject'] as String;
    final subject = SubjectType.values.where(
      (type) => type.name == subjectValue,
    );
    if (subject.isEmpty) {
      throw FormatException('Unknown subject "$subjectValue" in saved note.');
    }

    return StudyNote(
      id: row['id'] as String,
      title: row['title'] as String,
      subject: subject.first,
      content: row['content'] as String,
      studyDurationHours: row['study_duration_hours'] as int,
      createdAt: DateTime.fromMillisecondsSinceEpoch(row['created_at'] as int),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(row['updated_at'] as int),
    );
  }
}
