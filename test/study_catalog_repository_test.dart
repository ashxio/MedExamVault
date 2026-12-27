import 'package:flutter_test/flutter_test.dart';

import '../lib/data/study_catalog_repository.dart';
import '../lib/model/subject.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('loads subjects and linked quiz data from bundled JSON assets',
      () async {
    final subjects = await const StudyCatalogRepository().loadSubjects();

    expect(
      subjects.map((subject) => subject.type),
      [
        SubjectType.mathematics,
        SubjectType.biology,
        SubjectType.chemistry,
      ],
    );

    final mathematics = subjects.first;
    final paper = mathematics.resources.first;
    expect(paper.resourceId, 'mathematics-past-2024');
    expect(paper.filePath, 'assets/pdfs/mock_resource.pdf');
    expect(paper.answerKeyPath, 'assets/pdfs/mock_resource.pdf');
    expect(paper.quiz?.questions.length, 5);
    expect(subjects.last.resources, isEmpty);
  });
}
