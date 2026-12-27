import 'quiz.dart';

enum ResourceType {
  pastExamPaper,
  practicePaper,
  textbook,
}

class StudyResource {
  final String resourceId;
  final String title;
  final ResourceType type;
  final String filePath;
  final String? answerKeyPath;
  final Quiz? quiz;

  StudyResource({
    required this.resourceId,
    required this.title,
    required this.type,
    required this.filePath,
    this.answerKeyPath,
    this.quiz,
  }) {
    if (resourceId.trim().isEmpty) {
      throw ArgumentError('Resource ID cannot be empty.');
    }
    if (title.trim().isEmpty) {
      throw ArgumentError('Resource title cannot be empty.');
    }
    if (filePath.trim().isEmpty) {
      throw ArgumentError('Local file path cannot be empty.');
    }
    if (type != ResourceType.textbook &&
        (answerKeyPath == null || answerKeyPath!.trim().isEmpty)) {
      throw ArgumentError('Exam and practice papers must have an answer key.');
    }
  }
}


