import 'subject.dart';

class StudyNote {
  final String id;
  final String title;
  final SubjectType subject;
  final String content;
  final DateTime createdAt;
  final DateTime updatedAt;

  const StudyNote({
    required this.id,
    required this.title,
    required this.subject,
    required this.content,
    required this.createdAt,
    required this.updatedAt,
  });

  StudyNote copyWith({
    String? title,
    SubjectType? subject,
    String? content,
    DateTime? updatedAt,
  }) {
    return StudyNote(
      id: id,
      title: title ?? this.title,
      subject: subject ?? this.subject,
      content: content ?? this.content,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
