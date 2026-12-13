# AGENTS.md — Renewly

This is the single source of truth for how Renewly is built. It applies to every contributor, human or AI agent.
When this file and another doc disagree, this file wins. Update it in the same PR as any change to the rules.

## 1. What Renewly is

A mobile app (iOS and Android) that reminds people before anything expires or renews (documents, warranties, receipts, subscriptions) and remembers where each one is: where the original is kept, where a subscription was bought, and how to cancel it.

- **Offline-first and private by default.** Document images never leave the device unless the user backs up to their *own* iCloud or Google Drive.
- **What sets it apart** ([ADR 0005](docs/decisions/0005-lead-times-and-linked-documents.md)): reminders that know how long a renewal takes, and warnings when one document blocks another, made first for expats in the UAE and Saudi Arabia.
- **No account needed to start.** An account (Supabase Auth) unlocks sync, backup, AI scanning and, later, family sharing.
- Wireframes and screen IDs: [`docs/wireframes/`](docs/wireframes/README.md). Architecture: [`docs/architecture.md`](docs/architecture.md).
- Store listing, privacy answers and review notes: [`docs/store/`](docs/store/README.md). Update [`docs/store/privacy.md`](docs/store/privacy.md) in the same PR as any change to what data leaves the phone.

## 2. Repository layout (monorepo)

```
renewly/
├── AGENTS.md / CLAUDE.md   # rules (this file) / Claude Code entry point
├── docs/                   # wireframes, architecture, decisions (ADRs)
├── app/                    # Flutter app (iOS + Android)
├── website/                # marketing site that shows what the app does
├── supabase/               # migrations, RLS policies, edge functions, seed
└── .github/                # workflows, issue templates, PR template
```

`app/`, `website/`, `supabase/` and `.github/workflows/` are created by their own issues. Don't create them as a side effect of other work.

## 3. Workflow (mandatory)

Every change, however small, follows this order:

1. **Issue first.** Open or find a GitHub issue that describes the change. No issue, no work.
2. **Branch from up-to-date `main`.** Name it `<type>/<issue#>-<short-slug>`, for example `feat/12-scan-review-screen` or `fix/31-reminder-timezone`.
3. **Commit with [Conventional Commits](https://www.conventionalcommits.org/).** Types: `feat`, `fix`, `docs`, `refactor`, `test`, `chore`, `ci`, `build`, `perf`, `style`. Optional scopes: `app`, `website`, `supabase`, `ci`, `docs`. Reference the issue in the body (`Refs #12`).
4. **Open a PR to `main`.** It must say `Closes #N`, fill in the PR template, and pass CI.
5. **Humans merge.** **Never enable auto-merge**, never merge your own PR as an agent, never push directly to `main`, and never force-push to a branch someone else is using.
6. One issue per PR. If you find unrelated work, open a new issue for it instead of widening the PR.

Order of product work: wireframes → docs → scaffolding → features. Screens must match the approved wireframes. If a screen needs to change, update `docs/wireframes/` in the same PR.

## 4. App architecture: MVVM with Riverpod

```
View (Widget)  →  ViewModel (Riverpod Notifier)  →  Repository (interface)  →  Data sources
   renders state      holds UI state, calls           domain models only        drift (SQLite) · Supabase
   forwards events    use cases / repositories                                  · ML Kit · file system
```

### Layers and rules

| Layer | Lives in | May depend on | Must not |
|---|---|---|---|
| **View** | `features/<f>/presentation/views/`, `widgets/` | its ViewModel (via `ref.watch`), shared UI | contain business logic, call repositories or touch the database or network |
| **ViewModel** | `features/<f>/presentation/view_models/` | repositories, services, domain models | import `package:material_ui/material_ui.dart` or widgets, or hold `BuildContext` |
| **Domain** | `features/<f>/domain/` | nothing app-specific (pure Dart) | import Flutter, drift, Supabase or any SDK |
| **Data** | `features/<f>/data/` | drift, Supabase, platform SDKs | leak SDK types (drift rows, Supabase JSON) above the repository |

- **ViewModels** are `Notifier` / `AsyncNotifier` classes (Riverpod 3, code generation via `@riverpod`). There is one ViewModel per screen, named `<Screen>ViewModel`, and it exposes one immutable state class `<Screen>State`.
- **State** classes are immutable (`freezed`). Model loading and errors with `AsyncValue` and don't add custom `isLoading` flags beside it.
- **Repositories** are defined as abstract classes in `domain/` and implemented in `data/` (`DriftItemRepository implements ItemRepository`). They are provided through Riverpod, so tests can override them.
- **Dependency injection only through Riverpod providers.** No service locators, no globals, no singletons created by hand.
- **Navigation** uses `go_router`. Route paths and names are defined in one place (`core/router/`). Views navigate, ViewModels don't. A ViewModel may expose a one-off event that the View turns into navigation.
- **Side effects** (notifications, file I/O, AI calls) live in services under `core/services/` or `features/<f>/data/`, behind interfaces.

### Feature folder template

```
app/lib/
├── main.dart                     # bootstrap only: ProviderScope + app widget
├── core/                         # cross-feature code
│   ├── database/                 # drift database, tables, DAOs, migrations
│   ├── network/                  # Supabase client provider
│   ├── router/                   # go_router config and route names
│   ├── services/                 # notifications, backup, OCR, AI extraction
│   ├── theme/                    # design tokens and ThemeData
│   └── utils/                    # date and currency helpers (pure Dart)
├── shared/widgets/               # reusable, stateless UI pieces
└── features/
    └── <feature>/                # home, items, subscriptions, scan, vault, search, settings, auth, onboarding
        ├── domain/               # entities, value objects, repository interfaces
        ├── data/                 # repository implementations, DTOs, mappers
        └── presentation/
            ├── view_models/      # <Screen>ViewModel + <Screen>State
            ├── views/            # one file per screen (<Screen>View)
            └── widgets/          # widgets used only by this feature
```

## 5. Data and sync rules

- **Local SQLite (drift) is the source of truth.** The UI reads only from drift streams, never directly from Supabase.
- **Sync** is a background service: local changes are queued (`pending_sync`) and pushed when signed in and online, and remote changes are pulled into drift. Conflicts are resolved last-write-wins on `updated_at`, with a soft-delete `deleted_at`.
- **IDs** are UUID v7, generated on the device, so items created offline sync without remapping. v7 is time-ordered, which keeps Postgres indexes compact (random v4 IDs fragment them).
- **Sync columns:** the device sets `updated_at` (last write wins); the server trigger sets `server_updated_at`, which is the pull cursor. See [`supabase/README.md`](supabase/README.md).
- **Dates:** store expiry and renewal as dates (`YYYY-MM-DD`, no time zone) and timestamps as UTC. Convert to local time only in the UI.
- **Money:** store `amount_minor` (an integer in minor units) plus an ISO-4217 `currency`. Never use `double` for money.
- **Reminders** are scheduled locally (`flutter_local_notifications`) and rebuilt from data on app start and after every change. They are never stored in Supabase.

## 6. Privacy and security (non-negotiable)

- Never store full card numbers, CVVs, document or ID numbers, or passwords. Payment method is a free-text label such as "Visa ending 4821".
- Document images and OCR text stay on the device. Only item details sync. In a family ([ADR 0004](docs/decisions/0004-family-sharing-chosen-items.md)), the details of items their owner chose to share reach the other members' phones, read-only; images and OCR text still don't. Cloud image storage, if ever added, must be end-to-end encrypted and opt-in.
- The one exception is AI reading ([ADR 0003](docs/decisions/0003-ai-reading-sends-redacted-text.md)): when the user asks for it on a scan, its *redacted* text, never its images, goes through the `extract-fields` Edge Function to Google's Gemini API (free tier, so Google may use it to improve its products; users are told first). Nothing about it is stored or logged on our server, apart from a per-user daily count.
- **No secrets in the repo or in the app binary.** The AI provider key lives only in a Supabase Edge Function secret. The app ships with the Supabase URL and publishable (anon) key via `--dart-define-from-file`. That file is git-ignored, with a committed `*.example`.
- **Every Supabase table has Row Level Security enabled** with policies scoped to `auth.uid()`. A table without RLS fails review.
- Schema changes go only through migrations in `supabase/migrations/`, never by editing the dashboard by hand.
- There is one Supabase project, `renewly`, for local builds and production alike ([ADR 0002](docs/decisions/0002-single-supabase-project.md)). Local builds therefore work on real user data: test with your own account, try migrations on the local stack (`supabase start`, `supabase db reset`) before pushing them, and never run destructive SQL against the hosted project by hand.
- Don't log personal data (titles, notes, OCR text) in analytics, crash reports or `debugPrint`.

## 7. Coding standards (Flutter)

- Use the latest stable Flutter and Dart. Run `dart format .` (line length 100) and get a clean `flutter analyze` with `very_good_analysis` before committing.
- Generated files (`*.g.dart`, `*.freezed.dart`, `l10n/gen`) are committed. Regenerate with `dart run build_runner build && flutter gen-l10n && dart format .`. Always format afterwards: generators write 80 columns, and CI fails if generated files differ from what's committed.
- Naming: files `snake_case.dart`; classes `PascalCase`; screens `<Name>View`, ViewModels `<Name>ViewModel`, repositories `<Name>Repository`.
- All user-facing strings go through `l10n` (ARB files). Don't hard-code text in widgets.
- Accessibility: tappable targets must be at least 48×48, every icon button needs a semantic label, and screens must support dynamic type.
- No `print`. Use the app logger.
- Material widgets come from `package:material_ui/material_ui.dart` (`package:flutter/material.dart` is deprecated since Flutter 3.47).
- Use the current Dart constructor syntax (`const new({super.key})`, `const factory({...}) = _X;`). Run `dart fix --apply` to migrate older code.

## 8. Testing

| What | How | Required |
|---|---|---|
| ViewModels | unit tests with mocked repositories (`mocktail`) and `ProviderContainer` overrides | every ViewModel |
| Repositories / DAOs | drift in-memory database | every repository |
| Domain and utils | plain unit tests (date maths, renewal roll-forward, currency) | always |
| Views | widget tests for key states (loading, empty, error, data) | key screens |
| Supabase | RLS policy tests (`supabase test db`) | every table |

Tests live under `app/test/`, mirroring `lib/`. A bug fix starts with a failing test.

Riverpod 3 tips: create containers with `ProviderContainer.test(overrides: [...])`, keep an auto-dispose ViewModel alive with `container.listen(provider, (_, _) {})` before awaiting `.future`, override `todayProvider` instead of relying on the real clock, and pass `retry: (_, _) => null` when asserting on errors.

## 9. Definition of done

- [ ] Linked issue, and its scope is fully covered
- [ ] Matches the wireframes, or the wireframes are updated in the same PR
- [ ] `dart format`, `flutter analyze` and `flutter test` pass locally and in CI
- [ ] New logic has tests (see §8)
- [ ] No secrets, no personal data in logs, RLS on any new table
- [ ] Docs updated (this file, `docs/architecture.md`, or an ADR for a significant decision)
- [ ] PR description says what changed, how to test it, and `Closes #N`

## 10. Common commands

Run from `app/` unless noted. These become valid once the scaffolding issue lands.

```bash
flutter pub get
dart run build_runner build && dart format .
flutter analyze
flutter test
flutter run --dart-define-from-file=env/dev.json
supabase start                    # from repo root: local Supabase stack
supabase db reset                 # re-apply migrations and seed locally
```

Website (run from `website/`, see [`website/README.md`](website/README.md)):

```bash
npm ci
npm start                         # build and serve at http://127.0.0.1:4173
npm run check                     # build, HTML, links, accessibility (needs Chrome)
```

Releases to TestFlight and the App Store run from GitHub Actions, by hand: see
[`docs/store/release.md`](docs/store/release.md).

## 11. Decisions

Significant decisions are recorded as ADRs in [`docs/decisions/`](docs/decisions/), numbered `NNNN-title.md`. Write a new ADR instead of editing an accepted one. Mark the old ADR as superseded.
