import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as path;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../lib/service/quiz_progress_service.dart';

void main() {
  late Directory tempDirectory;
  late QuizProgressService service;
  late String databasePath;

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    tempDirectory = await Directory.systemTemp.createTemp('quiz_progress_');
    databasePath = path.join(tempDirectory.path, 'progress.db');
    service = await QuizProgressService.open(databasePath: databasePath);
  });

  tearDown(() async {
    await service.close();
    await tempDirectory.delete(recursive: true);
  });

  test('persists quiz completion in SQLite', () async {
    expect(await service.isQuizCompleted('quiz-1'), isFalse);

    await service.markQuizCompleted('quiz-1');
    await service.close();
    service = await QuizProgressService.open(databasePath: databasePath);

    expect(await service.isQuizCompleted('quiz-1'), isTrue);
    expect(await service.isQuizCompleted('quiz-2'), isFalse);
  });
}
