import 'package:flutter_test/flutter_test.dart';
import 'package:posterly/data/content_repository.dart';
import 'package:posterly/models/safety_topic.dart';

import 'test_helpers.dart';

Map<String, dynamic> _minimalContent() => {
  'topics': [
    {
      'id': 'topic-a',
      'title': 'Topic A',
      'category': 'Category A',
      'summary': 'Summary A',
      'icon': 'fire',
      'overview': 'Overview A',
      'preparationSteps': [
        {'title': 'Prep', 'detail': 'Prepare something'},
      ],
      'responseSteps': [
        {'title': 'Respond', 'detail': 'Respond safely'},
      ],
      'examples': [
        {'title': 'Example', 'description': 'Something happened'},
      ],
      'quickReference': ['Do the safe thing'],
    },
  ],
  'quizQuestions': [
    {
      'id': 'q1',
      'topicId': 'topic-a',
      'prompt': 'Safe choice?',
      'options': ['Yes', 'No'],
      'correctIndex': 0,
      'explanation': 'Yes is safe.',
    },
  ],
};

void main() {
  group('Bundled content', () {
    test('parses into four topics and twelve quiz questions', () {
      final bundle = parseContentJson(loadContentSource());

      expect(bundle.topics, hasLength(4));
      expect(bundle.quizQuestions, hasLength(12));
      expect(bundle.topics.map((topic) => topic.id), [
        'fire-evacuation',
        'severe-weather',
        'first-aid-awareness',
        'emergency-contacts',
      ]);
      expect(bundle.categories, [
        'Fire Safety',
        'Severe Weather',
        'First Aid',
        'Emergency Contacts',
      ]);
      expect(bundle.featuredTopics, hasLength(3));

      for (final topic in bundle.topics) {
        expect(topic.preparationSteps, isNotEmpty);
        expect(topic.responseSteps, isNotEmpty);
        expect(topic.examples, isNotEmpty);
        expect(topic.quickReference, isNotEmpty);
      }

      for (final question in bundle.quizQuestions) {
        expect(question.options.length, greaterThanOrEqualTo(2));
        expect(question.correctIndex, inInclusiveRange(0, question.options.length - 1));
        expect(bundle.topicById(question.topicId), isNotNull);
        expect(question.explanation, isNotEmpty);
      }
    });

    test('loads through the real asset bundle', () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      final bundle = await ContentRepository().load();
      expect(bundle.topics, hasLength(4));
      expect(bundle.quizQuestions, hasLength(12));
    });
  });

  group('ContentRepository errors', () {
    test('maps unreadable assets to a helpful exception', () async {
      final repository = ContentRepository(
        loader: (_) async => throw Exception('missing asset'),
      );
      await expectLater(
        repository.load(),
        throwsA(
          isA<ContentFormatException>().having(
            (error) => error.message,
            'message',
            contains('could not be read'),
          ),
        ),
      );
    });

    test('maps malformed JSON to a helpful exception', () async {
      final repository = ContentRepository(
        loader: (_) async => '{not valid json',
      );
      await expectLater(
        repository.load(),
        throwsA(
          isA<ContentFormatException>().having(
            (error) => error.message,
            'message',
            contains('not valid JSON'),
          ),
        ),
      );
    });

    test('rejects a non-object JSON payload', () async {
      final repository = ContentRepository(loader: (_) async => '[1, 2, 3]');
      await expectLater(
        repository.load(),
        throwsA(isA<ContentFormatException>()),
      );
    });
  });

  group('Content validation', () {
    test('rejects missing topics', () {
      final json = _minimalContent()..remove('topics');
      expect(
        () => ContentBundle.fromJson(json),
        throwsA(
          isA<FormatException>().having(
            (error) => error.message,
            'message',
            contains('topics'),
          ),
        ),
      );
    });

    test('rejects empty topic lists', () {
      final json = _minimalContent()..['topics'] = <dynamic>[];
      expect(() => ContentBundle.fromJson(json), throwsFormatException);
    });

    test('rejects duplicate topic ids', () {
      final json = _minimalContent();
      final topics = (json['topics'] as List).cast<Map<String, dynamic>>();
      json['topics'] = <dynamic>[
        ...topics,
        Map<String, dynamic>.from(topics.first),
      ];
      expect(
        () => ContentBundle.fromJson(json),
        throwsA(
          isA<FormatException>().having(
            (error) => error.message,
            'message',
            contains('Duplicate topic id'),
          ),
        ),
      );
    });

    test('rejects a correctIndex outside the options', () {
      final json = _minimalContent();
      final questions = json['quizQuestions'] as List<dynamic>;
      (questions.first as Map<String, dynamic>)['correctIndex'] = 5;
      expect(
        () => ContentBundle.fromJson(json),
        throwsA(
          isA<FormatException>().having(
            (error) => error.message,
            'message',
            contains('correctIndex'),
          ),
        ),
      );
    });

    test('rejects a non-integer correctIndex', () {
      final json = _minimalContent();
      final questions = json['quizQuestions'] as List<dynamic>;
      (questions.first as Map<String, dynamic>)['correctIndex'] = '0';
      expect(() => ContentBundle.fromJson(json), throwsFormatException);
    });

    test('rejects a question that needs at least two options', () {
      final json = _minimalContent();
      final questions = json['quizQuestions'] as List<dynamic>;
      (questions.first as Map<String, dynamic>)['options'] = ['Only one'];
      expect(() => ContentBundle.fromJson(json), throwsFormatException);
    });

    test('rejects a question pointing to an unknown topic', () {
      final json = _minimalContent();
      final questions = json['quizQuestions'] as List<dynamic>;
      (questions.first as Map<String, dynamic>)['topicId'] = 'missing';
      expect(
        () => ContentBundle.fromJson(json),
        throwsA(
          isA<FormatException>().having(
            (error) => error.message,
            'message',
            contains('unknown topic'),
          ),
        ),
      );
    });

    test('rejects duplicate question ids', () {
      final json = _minimalContent();
      final questions =
          (json['quizQuestions'] as List).cast<Map<String, dynamic>>();
      json['quizQuestions'] = <dynamic>[
        ...questions,
        Map<String, dynamic>.from(questions.first),
      ];
      expect(
        () => ContentBundle.fromJson(json),
        throwsA(
          isA<FormatException>().having(
            (error) => error.message,
            'message',
            contains('Duplicate quiz question id'),
          ),
        ),
      );
    });

    test('rejects empty required strings', () {
      final json = _minimalContent();
      final topics = json['topics'] as List<dynamic>;
      (topics.first as Map<String, dynamic>)['summary'] = '   ';
      expect(() => ContentBundle.fromJson(json), throwsFormatException);
    });
  });

  group('Topic search', () {
    late ContentBundle bundle;

    setUp(() {
      bundle = parseContentJson(loadContentSource());
    });

    test('matches content case-insensitively', () {
      final results = bundle.search(query: 'LIGHTNING');
      expect(results.map((topic) => topic.id), ['severe-weather']);
    });

    test('filters by category', () {
      final results = bundle.search(category: 'First Aid');
      expect(results.map((topic) => topic.id), ['first-aid-awareness']);
    });

    test('combines query and category', () {
      expect(bundle.search(query: 'lightning', category: 'Fire Safety'), isEmpty);
      expect(
        bundle.search(query: 'lightning', category: 'Severe Weather'),
        hasLength(1),
      );
    });

    test('returns everything for empty filters', () {
      expect(bundle.search(), hasLength(4));
      expect(bundle.search(query: '  ', category: ''), hasLength(4));
    });

    test('returns nothing for an unmatched query', () {
      expect(bundle.search(query: 'zzzz-nothing'), isEmpty);
    });
  });
}
