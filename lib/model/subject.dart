import 'study_resource.dart';

enum SubjectType {
  math,
  biology,
  chemistry,
}

class Subject {
  final SubjectType type;
  final List<StudyResource> resources;

  Subject({
    required this.type,
    required List<StudyResource> resources,
  }) : resources = List.unmodifiable(resources);
  
  String get name {
    switch (type) {
      case SubjectType.math:
        return 'Mathematics';
      case SubjectType.biology:
        return 'Biology';
      case SubjectType.chemistry:
        return 'Chemistry';
    }
  }
}
