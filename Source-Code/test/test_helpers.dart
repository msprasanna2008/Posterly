import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:posterly/app.dart';
import 'package:posterly/data/content_repository.dart';
import 'package:posterly/data/storage_service.dart';
import 'package:posterly/state/app_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

String loadContentSource() =>
    File('assets/content/safety_topics.json').readAsStringSync();

ContentRepository contentRepository({String? source}) =>
    ContentRepository(loader: (_) async => source ?? loadContentSource());

/// Pumps the full Posterly app with an injected controller and waits for the
/// bundled content and preferences to settle.
Future<AppController> pumpPosterly(
  WidgetTester tester, {
  AppStorage? storage,
  ContentRepository? repository,
  Map<String, Object> initialPrefs = const {},
}) async {
  SharedPreferences.setMockInitialValues(initialPrefs);
  final controller = AppController(
    repository: repository ?? contentRepository(),
    storage: storage ?? SharedPreferencesStorage(),
  );
  await tester.pumpWidget(PosterlyApp(controller: controller));
  await tester.pumpAndSettle();
  return controller;
}
