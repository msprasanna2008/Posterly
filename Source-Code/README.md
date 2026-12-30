# Posterly (Flutter app)

Posterly - learn safety posters offline. This directory contains the Flutter/Android source for `com.example.posterly`. See the repository-level [`README.md`](../README.md) for features, architecture, build artifacts and content notes.

## Quick start

```powershell
flutter pub get
flutter run
flutter analyze
flutter test
```

## Release builds

```powershell
flutter build apk --release
flutter build appbundle --release
```

If Windows Application Control blocks `font-subset.exe`, add `--no-tree-shake-icons` to the build commands. Release builds currently use the template debug signing config; configure a production keystore before publishing.
