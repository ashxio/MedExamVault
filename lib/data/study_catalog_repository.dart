import 'dart:convert';
import 'package:flutter/services.dart';
import '../model/answer_option.dart';
import '../model/question.dart';
import '../model/quiz.dart';
import '../model/study_resource.dart';
import '../model/subject.dart';

class StudyCatalogRepository {
  static const _catalogAssetPath = 'assets/catalog/resources.json';

  final AssetBundle? _assetBundle;

  const StudyCatalogRepository({AssetBundle? assetBundle})
      : _assetBundle = assetBundle;

  Future<List<Subject>> loadSubjects() async {
    final catalogData = _asObject(
      await _loadJson(_catalogAssetPath),
      'Catalog file $_catalogAssetPath',
    );
    final subjectData = _asList(
      catalogData['subjects'],
      'subjects in $_catalogAssetPath',
    );
    final subjects = await Future.wait(
      subjectData.map(_parseSubject),
    );

    final subjectTypes = subjects.map((subject) => subject.type).toSet();
    if (subjectTypes.length != subjects.length) {
      throw const FormatException(
        'The resource catalog contains duplicate subjects.',
      );
    }

    final resourceIds = <String>{};
    for (final subject in subjects) {
      for (final resource in subject.resources) {
        if (!resourceIds.add(resource.resourceId)) {
          throw FormatException(
            'Duplicate resource ID "${resource.resourceId}" in catalog.',
          );
        }
      }
    }

    return List.unmodifiable(subjects);
  }

  Future<Subject> _parseSubject(Object? value) async {
    final data = _asObject(value, 'Subject');
    final typeName = _requiredString(data, 'type', 'Subject');
    final type = _parseSubjectType(typeName);
    final resourceData = _asList(
      data['resources'],
      'resources for ${type.name}',
    );
    final resources = await Future.wait(
      resourceData.map(_parseResource),
    );

    return Subject(type: type, resources: resources);
  }

  Future<StudyResource> _parseResource(Object? value) async {
    final data = _asObject(value, 'Resource');
    final resourceId = _requiredString(data, 'resourceId', 'Resource');
    final resourceTypeName = _requiredString(data, 'type', resourceId);
    final resourceType = _parseResourceType(resourceTypeName);
    final quizPath = _optionalString(data, 'quizPath', resourceId);
    final quiz = quizPath == null ? null : await _parseQuiz(quizPath);

    return StudyResource(
      resourceId: resourceId,
      title: _requiredString(data, 'title', resourceId),
      type: resourceType,
      filePath: _requiredString(data, 'filePath', resourceId),
      answerKeyPath: _optionalString(data, 'answerKeyPath', resourceId),
      quiz: quiz,
    );
  }

  Future<Quiz> _parseQuiz(String assetPath) async {
    final data = _asObject(
      await _loadJson(assetPath),
      'Quiz file $assetPath',
    );
    final questionData = _asList(
      data['questions'],
      'questions in $assetPath',
    );
    final questions =
        questionData.map((value) => _parseQuestion(value, assetPath)).toList();

    return Quiz(
      quizId: _requiredString(data, 'quizId', assetPath),
      title: _requiredString(data, 'title', assetPath),
      questions: questions,
    );
  }

  Question _parseQuestion(Object? value, String assetPath) {
    final data = _asObject(value, 'Question in $assetPath');
    final questionId = _requiredString(data, 'questionId', assetPath);
    final optionData = _asList(
      data['options'],
      'options for $questionId in $assetPath',
    );
    final options = optionData.map((value) {
      final option = _asObject(value, 'Option for $questionId');
      return AnswerOption(
        optionId: _requiredString(option, 'optionId', questionId),
        optionText: _requiredString(option, 'optionText', questionId),
      );
    }).toList();

    return Question(
      questionId: questionId,
      questionText: _requiredString(data, 'questionText', questionId),
      options: options,
      correctOptionId: _requiredString(data, 'correctOptionId', questionId),
    );
  }

  Future<Object?> _loadJson(String assetPath) async {
    final source = await (_assetBundle ?? rootBundle).loadString(assetPath);
    try {
      return jsonDecode(source);
    } on FormatException catch (error) {
      throw FormatException('Invalid JSON in $assetPath: ${error.message}');
    }
  }

  Map<String, dynamic> _asObject(Object? value, String context) {
    if (value is Map<String, dynamic>) {
      return value;
    }
    throw FormatException('$context must be a JSON object.');
  }

  List<Object?> _asList(Object? value, String context) {
    if (value is List<Object?>) {
      return value;
    }
    throw FormatException('$context must be a JSON array.');
  }

  String _requiredString(
    Map<String, dynamic> data,
    String key,
    String context,
  ) {
    final value = data[key];
    if (value is String && value.trim().isNotEmpty) {
      return value.trim();
    }
    throw FormatException('$context.$key must be a non-empty string.');
  }

  String? _optionalString(
    Map<String, dynamic> data,
    String key,
    String context,
  ) {
    final value = data[key];
    if (value == null) {
      return null;
    }
    if (value is String && value.trim().isNotEmpty) {
      return value.trim();
    }
    throw FormatException('$context.$key must be a non-empty string when set.');
  }

  SubjectType _parseSubjectType(String value) {
    switch (value) {
      case 'mathematics':
        return SubjectType.mathematics;
      case 'biology':
        return SubjectType.biology;
      case 'chemistry':
        return SubjectType.chemistry;
      default:
        throw FormatException('Unknown subject type "$value".');
    }
  }

  ResourceType _parseResourceType(String value) {
    switch (value) {
      case 'pastExamPaper':
        return ResourceType.pastExamPaper;
      case 'practicePaper':
        return ResourceType.practicePaper;
      case 'textbook':
        return ResourceType.textbook;
      default:
        throw FormatException('Unknown resource type "$value".');
    }
  }
}
