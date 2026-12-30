import 'dart:convert';

String _requireString(Map<String, dynamic> json, String key, String path) {
  final value = json[key];
  if (value is! String || value.trim().isEmpty) {
    throw FormatException('$path.$key must be a non-empty string.');
  }
  return value.trim();
}

bool _optionalBool(Map<String, dynamic> json, String key) {
  final value = json[key];
  return value is bool ? value : false;
}

List<String> _requireStringList(
  Map<String, dynamic> json,
  String key,
  String path, {
  bool allowEmpty = true,
}) {
  final value = json[key];
  if (value is! List) {
    throw FormatException('$path.$key must be a list of strings.');
  }
  final result = <String>[];
  for (var i = 0; i < value.length; i++) {
    final entry = value[i];
    if (entry is! String || entry.trim().isEmpty) {
      throw FormatException('$path.$key[$i] must be a non-empty string.');
    }
    result.add(entry.trim());
  }
  if (!allowEmpty && result.isEmpty) {
    throw FormatException('$path.$key must not be empty.');
  }
  return result;
}

List<Map<String, dynamic>> _requireObjectList(
  Map<String, dynamic> json,
  String key,
  String path,
) {
  final value = json[key];
  if (value is! List) {
    throw FormatException('$path.$key must be a list.');
  }
  final result = <Map<String, dynamic>>[];
  for (var i = 0; i < value.length; i++) {
    final entry = value[i];
    if (entry is! Map) {
      throw FormatException('$path.$key[$i] must be an object.');
    }
    result.add(Map<String, dynamic>.from(entry));
  }
  return result;
}

/// A single numbered preparation or response step.
class GuidanceStep {
  const GuidanceStep({required this.title, required this.detail});

  final String title;
  final String detail;

  factory GuidanceStep.fromJson(Map<String, dynamic> json, String path) {
    return GuidanceStep(
      title: _requireString(json, 'title', path),
      detail: _requireString(json, 'detail', path),
    );
  }

  Map<String, dynamic> toJson() => {'title': title, 'detail': detail};
}

/// A worked real-life scenario shown on the topic detail screen.
class TopicExample {
  const TopicExample({required this.title, required this.description});

  final String title;
  final String description;

  factory TopicExample.fromJson(Map<String, dynamic> json, String path) {
    return TopicExample(
      title: _requireString(json, 'title', path),
      description: _requireString(json, 'description', path),
    );
  }

  Map<String, dynamic> toJson() => {'title': title, 'description': description};
}

/// A complete safety topic: explanation, preparation, response and examples.
class SafetyTopic {
  const SafetyTopic({
    required this.id,
    required this.title,
    required this.category,
    required this.summary,
    required this.icon,
    required this.overview,
    required this.preparationSteps,
    required this.responseSteps,
    required this.examples,
    required this.quickReference,
    this.featured = false,
  });

  final String id;
  final String title;
  final String category;
  final String summary;
  final String icon;
  final String overview;
  final bool featured;
  final List<GuidanceStep> preparationSteps;
  final List<GuidanceStep> responseSteps;
  final List<TopicExample> examples;
  final List<String> quickReference;

  factory SafetyTopic.fromJson(Map<String, dynamic> json, String path) {
    final rawPreparation = _requireObjectList(
      json,
      'preparationSteps',
      path,
    );
    final rawResponse = _requireObjectList(json, 'responseSteps', path);
    final rawExamples = _requireObjectList(json, 'examples', path);
    return SafetyTopic(
      id: _requireString(json, 'id', path),
      title: _requireString(json, 'title', path),
      category: _requireString(json, 'category', path),
      summary: _requireString(json, 'summary', path),
      icon: _requireString(json, 'icon', path),
      overview: _requireString(json, 'overview', path),
      featured: _optionalBool(json, 'featured'),
      preparationSteps: [
        for (var i = 0; i < rawPreparation.length; i++)
          GuidanceStep.fromJson(
            rawPreparation[i],
            '$path.preparationSteps[$i]',
          ),
      ],
      responseSteps: [
        for (var i = 0; i < rawResponse.length; i++)
          GuidanceStep.fromJson(rawResponse[i], '$path.responseSteps[$i]'),
      ],
      examples: [
        for (var i = 0; i < rawExamples.length; i++)
          TopicExample.fromJson(rawExamples[i], '$path.examples[$i]'),
      ],
      quickReference: _requireStringList(
        json,
        'quickReference',
        path,
        allowEmpty: false,
      ),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'category': category,
    'summary': summary,
    'icon': icon,
    'featured': featured,
    'overview': overview,
    'preparationSteps': [for (final step in preparationSteps) step.toJson()],
    'responseSteps': [for (final step in responseSteps) step.toJson()],
    'examples': [for (final example in examples) example.toJson()],
    'quickReference': quickReference,
  };
}

/// A multiple-choice quiz question linked to a safety topic.
class QuizQuestion {
  const QuizQuestion({
    required this.id,
    required this.topicId,
    required this.prompt,
    required this.options,
    required this.correctIndex,
    required this.explanation,
  });

  final String id;
  final String topicId;
  final String prompt;
  final List<String> options;
  final int correctIndex;
  final String explanation;

  String get correctAnswer => options[correctIndex];

  factory QuizQuestion.fromJson(Map<String, dynamic> json, String path) {
    final options = _requireStringList(json, 'options', path);
    if (options.length < 2) {
      throw FormatException('$path.options must contain at least two choices.');
    }
    final rawCorrectIndex = json['correctIndex'];
    if (rawCorrectIndex is! int) {
      throw FormatException('$path.correctIndex must be an integer.');
    }
    if (rawCorrectIndex < 0 || rawCorrectIndex >= options.length) {
      throw FormatException(
        '$path.correctIndex must point to one of the options.',
      );
    }
    return QuizQuestion(
      id: _requireString(json, 'id', path),
      topicId: _requireString(json, 'topicId', path),
      prompt: _requireString(json, 'prompt', path),
      options: options,
      correctIndex: rawCorrectIndex,
      explanation: _requireString(json, 'explanation', path),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'topicId': topicId,
    'prompt': prompt,
    'options': options,
    'correctIndex': correctIndex,
    'explanation': explanation,
  };
}

/// Parses the bundled JSON payload into validated topics and quiz questions.
class ContentBundle {
  const ContentBundle({required this.topics, required this.quizQuestions});

  final List<SafetyTopic> topics;
  final List<QuizQuestion> quizQuestions;

  factory ContentBundle.fromJson(Map<String, dynamic> json) {
    final rawTopics = _requireObjectList(json, 'topics', 'content');
    final rawQuestions = _requireObjectList(json, 'quizQuestions', 'content');
    if (rawTopics.isEmpty) {
      throw const FormatException('content.topics must not be empty.');
    }
    if (rawQuestions.isEmpty) {
      throw const FormatException('content.quizQuestions must not be empty.');
    }

    final topics = <SafetyTopic>[];
    final topicIds = <String>{};
    for (var i = 0; i < rawTopics.length; i++) {
      final topic = SafetyTopic.fromJson(
        rawTopics[i],
        'content.topics[$i]',
      );
      if (!topicIds.add(topic.id)) {
        throw FormatException('Duplicate topic id "${topic.id}".');
      }
      topics.add(topic);
    }

    final questions = <QuizQuestion>[];
    final questionIds = <String>{};
    for (var i = 0; i < rawQuestions.length; i++) {
      final question = QuizQuestion.fromJson(
        rawQuestions[i],
        'content.quizQuestions[$i]',
      );
      if (!questionIds.add(question.id)) {
        throw FormatException('Duplicate quiz question id "${question.id}".');
      }
      if (!topicIds.contains(question.topicId)) {
        throw FormatException(
          'Quiz question "${question.id}" refers to unknown topic '
          '"${question.topicId}".',
        );
      }
      questions.add(question);
    }

    return ContentBundle(topics: topics, quizQuestions: questions);
  }

  /// Categories in the order they first appear in the content file.
  List<String> get categories {
    final seen = <String>{};
    final result = <String>[];
    for (final topic in topics) {
      if (seen.add(topic.category)) {
        result.add(topic.category);
      }
    }
    return result;
  }

  List<SafetyTopic> get featuredTopics =>
      topics.where((topic) => topic.featured).toList(growable: false);

  SafetyTopic? topicById(String id) {
    for (final topic in topics) {
      if (topic.id == id) {
        return topic;
      }
    }
    return null;
  }

  /// Searches topics by query and optional category. An empty query or a
  /// `null` category means "no filter".
  List<SafetyTopic> search({String query = '', String? category}) {
    final needle = query.trim().toLowerCase();
    return topics.where((topic) {
      if (category != null && category.isNotEmpty &&
          topic.category != category) {
        return false;
      }
      if (needle.isEmpty) {
        return true;
      }
      final haystack = <String>[
        topic.title,
        topic.category,
        topic.summary,
        topic.overview,
        for (final step in topic.preparationSteps) '${step.title} ${step.detail}',
        for (final step in topic.responseSteps) '${step.title} ${step.detail}',
        for (final example in topic.examples) '${example.title} ${example.description}',
        ...topic.quickReference,
      ].join(' ').toLowerCase();
      return haystack.contains(needle);
    }).toList(growable: false);
  }
}

/// Convenience helper used when loading content from bundled assets.
ContentBundle parseContentJson(String source) {
  final dynamic decoded;
  try {
    decoded = jsonDecode(source);
  } on FormatException {
    throw const FormatException('The bundled content is not valid JSON.');
  }
  if (decoded is! Map) {
    throw const FormatException('The bundled content must be a JSON object.');
  }
  return ContentBundle.fromJson(Map<String, dynamic>.from(decoded));
}
