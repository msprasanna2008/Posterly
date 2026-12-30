# Posterly

Posterly is an offline Flutter learning app that turns safety posters into short, readable guides, quick-reference cards and a self-check quiz. It is built for Android (`com.example.posterly`, version `1.0.0+1`) and works without a network connection once installed.

## Features

- **Safety topic library** with four bundled topics: Fire Evacuation, Severe Weather, First Aid Awareness and Emergency Contacts.
- **Guided topic details**: overview, preparation steps, response steps, real-world examples and a quick-reference list.
- **Progress tracking**: topics are marked as viewed automatically, and the home screen shows reading progress.
- **Bookmarks**: save any topic and revisit it from the Saved tab.
- **Search and category filters** in the Library tab.
- **Quick Reference** screen for fast access to key actions across every topic.
- **Quiz**: 12 multiple-choice questions, progress feedback, answer explanation, score summary, missed-question review and retry.
- **Offline-first storage**: content is bundled as JSON; bookmarks, viewed topics and theme choice persist through `SharedPreferences`.
- **Resilient states**: clear loading, content-error and storage-error states with retry actions.
- **Theme support**: system, light and dark themes.
- **Accessibility**: screen-reader labels, semantic progress announcements, large tap targets, scalable text and high-contrast color choices.

## Who it is for

- Students and campus safety clubs
- Teachers, school and college safety coordinators
- Families and households preparing for emergencies
- Community volunteers and trainers who need a quick offline reference

> Posterly is an educational aid. In a real emergency, follow local emergency services and trained professionals.

## How the app flows

1. `lib/main.dart` starts `PosterlyApp`.
2. `PosterlyApp` creates an `AppController`, exposes it through `AppScope` (an `InheritedNotifier`) and shows a loading, error or ready screen.
3. On startup the controller loads bundled content through `ContentRepository` from `assets/content/safety_topics.json` and restores saved state from `AppStorage` (implemented with `SharedPreferences`).
4. `ShellScreen` hosts the four bottom-navigation destinations:
   - **Home**: welcome card, reading-progress card, featured topic cards, shortcuts to Quick Reference, Quiz, Settings and About.
   - **Library**: search, category filters and the full topic list.
   - **Quiz**: answer all questions, submit, view score and explanations, then retry.
   - **Saved**: bookmarked topics with an empty state when none are saved.
5. Opening a topic pushes `TopicDetailScreen`, marks it viewed, allows bookmarking and renders all sections.
6. Bookmark, viewed and theme changes update the UI immediately and are written optimistically. If a write fails, a banner offers a retry.

## Technical overview

- **Framework**: Flutter 3.50.3 / Dart 3.14.3.
- **Dependencies**: `material_ui` (Material widgets) and `shared_preferences` (local persistence). No external state-management package is used.
- **Architecture**:
  - `lib/models/` — immutable content models, JSON parsing and validation (`parseContentJson`), quiz scoring (`QuizResult`).
  - `lib/data/` — `ContentRepository` with injectable `ContentLoader`; `AppStorage` abstraction with `SharedPreferencesStorage`.
  - `lib/state/` — `AppController extends ChangeNotifier` and `AppScope extends InheritedNotifier`.
  - `lib/screens/` — Home, Library, Topic Detail, Saved, Quiz, Quiz Result, Quick Reference, Settings, About and the navigation shell.
  - `lib/widgets/` and `lib/themes/` — reusable UI pieces, color schemes, spacing and topic visuals.
- **Content format** (`assets/content/safety_topics.json`):
  - Top level: `schemaVersion`, `topics`, `quizQuestions`.
  - Topic: `id`, `title`, `category`, `summary`, `icon`, `featured`, `overview`, `preparationSteps` (`title`, `detail`), `responseSteps` (`title`, `detail`), `examples` (`title`, `description`), `quickReference` (list of strings).
  - Question: `id`, `topicId`, `prompt`, `options`, `correctIndex`, `explanation`.
- **Storage keys**: `posterly.bookmarks`, `posterly.viewed_topics`, `posterly.theme_mode`.
- **Error handling**: unreadable or malformed content becomes a friendly `ContentFormatException`; storage failures surface as a dismissible/retryable banner without losing in-memory state.

### Project layout

```
Source-Code/
  android/                 Android host project (applicationId com.example.posterly)
  assets/content/          Offline JSON content bundle
  lib/                     Application source
  test/                    52 unit and widget tests
  pubspec.yaml
apk/                       Release build artifacts
```

## Running and testing

```powershell
cd Source-Code
flutter pub get
flutter run
flutter analyze
flutter test
```

Current verification status:

- `flutter analyze`: no issues
- `flutter test`: 52 tests passed
- Release APK and Android App Bundle built successfully

### Release builds

```powershell
cd Source-Code
flutter build apk --release
flutter build appbundle --release
```

On the build machine used for this repository, Windows Application Control blocked Flutter's `font-subset.exe`. Release artifacts were therefore built with icon-font tree shaking disabled:

```powershell
flutter build apk --release --no-tree-shake-icons
flutter build appbundle --release --no-tree-shake-icons
```

The resulting files are copied to the repo-level `apk/` directory.

> The release builds currently use the template's debug signing configuration. Replace it with a production keystore before publishing to Google Play.

### Build artifacts

| File | Size | SHA-256 |
| --- | --- | --- |
| `apk/posterly-1.0.0.apk` | 47.79 MB | `5aa7882a1abac336e2948dacbf26ecddba6a75417dde6629bf58ea884ca3b416` |
| `apk/posterly-1.0.0.aab` | 47.77 MB | `7292aba049aac7c6e106e749bc83ed17602a99e7155273d6bb26dbe7c3fe1341` |

## Adding or editing content

Edit `Source-Code/assets/content/safety_topics.json`, keeping IDs unique and each `correctIndex` within its question's options. The content tests in `Source-Code/test/content_test.dart` validate parsing, duplicate IDs, option bounds, topic references and asset loading. Update tests if you add topics or questions.

## Notes

- `Common-Template/` is a local reference template with its own Git history and is intentionally excluded from this repository.
- Release artifacts were verified with `aapt2 dump badging` (package `com.example.posterly`, label `Posterly`, version `1.0.0`) and contain `assets/content/safety_topics.json`.
