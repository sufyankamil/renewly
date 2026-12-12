# Renewly app

Flutter app for iOS and Android. Architecture and rules: [`../AGENTS.md`](../AGENTS.md) §4–8.

Developed and built in CI with **Flutter 3.50.2** (stable, Dart 3.14). When upgrading, update `FLUTTER_VERSION` in `.github/workflows/app-ci.yml` and the `sdk` constraint in `pubspec.yaml` in the same PR, then commit the regenerated `pubspec.lock`.

## Run

```bash
cp env/dev.json.example env/dev.json   # the `renewly` project's URL and publishable key
flutter pub get
dart run build_runner build && dart format .
flutter run --dart-define-from-file=env/dev.json
```

Without `--dart-define-from-file` the app runs offline only, and sign-in says accounts are coming soon. Local builds use the production project, so test with your own account ([ADR 0002](../docs/decisions/0002-single-supabase-project.md)).

## Check before pushing

```bash
dart format .
flutter analyze
flutter test
```

## Structure

```
lib/
├── main.dart, app.dart        # bootstrap, MaterialApp.router
├── core/                      # config, router, services (clock), theme, utils (pure Dart)
├── shared/widgets/            # reusable UI
├── l10n/arb/                  # strings (app_en.arb); generated code in l10n/gen/
└── features/home/             # example feature: domain → data → presentation (MVVM)
```
