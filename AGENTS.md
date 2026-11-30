# Repository Guidelines

## Project Structure & Module Organization

This is a Flutter POS application. Application code lives in `lib/`, organized by feature under `lib/features/`, with shared APIs in `lib/api/`, reusable widgets in `lib/component/`, localization in `lib/localization/`, and cross-cutting state/utilities in `lib/riverpod/` and `lib/utils/`. Legacy screens are also under `lib/src/` and `lib/ui/`. Tests belong in `test/`. Platform runners and configuration are in `android/`, `ios/`, `macos/`, `linux/`, `windows/`, and `web/`; images, sounds, and fonts are in `assets/`.

## Build, Test, and Development Commands

Run these from the repository root:

- `flutter pub get` — install or refresh Dart/Flutter dependencies.
- `flutter run` — launch the app on a connected or selected device.
- `flutter analyze` — run static analysis; focus on changed files when iterating.
- `flutter test` — run the Flutter test suite.
- `flutter build apk` or `flutter build windows` — create a release build for the target platform.
- `dart format lib test` — format Dart source and tests.

Some app services require `.env`, Firebase configuration, device permissions, or Shorebird/platform support; do not commit secrets or local credentials.

## Coding Style & Naming Conventions

Use standard Dart formatting with two-space indentation and trailing commas for multiline widgets. Classes and enums use `UpperCamelCase`; variables, methods, providers, and files generally use `lowerCamelCase` or the repository’s established hyphenated feature-file pattern (for example, `company-profile-tab.dart`). Keep feature-specific models, providers, pages, and widgets together. Prefer Riverpod providers for shared state and existing localization keys instead of hard-coded user-facing strings.

## Testing Guidelines

Tests use `flutter_test` and live in `test/`, with files named `*_test.dart`. Add focused widget or unit coverage for new behavior, especially form validation, provider/API mapping, and role-based UI. Run `flutter test` before submitting; if an environment-dependent test fails, document the exact failure and required setup.

## Commit & Pull Request Guidelines

Recent commits use short Conventional Commit-style subjects such as `feat(voucher): change ui` and `feat(printer): add printer`. Follow that pattern: use an imperative, scoped subject and keep unrelated changes separate. Pull requests should explain the user-visible change, list validation commands, link an issue when applicable, and include screenshots or recordings for UI changes. Call out configuration, migration, or API contract changes explicitly.
