# Renewly app

Flutter app for iOS and Android. Architecture and rules: [`../AGENTS.md`](../AGENTS.md) §4–8.

Developed and built in CI with **Flutter 3.47.6** (stable). When upgrading, update `FLUTTER_VERSION` in `.github/workflows/app-ci.yml` in the same PR.

## Run

```bash
cp env/dev.json.example env/dev.json   # fill in values once the Supabase issue lands
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter run --dart-define-from-file=env/dev.json
```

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
