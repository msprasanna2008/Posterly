import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'test_helpers.dart';

Future<void> _usePhoneViewport(WidgetTester tester) async {
  tester.view.physicalSize = const Size(430, 932);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

void main() {
  testWidgets('home dashboard shows welcome, progress and shortcuts',
      (tester) async {
    await _usePhoneViewport(tester);
    await pumpPosterly(tester);

    expect(find.text('Welcome to Posterly'), findsOneWidget);
    expect(find.byKey(const Key('reading-progress-label')), findsOneWidget);
    expect(find.text('0 of 4 viewed'), findsOneWidget);
    expect(find.byKey(const Key('home-library-shortcut')), findsOneWidget);
    expect(find.byKey(const Key('home-quiz-shortcut')), findsOneWidget);
    expect(find.byKey(const Key('home-reference-shortcut')), findsOneWidget);

    await tester.scrollUntilVisible(
      find.byKey(const Key('topic-card-fire-evacuation')),
      200,
    );
    expect(find.text('Featured safety topics'), findsOneWidget);
    expect(find.byKey(const Key('topic-card-fire-evacuation')), findsOneWidget);
  });

  testWidgets('bottom navigation switches between all four tabs',
      (tester) async {
    await _usePhoneViewport(tester);
    await pumpPosterly(tester);

    await tester.tap(find.text('Library'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('library-search-field')), findsOneWidget);

    await tester.tap(find.text('Quiz'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('quiz-prompt')), findsOneWidget);

    await tester.tap(find.text('Saved'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('saved-empty-state')), findsOneWidget);

    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    expect(find.text('Welcome to Posterly'), findsOneWidget);
  });

  testWidgets('home shortcuts open library, quiz, quick reference and about',
      (tester) async {
    await _usePhoneViewport(tester);
    await pumpPosterly(tester);

    await tester.ensureVisible(find.byKey(const Key('home-library-shortcut')));
    await tester.tap(find.byKey(const Key('home-library-shortcut')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('library-search-field')), findsOneWidget);

    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('home-quiz-shortcut')));
    await tester.tap(find.byKey(const Key('home-quiz-shortcut')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('quiz-prompt')), findsOneWidget);

    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('home-reference-shortcut')));
    await tester.tap(find.byKey(const Key('home-reference-shortcut')));
    await tester.pumpAndSettle();
    expect(find.text('Quick reference'), findsOneWidget);
    expect(find.byKey(const Key('reference-fire-evacuation')), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.byKey(const Key('home-about-shortcut')),
      200,
    );
    await tester.tap(find.byKey(const Key('home-about-shortcut')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('about-app-name')), findsOneWidget);
    expect(find.textContaining('com.example.posterly'), findsOneWidget);
  });

  testWidgets('settings changes theme and opens about',
      (tester) async {
    await _usePhoneViewport(tester);
    final controller = await pumpPosterly(tester);

    await tester.tap(find.byKey(const Key('home-settings-button')));
    await tester.pumpAndSettle();
    expect(find.text('Appearance'), findsOneWidget);
    expect(find.byKey(const Key('theme-option-system')), findsOneWidget);

    await tester.tap(find.byKey(const Key('theme-option-dark')));
    await tester.pumpAndSettle();
    expect(controller.themeMode, ThemeMode.dark);
    expect(
      Theme.of(tester.element(find.text('Appearance'))).brightness,
      Brightness.dark,
    );

    await tester.tap(find.byKey(const Key('theme-option-light')));
    await tester.pumpAndSettle();
    expect(controller.themeMode, ThemeMode.light);
    expect(
      Theme.of(tester.element(find.text('Appearance'))).brightness,
      Brightness.light,
    );

    await tester.tap(find.byKey(const Key('theme-option-system')));
    await tester.pumpAndSettle();
    expect(controller.themeMode, ThemeMode.system);

    await tester.scrollUntilVisible(
      find.byKey(const Key('settings-about-tile')),
      200,
    );
    await tester.tap(find.byKey(const Key('settings-about-tile')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('about-app-name')), findsOneWidget);
    expect(find.text('Application ID com.example.posterly'), findsOneWidget);
  });

  testWidgets('restores saved theme, bookmarks and reading progress',
      (tester) async {
    await _usePhoneViewport(tester);
    await pumpPosterly(
      tester,
      initialPrefs: {
        'posterly.theme_mode': 'dark',
        'posterly.bookmarks': ['severe-weather'],
        'posterly.viewed_topics': ['fire-evacuation', 'severe-weather'],
      },
    );

    expect(
      Theme.of(tester.element(find.text('Welcome to Posterly'))).brightness,
      Brightness.dark,
    );

    await tester.scrollUntilVisible(
      find.byKey(const Key('reading-progress-label')),
      -200,
    );
    expect(find.text('2 of 4 viewed'), findsOneWidget);

    await tester.tap(find.text('Saved'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('topic-card-severe-weather')), findsOneWidget);
    expect(find.text('1 saved topic'), findsOneWidget);
  });
}
