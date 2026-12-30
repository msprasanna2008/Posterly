import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:posterly/data/content_repository.dart';
import 'package:posterly/data/storage_service.dart';

import 'test_helpers.dart';

class _FlakyStorage implements AppStorage {
  bool failWrites = true;
  bool failRead = false;
  Set<String> bookmarks = <String>{};

  @override
  Future<StoredState> read() async {
    if (failRead) {
      throw const StorageException('read failed');
    }
    return StoredState(bookmarks: bookmarks);
  }

  @override
  Future<void> saveBookmarks(Set<String> ids) async {
    if (failWrites) {
      throw const StorageException('write failed');
    }
    bookmarks = Set<String>.from(ids);
  }

  @override
  Future<void> saveViewedTopics(Set<String> ids) async {
    if (failWrites) {
      throw const StorageException('write failed');
    }
  }

  @override
  Future<void> saveThemeMode(ThemeMode mode) async {
    if (failWrites) {
      throw const StorageException('write failed');
    }
  }
}

void main() {
  testWidgets('invalid content shows an error with a working retry',
      (tester) async {
    var shouldFail = true;
    final repository = ContentRepository(
      loader: (_) async => shouldFail ? '{broken' : loadContentSource(),
    );
    await pumpPosterly(tester, repository: repository);

    expect(find.text('Could not load safety content'), findsOneWidget);
    expect(find.textContaining('invalid'), findsOneWidget);
    expect(find.byKey(const Key('error-retry-button')), findsOneWidget);

    shouldFail = false;
    await tester.tap(find.byKey(const Key('error-retry-button')));
    await tester.pumpAndSettle();

    expect(find.text('Welcome to Posterly'), findsOneWidget);
    expect(find.text('Could not load safety content'), findsNothing);
  });

  testWidgets('storage write failure shows a banner and retry succeeds',
      (tester) async {
    tester.view.physicalSize = const Size(430, 932);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final storage = _FlakyStorage();
    await pumpPosterly(tester, storage: storage);

    final bookmark = find.byKey(const Key('bookmark-fire-evacuation'));
    await tester.scrollUntilVisible(bookmark, 200);
    await tester.pumpAndSettle();
    await tester.tap(bookmark);
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('storage-error-banner')), findsOneWidget);
    expect(find.textContaining('could not be saved'), findsOneWidget);

    storage.failWrites = false;
    await tester.tap(find.byKey(const Key('storage-retry-button')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('storage-error-banner')), findsNothing);
    expect(storage.bookmarks, contains('fire-evacuation'));
  });

  testWidgets('storage read failure shows a dismissible banner',
      (tester) async {
    final storage = _FlakyStorage()..failRead = true;
    await pumpPosterly(tester, storage: storage);

    expect(find.byKey(const Key('storage-error-banner')), findsOneWidget);
    expect(find.textContaining('could not be loaded'), findsOneWidget);

    await tester.tap(find.byKey(const Key('storage-dismiss-button')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('storage-error-banner')), findsNothing);
  });
}
