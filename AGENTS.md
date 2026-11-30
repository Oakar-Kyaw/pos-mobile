# Repository Guidelines

## Project Structure & Module Organization

This repository is a Flutter application. Application code lives in `lib/`:

- `lib/features/` contains feature modules such as products, inventory, vouchers, payroll, and printers.
- `lib/api/` contains HTTP/API clients; `lib/models/` contains data models.
- `lib/core/`, `lib/component/`, `lib/ui/`, and `lib/utils/` contain shared providers, widgets, screens, and helpers.
- `lib/localization/` contains localized strings and translation helpers.
- `assets/` stores images, logos, sounds, and Myanmar font files. Platform runners are in `android/`, `ios/`, `linux/`, `macos/`, `web/`, and `windows/`.
- Tests belong in `test/`; keep reusable test fixtures close to the tests that use them.

## Build, Test, and Development Commands

Run these commands from the repository root:

```bash
flutter pub get                 # Install or refresh dependencies
flutter run                     # Run the app on a connected device or emulator
flutter analyze                 # Run Dart and Flutter static analysis
flutter test                    # Run the test suite
dart run build_runner build     # Regenerate generated Dart/provider files when needed
flutter build apk               # Build an Android APK
```

Use `flutter run -d <device-id>` when more than one target is available. Do not commit generated build output from `build/`.

## Coding Style & Naming Conventions

Follow `flutter_lints` as configured in `analysis_options.yaml`, using two-space indentation and standard Dart formatting (`dart format .`). Use `PascalCase` for classes and widgets, `camelCase` for variables, methods, and fields, and `snake_case.dart` for new filenames. Match the repository's existing lowercase, hyphenated filenames when modifying nearby legacy files. Prefer small feature-specific widgets and keep API, model, and presentation responsibilities separated.

## Testing Guidelines

Tests use `flutter_test`. Name files with the `_test.dart` suffix and describe behavior in test names (for example, `product list loads`). Add widget tests for user-visible flows and regression tests for fixes; run `flutter analyze` and `flutter test` before opening a PR.

## Commit & Pull Request Guidelines

Use short Conventional Commit-style messages, such as `feat(printer): add printer` or `feat(voucher): change ui`. Keep commits focused. Pull requests should explain the user-facing change, identify affected features/platforms, include test results, link the relevant issue or task, and attach screenshots or recordings for UI changes.

## Security & Configuration Tips

Keep credentials and environment-specific values in `.env` or platform configuration; never commit secrets, tokens, or private certificates. Review changes to API endpoints, permissions, Firebase configuration, Bluetooth/USB printing, and notification behavior carefully.
