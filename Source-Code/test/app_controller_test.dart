import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:posterly/data/content_repository.dart';
import 'package:posterly/data/storage_service.dart';
import 'package:posterly/state/app_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'test_helpers.dart';

class _MemoryStorage implements AppStorage {
  _MemoryStorage({
    this.stored = const StoredState(),
    this.failRead = false,
    this.failWrites = false,
  });

  StoredState stored;
  bool failRead;
  bool failWrites;

  @override
  Future<StoredState> read() async {
    if (failRead) {
      throw const StorageException('read failed');
    }
    return stored;
  }

  @override
  Future<void> saveBookmarks(Set<String> ids) async {
    if (failWrites) {
      throw const StorageException('write failed');
    }
    stored = StoredState(
      bookmarks: Set<String>.from(ids),
      viewedTopicIds: stored.viewedTopicIds,
      themeMode: stored.themeMode,
    );
  }

  @override
  Future<void> saveViewedTopics(Set<String> ids) async {
    if (failWrites) {
      throw const StorageException('write failed');
    }
    stored = StoredState(
      bookmarks: stored.bookmarks,
      viewedTopicIds: Set<String>.from(ids),
      themeMode: stored.themeMode,
    );
  }

  @override
  Future<void> saveThemeMode(ThemeMode mode) async {
    if (failWrites) {
      throw const StorageException('write failed');
    }
    stored = StoredState(
      bookmarks: stored.bookmarks,
      viewedTopicIds: stored.viewedTopicIds,
      themeMode: mode,
    );
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Bookmarks', () {
    test('toggle saves locally and reloads on next launch', () async {
      SharedPreferences.setMockInitialValues({});
      final storage = SharedPreferencesStorage();
      final first = AppController(
        repository: contentRepository(),
        storage: storage,
      );
      await first.initialize();

      expect(first.isBookmarked('fire-evacuation'), isFalse);
      await first.toggleBookmark('fire-evacuation');
      expect(first.isBookmarked('fire-evacuation'), isTrue);
      expect(
        first.bookmarkedTopics.map((topic) => topic.id),
        ['fire-evacuation'],
      );
      final prefs = await SharedPreferences.getInstance();
      expect(
        prefs.getStringList(SharedPreferencesStorage.bookmarksKey),
        ['fire-evacuation'],
      );

      final second = AppController(
        repository: contentRepository(),
        storage: storage,
      );
      await second.initialize();
      expect(second.isBookmarked('fire-evacuation'), isTrue);

      await second.toggleBookmark('fire-evacuation');
      expect(second.isBookmarked('fire-evacuation'), isFalse);
      expect(
        prefs.getStringList(SharedPreferencesStorage.bookmarksKey),
        isEmpty,
      );

      first.dispose();
      second.dispose();
    });

    test('unknown stored ids are ignored in bookmark lists', () async {
      final storage = _MemoryStorage(
        stored: const StoredState(bookmarks: {'fire-evacuation', 'missing'}),
      );
      final controller = AppController(
        repository: contentRepository(),
        storage: storage,
      );
      await controller.initialize();

      expect(controller.bookmarkIds, containsAll({'fire-evacuation', 'missing'}));
      expect(controller.bookmarkedTopics.map((topic) => topic.id), [
        'fire-evacuation',
      ]);
      controller.dispose();
    });
  });

  group('Reading progress', () {
    test('marks topics viewed once and persists progress', () async {
      SharedPreferences.setMockInitialValues({});
      final storage = SharedPreferencesStorage();
      final controller = AppController(
        repository: contentRepository(),
        storage: storage,
      );
      await controller.initialize();

      expect(controller.viewedCount, 0);
      expect(controller.readingProgress, 0);

      await controller.markViewed('fire-evacuation');
      await controller.markViewed('fire-evacuation');
      expect(controller.viewedCount, 1);
      expect(controller.isViewed('fire-evacuation'), isTrue);
      expect(controller.readingProgress, closeTo(0.25, 0.0001));

      final prefs = await SharedPreferences.getInstance();
      expect(
        prefs.getStringList(SharedPreferencesStorage.viewedKey),
        ['fire-evacuation'],
      );

      final reloaded = AppController(
        repository: contentRepository(),
        storage: storage,
      );
      await reloaded.initialize();
      expect(reloaded.viewedCount, 1);
      expect(reloaded.isViewed('fire-evacuation'), isTrue);

      for (final topic in reloaded.topics.skip(1)) {
        await reloaded.markViewed(topic.id);
      }
      expect(reloaded.viewedCount, 4);
      expect(reloaded.readingProgress, 1.0);

      controller.dispose();
      reloaded.dispose();
    });
  });

  group('Theme preference', () {
    test('saves and restores light, dark and system modes', () async {
      SharedPreferences.setMockInitialValues({});
      final storage = SharedPreferencesStorage();
      final controller = AppController(
        repository: contentRepository(),
        storage: storage,
      );
      await controller.initialize();
      expect(controller.themeMode, ThemeMode.system);

      await controller.setThemeMode(ThemeMode.dark);
      expect(controller.themeMode, ThemeMode.dark);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString(SharedPreferencesStorage.themeKey), 'dark');

      final reloaded = AppController(
        repository: contentRepository(),
        storage: storage,
      );
      await reloaded.initialize();
      expect(reloaded.themeMode, ThemeMode.dark);

      controller.dispose();
      reloaded.dispose();
    });

    test('invalid stored theme falls back to system', () async {
      SharedPreferences.setMockInitialValues({
        SharedPreferencesStorage.themeKey: 'neon',
      });
      final controller = AppController(
        repository: contentRepository(),
        storage: SharedPreferencesStorage(),
      );
      await controller.initialize();
      expect(controller.themeMode, ThemeMode.system);
      controller.dispose();
    });
  });

  group('Error handling', () {
    test('content failure exposes message and retry recovers', () async {
      var shouldFail = true;
      final repository = ContentRepository(
        loader: (_) async {
          if (shouldFail) {
            return '{broken json';
          }
          return loadContentSource();
        },
      );
      final controller = AppController(
        repository: repository,
        storage: _MemoryStorage(),
      );
      await controller.initialize();

      expect(controller.status, ContentStatus.error);
      expect(controller.contentError, contains('invalid'));
      expect(controller.topics, isEmpty);

      shouldFail = false;
      await controller.retryLoadContent();
      expect(controller.status, ContentStatus.ready);
      expect(controller.topics, hasLength(4));
      expect(controller.contentError, isNull);
      controller.dispose();
    });

    test('write failure keeps optimistic state and retry clears the error',
        () async {
      final storage = _MemoryStorage(failWrites: true);
      final controller = AppController(
        repository: contentRepository(),
        storage: storage,
      );
      await controller.initialize();

      await controller.toggleBookmark('fire-evacuation');
      expect(controller.isBookmarked('fire-evacuation'), isTrue);
      expect(controller.storageError, contains('bookmark could not be saved'));

      await controller.retryStorage();
      expect(controller.storageError, contains('still could not be written'));

      storage.failWrites = false;
      await controller.retryStorage();
      expect(controller.storageError, isNull);
      expect(storage.stored.bookmarks, contains('fire-evacuation'));

      controller.dispose();
    });

    test('read failure falls back to defaults until retry succeeds', () async {
      final storage = _MemoryStorage(
        failRead: true,
        stored: const StoredState(bookmarks: {'severe-weather'}),
      );
      final controller = AppController(
        repository: contentRepository(),
        storage: storage,
      );
      await controller.initialize();

      expect(controller.storageError, contains('could not be loaded'));
      expect(controller.isBookmarked('severe-weather'), isFalse);

      storage.failRead = false;
      await controller.retryStorage();
      expect(controller.storageError, isNull);
      expect(controller.isBookmarked('severe-weather'), isTrue);
      controller.dispose();
    });

    test('dismissing a storage error keeps the in-memory state', () async {
      final storage = _MemoryStorage(failWrites: true);
      final controller = AppController(
        repository: contentRepository(),
        storage: storage,
      );
      await controller.initialize();
      await controller.setThemeMode(ThemeMode.light);

      expect(controller.storageError, isNotNull);
      controller.clearStorageError();
      expect(controller.storageError, isNull);
      expect(controller.themeMode, ThemeMode.light);
      controller.dispose();
    });
  });
}
