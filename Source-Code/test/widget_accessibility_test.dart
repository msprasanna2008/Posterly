import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'test_helpers.dart';

void main() {
  testWidgets('topic cards expose screen reader labels and large targets',
      (tester) async {
    tester.view.physicalSize = const Size(430, 932);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final handle = tester.ensureSemantics();
    await pumpPosterly(tester);

    await tester.tap(find.text('Library'));
    await tester.pumpAndSettle();

    expect(
      find.bySemanticsLabel(RegExp('Fire Evacuation\\. Fire Safety')),
      findsOneWidget,
    );
    expect(find.byTooltip('Save Fire Evacuation'), findsOneWidget);

    final bookmarkSize = tester.getSize(
      find.byKey(const Key('bookmark-fire-evacuation')),
    );
    expect(bookmarkSize.width, greaterThanOrEqualTo(48));
    expect(bookmarkSize.height, greaterThanOrEqualTo(48));

    handle.dispose();
  });

  testWidgets('home and library tolerate large text scaling',
      (tester) async {
    tester.view.physicalSize = const Size(430, 932);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2.0;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await pumpPosterly(tester);
    expect(tester.takeException(), isNull);
    expect(find.text('Welcome to Posterly'), findsOneWidget);

    await tester.tap(find.text('Library'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.byKey(const Key('library-search-field')), findsOneWidget);

    await tester.tap(find.text('Saved'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.byKey(const Key('saved-empty-state')), findsOneWidget);
  });

  testWidgets('narrow phone layout renders without overflow',
      (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await pumpPosterly(tester);
    expect(tester.takeException(), isNull);
    expect(find.text('Welcome to Posterly'), findsOneWidget);

    await tester.tap(find.text('Library'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.byKey(const Key('library-search-field')), findsOneWidget);
  });
}
