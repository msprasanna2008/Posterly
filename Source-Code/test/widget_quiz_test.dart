import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:posterly/models/safety_topic.dart';

import 'test_helpers.dart';

Future<void> _answerAll(
  WidgetTester tester,
  ContentBundle bundle, {
  required bool correctly,
}) async {
  final questions = bundle.quizQuestions;
  for (var i = 0; i < questions.length; i++) {
    final question = questions[i];
    final optionIndex = correctly
        ? question.correctIndex
        : (question.correctIndex + 1) % question.options.length;
    final option = find.byKey(Key('quiz-option-${question.id}-$optionIndex'));
    await tester.ensureVisible(option);
    await tester.pumpAndSettle();
    await tester.tap(option);
    await tester.pumpAndSettle();

    if (i < questions.length - 1) {
      await tester.tap(find.byKey(const Key('quiz-next-button')));
      await tester.pumpAndSettle();
    }
  }
}

void main() {
  late ContentBundle bundle;

  setUpAll(() {
    bundle = parseContentJson(loadContentSource());
  });

  testWidgets('perfect quiz run shows feedback, results and retry resets',
      (tester) async {
    tester.view.physicalSize = const Size(430, 932);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await pumpPosterly(tester);
    await tester.tap(find.text('Quiz'));
    await tester.pumpAndSettle();

    expect(find.text('Question 1 of 12'), findsOneWidget);
    expect(find.text('0 answered'), findsOneWidget);

    await _answerAll(tester, bundle, correctly: true);

    final submit = tester.widget<FilledButton>(
      find.byKey(const Key('quiz-submit-button')),
    );
    expect(submit.onPressed, isNotNull);
    expect(find.text('12 answered'), findsOneWidget);

    await tester.tap(find.byKey(const Key('quiz-submit-button')));
    await tester.pumpAndSettle();

    expect(find.text('Perfect score!'), findsOneWidget);
    expect(find.text('12 / 12'), findsOneWidget);
    expect(find.text('100% correct'), findsOneWidget);

    final firstReview = find.byKey(const Key('review-q-fire-1'));
    await tester.scrollUntilVisible(firstReview, 200);
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: firstReview,
        matching: find.text(bundle.quizQuestions.first.explanation),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: firstReview,
        matching: find.text('CORRECT ANSWER'),
      ),
      findsOneWidget,
    );

    await tester.scrollUntilVisible(
      find.byKey(const Key('quiz-retry-button')),
      300,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('quiz-retry-button')));
    await tester.pumpAndSettle();

    expect(find.text('Question 1 of 12'), findsOneWidget);
    expect(find.text('0 answered'), findsOneWidget);
    expect(find.byKey(const Key('quiz-prompt')), findsOneWidget);
  });

  testWidgets('wrong answers show score, missed review and explanations',
      (tester) async {
    tester.view.physicalSize = const Size(430, 932);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await pumpPosterly(tester);
    await tester.tap(find.text('Quiz'));
    await tester.pumpAndSettle();

    await _answerAll(tester, bundle, correctly: false);

    await tester.tap(find.byKey(const Key('quiz-submit-button')));
    await tester.pumpAndSettle();

    expect(find.text('Keep practising'), findsOneWidget);
    expect(find.text('0 / 12'), findsOneWidget);
    expect(find.textContaining('You missed 12 questions'), findsOneWidget);

    final firstReview = find.byKey(const Key('review-q-fire-1'));
    await tester.scrollUntilVisible(firstReview, 200);
    await tester.pumpAndSettle();
    final firstQuestion = bundle.quizQuestions.first;
    expect(
      find.descendant(
        of: firstReview,
        matching: find.text(firstQuestion.correctAnswer),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: firstReview,
        matching: find.text(firstQuestion.explanation),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: firstReview,
        matching: find.text('YOUR ANSWER'),
      ),
      findsOneWidget,
    );

    await tester.scrollUntilVisible(
      find.byKey(const Key('quiz-done-button')),
      300,
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('quiz-retry-button')), findsOneWidget);
  });

  testWidgets('submit stays disabled until every question is answered',
      (tester) async {
    tester.view.physicalSize = const Size(430, 932);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await pumpPosterly(tester);
    await tester.tap(find.text('Quiz'));
    await tester.pumpAndSettle();

    final questions = bundle.quizQuestions;
    for (var i = 0; i < questions.length - 1; i++) {
      final question = questions[i];
      final option = find.byKey(
        Key('quiz-option-${question.id}-${question.correctIndex}'),
      );
      await tester.ensureVisible(option);
      await tester.pumpAndSettle();
      await tester.tap(option);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('quiz-next-button')));
      await tester.pumpAndSettle();
    }

    expect(find.text('Question 12 of 12'), findsOneWidget);
    final disabledSubmit = tester.widget<FilledButton>(
      find.byKey(const Key('quiz-submit-button')),
    );
    expect(disabledSubmit.onPressed, isNull);
    expect(
      find.text('Answer all 12 questions to submit.'),
      findsOneWidget,
    );

    final lastQuestion = questions.last;
    final lastOption = find.byKey(
      Key('quiz-option-${lastQuestion.id}-${lastQuestion.correctIndex}'),
    );
    await tester.ensureVisible(lastOption);
    await tester.pumpAndSettle();
    await tester.tap(lastOption);
    await tester.pumpAndSettle();

    final enabledSubmit = tester.widget<FilledButton>(
      find.byKey(const Key('quiz-submit-button')),
    );
    expect(enabledSubmit.onPressed, isNotNull);
    expect(
      find.text('All questions answered. You can submit the quiz.'),
      findsOneWidget,
    );
  });
}
