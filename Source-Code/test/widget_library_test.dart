import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'test_helpers.dart';

void main() {
  testWidgets('search, clear and category filters update the library',
      (tester) async {
    tester.view.physicalSize = const Size(480, 932);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await pumpPosterly(tester);
    await tester.tap(find.text('Library'));
    await tester.pumpAndSettle();

    expect(find.text('Showing 4 topics'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('library-search-field')),
      'lightning',
    );
    await tester.pumpAndSettle();
    expect(find.text('Showing 1 topic'), findsOneWidget);
    expect(find.byKey(const Key('topic-card-severe-weather')), findsOneWidget);
    expect(find.byKey(const Key('topic-card-fire-evacuation')), findsNothing);
    expect(find.byKey(const Key('clear-search-button')), findsOneWidget);

    await tester.tap(find.byKey(const Key('clear-search-button')));
    await tester.pumpAndSettle();
    expect(find.text('Showing 4 topics'), findsOneWidget);
    expect(find.byKey(const Key('clear-search-button')), findsNothing);

    final firstAidChip = find.byKey(const Key('category-First Aid'));
    await tester.ensureVisible(firstAidChip);
    await tester.pumpAndSettle();
    await tester.tap(firstAidChip);
    await tester.pumpAndSettle();
    expect(find.text('Showing 1 topic'), findsOneWidget);
    expect(
      find.byKey(const Key('topic-card-first-aid-awareness')),
      findsOneWidget,
    );

    await tester.enterText(
      find.byKey(const Key('library-search-field')),
      'zzzz',
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('library-empty-state')), findsOneWidget);
    expect(find.byKey(const Key('clear-search-text-button')), findsOneWidget);

    await tester.tap(find.byKey(const Key('clear-search-text-button')));
    await tester.pumpAndSettle();
    expect(find.text('Showing 4 topics'), findsOneWidget);

    await tester.ensureVisible(find.byKey(const Key('category-all')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('clear-search-button')), findsNothing);
  });

  testWidgets('empty search state has a clear search action', (tester) async {
    tester.view.physicalSize = const Size(480, 932);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await pumpPosterly(tester);
    await tester.tap(find.text('Library'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('library-search-field')),
      'no-such-topic',
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('library-empty-state')), findsOneWidget);
    expect(find.text('No topics found'), findsWidgets);

    await tester.tap(find.widgetWithText(FilledButton, 'Clear search').last);
    await tester.pumpAndSettle();
    expect(find.text('Showing 4 topics'), findsOneWidget);
    expect(find.byKey(const Key('library-empty-state')), findsNothing);
  });
}
