# Contributing to TEMPATIN-MOBILE

Thank you for contributing to **TEMPATIN-MOBILE**! Bug fixes, widget tests, UI polish, and documentation improvements are welcome.

## Prerequisites

- **Flutter SDK** (`stable` channel) & Dart `3.x`
- Android Studio / VS Code with Flutter extensions (optional for running on an emulator or device)

## Local Setup

```bash
git clone https://github.com/<your-username>/TEMPATIN-MOBILE.git
cd TEMPATIN-MOBILE
flutter pub get
flutter run
```

## Quality Checks

Run the analyzer and test suite before opening a pull request:

```bash
flutter analyze
flutter test
```

## Pull Request Guidelines

1. Fork this repository and create a focused branch from `main` (e.g., `fix/booking-fee-rounding`, `test/chat-widget`).
2. Keep each pull request focused on one logical change.
3. Add or update tests in `test/` for any behavior changes.
4. Do not modify `pubspec.lock` unless your PR intentionally updates dependencies.
5. Describe your changes and test results in the PR description.

## License

By contributing to TEMPATIN-MOBILE, you agree that your contributions are licensed under the [MIT License](LICENSE).
