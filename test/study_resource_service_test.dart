import 'package:flutter_test/flutter_test.dart';
import '../lib/model/subject.dart';
import '../lib/service/study_resource_service.dart';
import 'test_data.dart';

void main() {
  group('StudyResourceService', () {
    late StudyResourceService service;
    setUp(() {
      service = StudyResourceService(subjects: sampleSubjects());
    });

    test('returns all available subjects', () {
      final subjects = service.getAvailableSubjects();

      expect(subjects.length, 3);
      expect(
        subjects.map((subject) => subject.name),
        containsAll(['Mathematics', 'Biology', 'Chemistry']),
      );
    });

    test('returns resources for an existing subject', () {
      final resources = service.getResourcesBySubject(SubjectType.mathematics);

      expect(resources.length, 2);
      expect(resources.first.resourceId, 'mathematics-paper-2024');
    });

    test('returns an empty list when a subject has no resources', () {
      final resources = service.getResourcesBySubject(SubjectType.biology);
      expect(resources, isEmpty);
    });

    test('throws an error for a subject that does not exist', () {
      final limitedService = StudyResourceService(
        subjects: sampleSubjects().take(2).toList(),
      );
      expect(
        () => limitedService.getResourcesBySubject(
          SubjectType.chemistry,
        ),
        throwsArgumentError,
      );
    });

    test('finds a resource by its ID', () {
      final resource = service.getResourceById('mathematics-book');
      expect(resource.title, 'Grade 12 Mathematics Textbook');
    });

    test('throws an error for a resource that does not exist', () {
      expect(
        () => service.getResourceById('missing-resource'),
        throwsArgumentError,
      );
    });
  });
}
