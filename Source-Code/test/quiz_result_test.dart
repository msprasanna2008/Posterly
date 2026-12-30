import 'package:flutter_test/flutter_test.dart';
import 'package:posterly/models/quiz_result.dart';
import 'package:posterly/models/safety_topic.dart';

import 'test_helpers.dart';

void main() {
  late ContentBundle bundle;

  setUpAll(() {
    bundle = parseContentJson(loadContentSource());
  });

  test('perfect attempt scores full marks', () {
    final questions = bundle.quizQuestions;
    final answers = {
      for (final question in questions) question.id: question.correctIndex,
    };
    final result = QuizResult(questions: questions, answers: answers);

    expect(result.total, 12);
    expect(result.score, 12);
    expect(result.answeredCount, 12);
    expect(result.fraction, 1.0);
    expect(result.missedQuestions, isEmpty);
    expect(result.correctQuestions, hasLength(12));
    expect(result.headline, 'Perfect score!');
  });

  test('mixed attempt reports score and missed questions', () {
    final questions = bundle.quizQuestions;
    final answers = <String, int>{};
    for (var i = 0; i < questions.length; i++) {
      final question = questions[i];
      answers[question.id] = i < 3
          ? question.correctIndex
          : (question.correctIndex + 1) % question.options.length;
    }
    final result = QuizResult(questions: questions, answers: answers);

    expect(result.score, 3);
    expect(result.fraction, closeTo(0.25, 0.0001));
    expect(result.missedQuestions, hasLength(9));
    expect(result.correctQuestions, hasLength(3));
    expect(result.headline, 'Keep practising');
    expect(result.isCorrect(questions.first), isTrue);
    expect(result.isCorrect(questions.last), isFalse);
    expect(
      result.selectedFor(questions.last),
      (questions.last.correctIndex + 1) % questions.last.options.length,
    );
  });

  test('unanswered questions count as missed', () {
    final questions = bundle.quizQuestions;
    final result = QuizResult(
      questions: questions,
      answers: {questions.first.id: questions.first.correctIndex},
    );

    expect(result.answeredCount, 1);
    expect(result.score, 1);
    expect(result.isAnswered(questions.first), isTrue);
    expect(result.isAnswered(questions[1]), isFalse);
    expect(result.selectedFor(questions[1]), isNull);
    expect(result.missedQuestions, hasLength(questions.length - 1));
  });

  test('empty attempts are handled gracefully', () {
    final result = QuizResult(questions: const [], answers: const {});
    expect(result.total, 0);
    expect(result.score, 0);
    expect(result.fraction, 0);
    expect(result.headline, 'No questions available');
  });

  test('headline thresholds give encouraging feedback', () {
    List<QuizQuestion> questions(int count) => [
      for (var i = 0; i < count; i++)
        QuizQuestion(
          id: 'q$i',
          topicId: 't',
          prompt: 'Prompt $i',
          options: const ['A', 'B'],
          correctIndex: 0,
          explanation: 'Because A',
        ),
    ];
    Map<String, int> attempt(List<QuizQuestion> qs, int correctCount) => {
      for (var i = 0; i < qs.length; i++)
        qs[i].id: i < correctCount ? 0 : 1,
    };

    final excellentQs = questions(10);
    final excellent = QuizResult(
      questions: excellentQs,
      answers: attempt(excellentQs, 8),
    );
    expect(excellent.score, 8);
    expect(excellent.headline, 'Excellent work!');

    final goodQs = questions(10);
    final good = QuizResult(
      questions: goodQs,
      answers: attempt(goodQs, 5),
    );
    expect(good.headline, 'Good effort!');
  });

  test('result answers map is unmodifiable', () {
    final result = QuizResult(
      questions: bundle.quizQuestions,
      answers: const {},
    );
    expect(
      () => result.answers['x'] = 1,
      throwsUnsupportedError,
    );
  });
}
