import 'study_resource.dart';

enum SubjectType {
  mathematics,
  biology,
  chemistry,
}

extension SubjectTypeDisplayName on SubjectType {
  String get displayName {
    switch (this) {
      case SubjectType.mathematics:
        return 'Mathematics';
      case SubjectType.biology:
        return 'Biology';
      case SubjectType.chemistry:
        return 'Chemistry';
    }
  }
}

class Subject {
  final SubjectType type;
  final List<StudyResource> resources;

  Subject({
    required this.type,
    required List<StudyResource> resources,
  }) : resources = List.unmodifiable(resources);

  String get name => type.displayName;
}
