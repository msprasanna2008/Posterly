import 'package:shared_preferences/shared_preferences.dart';

import 'package:material_ui/material_ui.dart' show ThemeMode;

/// A snapshot of everything Posterly persists locally.
class StoredState {
  const StoredState({
    this.bookmarks = const {},
    this.viewedTopicIds = const {},
    this.themeMode = ThemeMode.system,
  });

  final Set<String> bookmarks;
  final Set<String> viewedTopicIds;
  final ThemeMode themeMode;
}

/// Error raised when local storage cannot be read or written.
class StorageException implements Exception {
  const StorageException(this.message);

  final String message;

  @override
  String toString() => 'StorageException: $message';
}

/// Local persistence contract so tests can substitute a failing store.
abstract class AppStorage {
  Future<StoredState> read();

  Future<void> saveBookmarks(Set<String> ids);

  Future<void> saveViewedTopics(Set<String> ids);

  Future<void> saveThemeMode(ThemeMode mode);
}

/// SharedPreferences-backed implementation of [AppStorage].
class SharedPreferencesStorage implements AppStorage {
  static const String bookmarksKey = 'posterly.bookmarks';
  static const String viewedKey = 'posterly.viewed_topics';
  static const String themeKey = 'posterly.theme_mode';

  Future<SharedPreferences> _preferences() async {
    try {
      return await SharedPreferences.getInstance();
    } catch (_) {
      throw const StorageException('Local storage is unavailable.');
    }
  }

  @override
  Future<StoredState> read() async {
    final prefs = await _preferences();
    try {
      return StoredState(
        bookmarks: (prefs.getStringList(bookmarksKey) ?? const <String>[]).toSet(),
        viewedTopicIds: (prefs.getStringList(viewedKey) ?? const <String>[]).toSet(),
        themeMode: _decodeThemeMode(prefs.getString(themeKey)),
      );
    } catch (_) {
      throw const StorageException('Stored preferences could not be read.');
    }
  }

  @override
  Future<void> saveBookmarks(Set<String> ids) async {
    final prefs = await _preferences();
    final success = await prefs.setStringList(bookmarksKey, _sorted(ids));
    if (!success) {
      throw const StorageException('Bookmarks could not be saved.');
    }
  }

  @override
  Future<void> saveViewedTopics(Set<String> ids) async {
    final prefs = await _preferences();
    final success = await prefs.setStringList(viewedKey, _sorted(ids));
    if (!success) {
      throw const StorageException('Reading progress could not be saved.');
    }
  }

  @override
  Future<void> saveThemeMode(ThemeMode mode) async {
    final prefs = await _preferences();
    final success = await prefs.setString(themeKey, _encodeThemeMode(mode));
    if (!success) {
      throw const StorageException('Theme preference could not be saved.');
    }
  }

  List<String> _sorted(Set<String> values) => values.toList()..sort();

  static String _encodeThemeMode(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light:
        return 'light';
      case ThemeMode.dark:
        return 'dark';
      case ThemeMode.system:
        return 'system';
    }
  }

  static ThemeMode _decodeThemeMode(String? value) {
    switch (value) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      case 'system':
      default:
        return ThemeMode.system;
    }
  }
}
