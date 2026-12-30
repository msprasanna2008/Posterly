import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'test_helpers.dart';

void main() {
  testWidgets('topic details show guidance, update progress and support bookmarks',
      (tester) async {
    tester.view.physicalSize = const Size(430, 932);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final controller = await pumpPosterly(tester);

    await tester.tap(find.text('Library'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Fire Evacuation'));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('section-overview')), findsOneWidget);
    expect(find.byKey(const Key('section-preparation-steps')), findsOneWidget);
    expect(find.byKey(const Key('section-response-guidance')), findsOneWidget);
    expect(find.byKey(const Key('section-examples')), findsOneWidget);
    expect(find.text('Know two ways out'), findsOneWidget);
    expect(find.text('Raise the alarm'), findsOneWidget);
    expect(find.text('Kitchen oil fire'), findsOneWidget);

    expect(controller.isViewed('fire-evacuation'), isTrue);
    expect(controller.viewedCount, 1);
    expect(controller.readingProgress, closeTo(0.25, 0.0001));

    await tester.tap(find.byKey(const Key('detail-bookmark-button')));
    await tester.pumpAndSettle();
    expect(controller.isBookmarked('fire-evacuation'), isTrue);

    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Saved'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('topic-card-fire-evacuation')), findsOneWidget);

    await tester.tap(find.byKey(const Key('bookmark-fire-evacuation')));
    await tester.pumpAndSettle();
    expect(controller.isBookmarked('fire-evacuation'), isFalse);
    expect(find.byKey(const Key('saved-empty-state')), findsOneWidget);

    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.byKey(const Key('reading-progress-label')),
      -200,
    );
    expect(find.text('1 of 4 viewed'), findsOneWidget);
    expect(find.byKey(const Key('reading-progress-label')), findsOneWidget);
  });

  testWidgets('saved tab empty state navigates to the library',
      (tester) async {
    await pumpPosterly(tester);

    await tester.tap(find.text('Saved'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('saved-empty-state')), findsOneWidget);
    expect(find.text('No saved topics yet'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Browse library'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('library-search-field')), findsOneWidget);
  });
}
