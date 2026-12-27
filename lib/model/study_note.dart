import 'subject.dart';

class StudyNote {
  final String id;
  final String title;
  final SubjectType subject;
  final String content;
  final int studyDurationHours;
  final DateTime createdAt;
  final DateTime updatedAt;

  const StudyNote({
    required this.id,
    required this.title,
    required this.subject,
    required this.content,
    required this.studyDurationHours,
    required this.createdAt,
    required this.updatedAt,
  });

  StudyNote copyWith({
    String? title,
    SubjectType? subject,
    String? content,
    int? studyDurationHours,
    DateTime? updatedAt,
  }) {
    return StudyNote(
      id: id,
      title: title ?? this.title,
      subject: subject ?? this.subject,
      content: content ?? this.content,
      studyDurationHours: studyDurationHours ?? this.studyDurationHours,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
