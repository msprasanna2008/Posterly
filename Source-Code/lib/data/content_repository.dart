import 'package:flutter/services.dart' show rootBundle;

import '../models/safety_topic.dart';

/// Raised when bundled content cannot be read, parsed or validated.
class ContentFormatException implements Exception {
  const ContentFormatException(this.message);

  final String message;

  @override
  String toString() => 'ContentFormatException: $message';
}

typedef ContentLoader = Future<String> Function(String key);

/// Loads and validates the offline JSON content shipped with the app.
class ContentRepository {
  ContentRepository({ContentLoader? loader})
    : _loader = loader ?? rootBundle.loadString;

  static const String assetPath = 'assets/content/safety_topics.json';

  final ContentLoader _loader;

  Future<ContentBundle> load() async {
    final String source;
    try {
      source = await _loader(assetPath);
    } catch (_) {
      throw const ContentFormatException(
        'The bundled safety content could not be read. Please try again.',
      );
    }
    try {
      return parseContentJson(source);
    } on FormatException catch (error) {
      throw ContentFormatException(
        'The bundled safety content is invalid: ${error.message}',
      );
    }
  }
}
