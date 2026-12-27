import '../lib/model/answer_option.dart';
import '../lib/model/question.dart';
import '../lib/model/quiz.dart';
import '../lib/model/study_resource.dart';
import '../lib/model/subject.dart';

Question sampleQuestion({
  String id = 'q1',
  String correct = 'a',
}) {
  return Question(
    questionId: id,
    questionText: 'Which option is correct?',
    options: [
      AnswerOption(optionId: 'a', optionText: 'Option A'),
      AnswerOption(optionId: 'b', optionText: 'Option B'),
      AnswerOption(optionId: 'c', optionText: 'Option C'),
    ],
    correctOptionId: correct,
  );
}

Quiz sampleQuiz() {
  return Quiz(
    quizId: 'quiz1',
    title: 'Basic Science Quiz',
    questions: [
      sampleQuestion(id: 'q1', correct: 'a'),
      sampleQuestion(id: 'q2', correct: 'b'),
    ],
  );
}

List<Subject> sampleSubjects() {
  final quiz = sampleQuiz();

  return [
    Subject(
      type: SubjectType.mathematics,
      resources: [
        StudyResource(
          resourceId: 'mathematics-paper-2024',
          title: 'Mathematics Past Paper 2024',
          type: ResourceType.pastExamPaper,
          filePath: 'assets/pdfs/mathematics/past_paper_2024.pdf',
          answerKeyPath: 'assets/pdfs/mathematics/answer_key_2024.pdf',
          quiz: quiz,
        ),
        StudyResource(
          resourceId: 'mathematics-book',
          title: 'Grade 12 Mathematics Textbook',
          type: ResourceType.textbook,
          filePath: 'assets/pdfs/mathematics/textbook.pdf',
        ),
      ],
    ),
    Subject(
      type: SubjectType.biology,
      resources: [],
    ),
    Subject(
      type: SubjectType.chemistry,
      resources: [],
    ),
  ];
}
