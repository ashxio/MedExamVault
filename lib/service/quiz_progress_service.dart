import 'package:path/path.dart' as path;
import 'package:sqflite/sqflite.dart';

class QuizProgressService {
  static const _tableName = 'completed_quizzes';

  final Database _database;

  QuizProgressService._(this._database);

  static Future<QuizProgressService> open({String? databasePath}) async {
    final resolvedPath = databasePath ??
        path.join(await getDatabasesPath(), 'exam_vault_progress.db');
    final database = await openDatabase(
      resolvedPath,
      version: 1,
      onCreate: (database, version) async {
        await database.execute('''
          CREATE TABLE $_tableName (
            quiz_id TEXT PRIMARY KEY,
            completed_at INTEGER NOT NULL
          )
        ''');
      },
    );

    return QuizProgressService._(database);
  }

  Future<bool> isQuizCompleted(String quizId) async {
    final rows = await _database.query(
      _tableName,
      columns: ['quiz_id'],
      where: 'quiz_id = ?',
      whereArgs: [quizId],
      limit: 1,
    );
    return rows.isNotEmpty;
  }

  Future<void> markQuizCompleted(String quizId) async {
    await _database.insert(
      _tableName,
      {
        'quiz_id': quizId,
        'completed_at': DateTime.now().millisecondsSinceEpoch,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> close() => _database.close();
}
