import '../model/study_resource.dart';
import '../model/subject.dart';

class StudyResourceService {
  final List<Subject> _subjects;

  StudyResourceService({
    required List<Subject> subjects,
  }) : _subjects = List.unmodifiable(subjects);

  List<Subject> getAvailableSubjects() {
    return List.unmodifiable(_subjects);
  }

  List<StudyResource> getResourcesBySubject(SubjectType type) {
    final matchingSubjects = _subjects.where(
      (subject) => subject.type == type,
    );

    if (matchingSubjects.isEmpty) {
      throw ArgumentError('Subject does not exist.');
    }

    return matchingSubjects.first.resources;
  }

  StudyResource getResourceById(String resourceId) {
    for (final subject in _subjects) {
      for (final resource in subject.resources) {
        if (resource.resourceId == resourceId) {
          return resource;
        }
      }
    }

    throw ArgumentError('Resource does not exist.');
  }
}


