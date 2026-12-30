import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart' show ThemeMode;

import '../data/content_repository.dart';
import '../data/storage_service.dart';
import '../models/safety_topic.dart';

/// Loading state of the bundled content.
enum ContentStatus { loading, ready, error }

/// Owns all application state: content, bookmarks, reading progress and theme.
class AppController extends ChangeNotifier {
  AppController({
    ContentRepository? repository,
    AppStorage? storage,
  }) : _repository = repository ?? ContentRepository(),
       _storage = storage ?? SharedPreferencesStorage();

  final ContentRepository _repository;
  final AppStorage _storage;

  ContentStatus _status = ContentStatus.loading;
  ContentBundle? _content;
  String? _contentError;
  Set<String> _bookmarks = <String>{};
  Set<String> _viewed = <String>{};
  ThemeMode _themeMode = ThemeMode.system;
  String? _storageError;
  bool _storageReadFailed = false;
  bool _disposed = false;
  bool _started = false;

  ContentStatus get status => _status;
  ContentBundle? get content => _content;
  String? get contentError => _contentError;
  ThemeMode get themeMode => _themeMode;
  String? get storageError => _storageError;
  bool get isReady => _status == ContentStatus.ready && _content != null;

  List<SafetyTopic> get topics => _content?.topics ?? const <SafetyTopic>[];
  List<QuizQuestion> get quizQuestions =>
      _content?.quizQuestions ?? const <QuizQuestion>[];
  List<String> get categories =>
      _content?.categories ?? const <String>[];
  List<SafetyTopic> get featuredTopics =>
      _content?.featuredTopics ?? const <SafetyTopic>[];

  Set<String> get bookmarkIds => Set.unmodifiable(_bookmarks);
  Set<String> get viewedIds => Set.unmodifiable(_viewed);

  bool isBookmarked(String topicId) => _bookmarks.contains(topicId);
  bool isViewed(String topicId) => _viewed.contains(topicId);

  List<SafetyTopic> get bookmarkedTopics => topics
      .where((topic) => _bookmarks.contains(topic.id))
      .toList(growable: false);

  int get viewedCount =>
      topics.where((topic) => _viewed.contains(topic.id)).length;

  double get readingProgress =>
      topics.isEmpty ? 0 : viewedCount / topics.length;

  /// Loads bundled content and locally stored state. Safe to call again to
  /// retry after an error.
  Future<void> initialize() async {
    if (_started) {
      return;
    }
    _started = true;
    await Future.wait([_loadContent(), _loadStoredState()]);
  }

  Future<void> retryLoadContent() async {
    _started = true;
    await _loadContent();
  }

  Future<void> _loadContent() async {
    _status = ContentStatus.loading;
    _contentError = null;
    _notify();
    try {
      _content = await _repository.load();
      _status = ContentStatus.ready;
    } catch (error) {
      _content = null;
      _contentError = error is ContentFormatException
          ? error.message
          : 'Something went wrong while loading safety content.';
      _status = ContentStatus.error;
    }
    _notify();
  }

  Future<void> _loadStoredState() async {
    try {
      final stored = await _storage.read();
      _bookmarks = Set<String>.from(stored.bookmarks);
      _viewed = Set<String>.from(stored.viewedTopicIds);
      _themeMode = stored.themeMode;
      _storageReadFailed = false;
      if (_storageError != null) {
        _storageError = null;
      }
    } catch (_) {
      _storageReadFailed = true;
      _storageError =
          'Saved bookmarks and progress could not be loaded. '
          'Tap Retry to try again.';
    }
    _notify();
  }

  Future<void> toggleBookmark(String topicId) async {
    final next = Set<String>.from(_bookmarks);
    if (!next.add(topicId)) {
      next.remove(topicId);
    }
    _bookmarks = next;
    _notify();
    if (_storageReadFailed) {
      // Do not overwrite stored data that failed to load until it is retried.
      return;
    }
    await _persist(
      () => _storage.saveBookmarks(next),
      'Your bookmark could not be saved. Tap Retry to try again.',
    );
  }

  Future<void> markViewed(String topicId) async {
    if (_viewed.contains(topicId)) {
      return;
    }
    final next = Set<String>.from(_viewed)..add(topicId);
    _viewed = next;
    _notify();
    if (_storageReadFailed) {
      return;
    }
    await _persist(
      () => _storage.saveViewedTopics(next),
      'Reading progress could not be saved. Tap Retry to try again.',
    );
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    if (_themeMode == mode) {
      return;
    }
    _themeMode = mode;
    _notify();
    await _persist(
      () => _storage.saveThemeMode(mode),
      'Theme preference could not be saved. Tap Retry to try again.',
    );
  }

  Future<void> _persist(
    Future<void> Function() action,
    String failureMessage,
  ) async {
    try {
      await action();
      if (_storageError != null) {
        _storageError = null;
        _storageReadFailed = false;
        _notify();
      }
    } catch (_) {
      _storageError = failureMessage;
      _notify();
    }
  }

  /// Retries whichever storage operation failed last.
  Future<void> retryStorage() async {
    if (_storageReadFailed) {
      await _loadStoredState();
      return;
    }
    try {
      await _storage.saveBookmarks(_bookmarks);
      await _storage.saveViewedTopics(_viewed);
      await _storage.saveThemeMode(_themeMode);
      _storageError = null;
    } catch (_) {
      _storageError =
          'Saved data still could not be written. Check device storage '
          'and try again.';
    }
    _notify();
  }

  void clearStorageError() {
    if (_storageError == null) {
      return;
    }
    _storageError = null;
    _notify();
  }

  void _notify() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
