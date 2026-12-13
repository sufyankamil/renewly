# Renewly architecture

How the app is put together. The rules (what's allowed where) live in [`AGENTS.md`](../AGENTS.md) §4–6. This document explains the *why* and the data flow.

## 1. System overview

```mermaid
flowchart LR
  subgraph Phone["Phone (Flutter app)"]
    V[Views] --> VM[ViewModels<br/>Riverpod Notifiers]
    VM --> R[Repositories]
    R --> DB[(drift / SQLite<br/>source of truth)]
    R --> FS[Local files<br/>document images]
    VM --> SV[Services]
    SV --> OCR[ML Kit<br/>scanner + OCR]
    SV --> NT[Local notifications]
    SV --> BK[Backup:<br/>iCloud / Google Drive]
    SY[Sync service] <--> DB
  end
  subgraph Supabase["Supabase (renewly)"]
    AU[Auth]
    PG[(Postgres + RLS<br/>item details only)]
    EF[Edge Function<br/>extract-fields]
  end
  SY <--> PG
  SV -- "OCR text only" --> EF
  EF -- "AI provider key<br/>(server secret)" --> AI[(AI provider)]
  VM -.-> AU
```

**What leaves the phone:** item details (title, category, dates, amount, notes) when signed in, and OCR *text* during AI extraction.
**What never leaves the phone:** document images (except the user's own cloud backup), reminder schedules, card or ID numbers.

## 2. MVVM in practice

A single screen, *Subscription detail* (`s-sub-detail`), as an example:

```mermaid
sequenceDiagram
  participant View as SubscriptionDetailView
  participant VM as SubscriptionDetailViewModel
  participant Repo as SubscriptionRepository
  participant DB as drift
  participant Sync as ReminderSync

  View->>VM: ref.watch(subscriptionDetailViewModelProvider(id))
  VM->>Repo: watch(id)
  Repo->>DB: SELECT … (stream)
  DB-->>Repo: SubscriptionRow
  Repo-->>VM: Subscription (domain model)
  VM-->>View: AsyncValue<SubscriptionDetailState>
  View->>VM: markCancelled()
  VM->>Repo: update(status: cancelled)
  Repo->>DB: UPDATE … (+ pending_sync)
  DB-->>View: stream emits → UI updates automatically
  DB-->>Sync: stream emits → reminders re-planned
```

- The View only renders state and forwards user intent (`markCancelled()`).
- The ViewModel orchestrates the change. It never touches drift rows or Supabase JSON.
- Because the UI watches a drift stream, every screen showing that subscription (Home, the Subs tab, Search) updates without manual refreshes.

### Navigation

`go_router`, configured in `core/router/app_router.dart` (`createAppRouter`), with every path in `core/router/app_routes.dart`.

- **Tabs** are a `StatefulShellRoute.indexedStack` drawn by `AppShell` (`shared/widgets/`): Home (`/`), Subscriptions (`/subscriptions`), Vault (`/vault`) and Settings (`/settings`), with Settings always last. Each tab keeps its own state while another is shown. Home and Vault each have their own `+`, so only Home's keeps the default hero tag.
- **Every other screen** (picker, form, detail, edit) opens over the tabs on the root navigator, full screen. Its path sits under the tab it belongs to (`/subscriptions/:id`), so a deep link still has a tab underneath for Back.
- Bottom sheets and dialogs open on the root navigator too, so the tab bar doesn't cut them short.
- **Onboarding** (`/welcome`, `s-onboard`) sits outside the tabs. `appRouterProvider` picks the start page once at launch: onboarding until the user taps "Get started", Home after that. The flag is a device preference (below), so a new phone shows onboarding again.

### Accounts (Supabase Auth)

`features/auth/` has the `s-auth` screen (`/account` for Create account, `/account/login` for Log in), its `AuthViewModel` and an `AuthRepository` interface.

- `main.dart` calls `initSupabase()` when the build has `SUPABASE_URL` and `SUPABASE_PUBLISHABLE_KEY` (`--dart-define-from-file=env/dev.json`). The client restores and refreshes the session, so a user stays signed in across launches. `supabaseClientProvider` (`core/network/`) is the only way to reach the client.
- With a project, `SupabaseAuthRepository` signs up, logs in and logs out with email and password. Supabase errors become domain exceptions (wrong details, email in use, email not confirmed, offline), so no SDK type leaves `data/`. If the project requires email confirmation, sign up says so and switches to Log in.
- Without a project (tests, or a build without `env/*.json`), `UnavailableAuthRepository` keeps everyone signed out and sign-in says accounts are coming soon. The app works the same offline.
- `currentUserProvider` streams the signed-in account. Settings shows its email and offers Log out.
- Apple and Google sign-in say "coming soon" until their client IDs exist. Signing in also marks onboarding as done. Signed in, items, subscriptions and settings sync (§3).
- **Deleting the account (#105).** Settings → Account → Delete account opens `s-delete-account` (`DeleteAccountView` and `DeleteAccountViewModel` in `features/settings/`): what the user would lose (their own document and subscription counts, their family), Log out or Export instead, Keep my account as the main button, and Continue to delete, which asks once more with a choice to erase this phone too. `SupabaseAuthRepository.deleteAccount` calls the `delete-account` Edge Function (`supabase/README.md`), which deletes the caller's `auth.users` row; every table references it with `on delete cascade`, and the family trigger hands ownership over or removes an empty family (ADR 0004). The app then signs out locally. `DeviceAccountData` (`features/sync/data/`) either *releases* this phone's data (drops the family and its read-only copies, marks the user's own rows pending and clears `sync.owner`, so the next account to sign in takes it over as on a first sign-in) or *erases* it, scans included. Offline or refused, nothing changes.

### Device preferences

A few flags belong to one device and never sync: whether onboarding was seen and whether the notification prompt was shown. They live in `shared_preferences` behind `DevicePreferences` (`core/services/`), loaded in `main.dart` before the first frame so reads are synchronous. Item data never goes there: drift stays the source of truth.

### Visual design

The app uses one light theme, "Fresh & calm" (#49): white cards on a soft grey-green background, a teal brand colour with a mint accent, rounded corners and thin outlines instead of heavy shadows. Dark mode comes in a later update; until then `MaterialApp` is pinned to `ThemeMode.light`.

- `core/theme/app_colors.dart` holds the raw palette, spacing (`AppSpace`) and corner radii (`AppRadius`).
- `core/theme/app_theme.dart` builds `ThemeData` and the `AppTones` theme extension: countdown tones (overdue red, within a week amber, within a month teal, later grey), document and subscription colours, and the gradient used by summary cards.
- Screens read colours from `Theme.of(context).colorScheme` or `AppTones.of(context)`, never from `AppColors` directly, so a dark theme only has to supply a second `ColorScheme` and `AppTones`.
- Shared pieces live in `shared/widgets/`: `CountdownPill`, `IconBadge`, `SectionHeader`, `EmptyState`.

### Languages and right-to-left (#77)

Renewly speaks English and Arabic and follows the phone's language. Strings live in `l10n/arb/app_en.arb` (the template) and `app_ar.arb`, which must have every key; `test/l10n/arabic_test.dart` checks that.

- `appLocales` in `app.dart` lists English first, so a phone in a language Renewly lacks gets English, not the first file alphabetically.
- Arabic plurals use all six forms (`=0`, `=1`, `=2`, `few`, `many`, `other`).
- Layout uses start and end, never left and right: `EdgeInsetsDirectional`, `PositionedDirectional`, `AlignmentDirectional`. Padding that is the same on both sides can stay `EdgeInsets`.
- Icons that point a way mirror in RTL. Most Material ones do on their own (`chevron_right`, `arrow_forward`); `DirectionalIcons` covers the ones Flutter doesn't flip (logout, exit).
- Names people type go through `isolated(context, text)`, so "Disney+" doesn't show as "+Disney" in Arabic.
- Dates are formatted with the app's locale and use 0-9 digits in Arabic, as is usual in the UAE (`main.dart`). Money keeps the currency's own symbol.
- Reminder notifications are written in the phone's language when they're scheduled. On iOS, `Info.plist` declares both languages and `ar.lproj/InfoPlist.strings` translates the camera and Face ID prompts.

## 3. Offline-first sync

1. Every write goes to drift first and sets `updated_at = now()` and `sync_state = pending`.
2. While signed in, `SyncController` (`features/sync/data/`) runs `SyncEngine`: on sign-in and app start, when the app comes back to the foreground, and 3 seconds after the last local change (it watches the count of pending rows). The Settings account row has "Sync now". Signed out, or in a build without Supabase, nothing runs.
3. **Push:** pending rows are upserted through `SyncRemote` (Supabase Data API, RLS-scoped), people before items (foreign key), then subscriptions and settings. A row is marked `synced` only if its `updated_at` didn't change during the push; otherwise it stays pending for the next round.
4. **Pull:** per table, rows with `server_updated_at` at or after the saved cursor (minus a 2-minute overlap, so late-committing transactions aren't missed) are fetched in pages and written to drift as `synced`. A pulled row is skipped if the local one is the same version or has a newer change still pending. Cursors and the last sync time live in `DevicePreferences`, per user.
5. **Conflicts:** last write wins on `updated_at`, on the device (pull) and on the server (migration `keep_newer_rows`: an update older than the stored row is skipped). Deletes are soft (`deleted_at`) so they propagate.
6. **One account per device (#55):** the device remembers whose data it holds (`sync.owner`). On the first sign-in, rows created without an account are already pending, so they upload to that account. If a different account signs in later, the previous account's rows are removed from the device (they are in that account) and the new account's cursors restart, so all its data comes down. Logging out first syncs once more; the confirmation says when some changes couldn't be backed up (offline) and would be lost if another account signed in here first.
7. Failures never block the UI. Offline (`SyncOfflineException`) shows "Waiting for a connection"; other errors show "Couldn't sync". The next trigger retries.

**Local schema** (`app/lib/core/database/`): drift tables mirror the Supabase tables column for column (enums are stored by their Supabase value, such as `app_store`; dates as `YYYY-MM-DD` text). Only `sync_state` is local. To change the schema, bump `schemaVersion`, add a migration step, then run `dart run drift_dev make-migrations` from `app/`. That command exports `drift_schemas/` (committed) and generates migration tests under `test/drift/`. Each local schema change needs a matching Supabase migration.

## 4. Scan → AI extraction

```mermaid
flowchart LR
  A[Document scanner<br/>ML Kit] --> B[Image saved locally]
  B --> C[On-device OCR<br/>ML Kit text recognition]
  C --> D{Signed in?}
  D -- yes --> E[Edge Function<br/>extract-fields]
  E --> F[JSON: type, name,<br/>issued, expires]
  D -- no --> G[Heuristic date parser<br/>on device]
  F --> H[Review screen<br/>user confirms]
  G --> H
```

- AI reading is opt-in for each scan, and sends only the scan's redacted text, never its images ([ADR 0003](decisions/0003-ai-reading-sends-redacted-text.md)).
- **In the app (#64):** `ExtractionService` (`features/items/domain/extraction.dart`) has one implementation, `SupabaseExtractionService` (`features/items/data/`). It calls `extract-fields` through the Supabase functions client, which sends the user's access token, and checks the reply again (`aiReadingFromJson`).
  - `ItemFormViewModel` keeps the redacted text from on-device reading. It offers AI reading (`AiStatus.ready`) only when there is text, the user is signed in, and the build has a Supabase project. Nothing is sent until the user taps "Improve with AI" (`readWithAi`).
  - AI guesses replace on-device ones in fields the user hasn't changed, including fields changed while it waited, and are marked in `fromAi`. A field AI didn't find keeps the on-device guess.
  - Offline and failed readings can be tried again. A used-up daily allowance (429) isn't offered again. Skip scan drops what AI filled in.
- **`extract-fields` (#63)** (`supabase/functions/extract-fields/`):
  - It needs a signed-in user's JWT and checks it with Supabase Auth. Anonymous calls get 401.
  - It claims one reading from the user's daily allowance with `claim_extraction` (migration `extraction_usage`, 20 a day, UTC). Over the limit it returns 429. Only the service role can call that function, so a user can't reset their own count.
  - It sends the text to Gemini (free tier, `gemini-3.5-flash-lite` unless `GEMINI_MODEL` says otherwise, temperature 0, structured outputs) and checks the reply again on the server. On the free tier Google may use the text to improve its products (ADR 0003). The reply is `{type, name, issued, expires}`, each `{value, confidence}`.
  - A field below 0.5 confidence, a date that isn't a real `YYYY-MM-DD`, or a name with a long number or a letter-digit code comes back `null`.
  - It logs neither the text nor the reply, only the outcome and status codes.
- The AI provider key exists only as a Supabase secret (`GEMINI_API_KEY`).

**Scan images on the device (#61).** `DocumentScanner` (`core/services/`) wraps `cunning_document_scanner`: VisionKit on iOS, ML Kit on Android, and the same cropper for photos picked from the library. The scanner's files sit in a cache the system may clear, so the document form moves them straight away into `ScanStore` (`features/items/`), whose `LocalScanStore` keeps `<app documents>/scans/<item id>/page-001.jpg`, `page-002.jpg`, ...

- The folder is the record: there is no table and no stored path, so nothing syncs and nothing goes stale when iOS moves the app's container on an update. The documents folder is what a backup copies (§6).
- The form picks the new document's id before scanning, so the pages are stored under it. Saving keeps them. Leaving without saving, or "Skip scan", deletes them.
- Deleting a document deletes its pages. Pages whose document is gone (deleted on another device, never saved because the app closed) are removed by `ScanCleanup` on app start. When another account signs in (§3.6), `SyncEngine` clears the scans with the rows.

**Reading scans on the device (#62).** After the pages are stored, `OcrService` (`core/services/`) reads them through the `renewly/ocr` platform channel, offline: Apple Vision on iOS (`ios/Runner/AppDelegate.swift`), and Google ML Kit with its bundled Latin model on Android (`MainActivity.kt`). Vision ships with iOS, so the iOS app carries no extra model or Google SDK. The ML Kit Swift package also needs its model bundle added to the app by hand, and crashed without it. The pure `ScanReader` (`features/items/domain/scan_reading.dart`) turns the text into a `ScanReading`: the kind of document from its wording, and the issue and expiry dates from their labels ("Date of expiry", "Valid until", "Invoice date"; dates of birth are skipped), each a `ScanGuess` with a confidence. `ItemFormViewModel` fills in only guesses at or above `ScanReading.threshold` (0.5), and only in fields the user hasn't changed. It records them in `fromScan`, which the form marks, and the empty ones in `notFound`, which it highlights.

- No field ever holds text copied from the scan. The suggested name is the kind of document in the user's language, so a document or ID number can't reach a field, and nothing from the scan syncs.
- `ScanText.redact` removes machine-readable zone lines, long digit runs and letter-digit codes (passport, ID and card numbers) before the text is kept in `scans/<item id>/text.txt` beside the pages. It is deleted with the pages and never logged.
- **Search (#75)** matches that text too. `searchableScanTextsProvider` reads it from the scan folder into memory whenever the documents change, and `Search.run` takes it as `scanTexts`. A document found only because of its scan is marked "Found on the scan". A scan that can't be read is skipped, so search keeps working. The text is read on the device only: it is never sent anywhere or logged.
- **Ranking (#98):** `Search.run` scores each result (name > other details > scan; whole name > start > start of a word > anywhere), sorts by score, then active, date and name, and marks a clear best match. It also returns the matched character ranges for bold text and, for scan matches, an excerpt in which any word with 3 or more digits is replaced by "•••".
- Reading is a help: if reading fails, or the platform has no reader (tests, desktop), the form is simply left to fill in. Server-side AI extraction (#63, #64) builds on the same marks.

## 5. Reminders

- Each item has reminder offsets (documents default to 60/30/7 days, subscriptions to 3 days). Every reminder fires at the reminder time the user picks in Settings (`s-settings`, default 09:00 local). It is stored on the device in `user_settings.reminder_time` (`HH:mm`). The same table holds the default currency for new subscriptions (null follows the device's region, `defaultCurrencyProvider`), and two switches, `document_reminders` and `subscription_reminders` (#73), both on by default. They sync like the other settings.
- `ReminderSync` (`features/reminders/data/`) watches the active subscriptions, the items and the reminder settings (`SettingsRepository`: the time and which kinds are on) in drift for the life of the app. A new reminder time, or a kind turned off or on, reschedules everything, like any other change. A kind that is off gets no reminders. It also refreshes when the app comes back to the foreground (the date or time zone may have changed). Each time it asks the pure `ReminderPlanner` for the reminders still to come and hands them to a `ReminderScheduler`, which cancels every pending notification and schedules the new set. Reminders are always derived from the data and never drift, and ViewModels don't schedule anything themselves.
- `LocalNotificationScheduler` uses `flutter_local_notifications` with the device time zone. The first time there is something to remind about (in practice right after the first save), it shows the system prompt, once per device, never at launch. Permission goes through `NotificationPermission` (`features/reminders/`), and `notificationAccessProvider` shares its state (`notAsked`, `granted`, `denied`) with Home and Settings. After a no, Home shows a "Reminders are off" card while there is something due, and Settings → Notifications says Off; both open the system settings (`app_settings`), since apps can't show the prompt twice. The state is read again whenever the app returns to the foreground. Android alarms are inexact (allowed while idle), so no exact-alarm permission is needed. A boot receiver restores them after a restart.
- A subscription is reminded before its free trial ends (if it is on one), otherwise before its next renewal. An item gets one reminder per offset before it expires.
- Subscriptions roll their `next_renewal_on` forward when the date passes. `RenewalRollForward` (`features/subscriptions/data/`) runs on app start and on every return to the foreground, before reminders refresh. It moves each passed renewal by whole billing cycles to the first renewal on or after today (pure `SubscriptionRenewals` and `Billing.firstOnOrAfter`), ends free trials whose end date has passed, and saves through the repository so the change syncs.
- Monthly and yearly subscriptions keep their billing day (`billing_day`, 1 to 31) as well as `next_renewal_on`. A shorter month clamps the date (31 Jan → 28 Feb), and the next cycle returns to the billing day (28 Feb → 31 Mar, #30). The form sets the billing day from the renewal date the user picks. An edit that keeps the saved date keeps the saved billing day. Weekly and custom cycles count days and have none.
- Platform limits (iOS allows 64 pending notifications) are handled by scheduling only the nearest 64 reminders and topping up on every change and every return to the foreground.

## 6. Backup (no server storage cost)

Backup copies this device's data and scans to the user's *own* cloud, never to ours (#65). It needs an account (AGENTS.md §1), so Settings offers it only while someone is signed in.

- **One file**, `renewly-backup.zip`, replaced on every backup. `BackupArchiver` (`features/backup/data/`) writes `manifest.json` (format, schema version, counts), `data.json` (every row of `people`, `items`, `subscriptions` and `user_settings`, column by column as stored) and the scan folder (§4: `scans/<item id>/page-NNN.jpg`, `text.txt`).
- **Where:** `BackupService` (`core/services/backup_service.dart`). On iOS, `ICloudBackupService` asks `AppDelegate.swift` to copy the file into the app's iCloud container (`iCloud.com.sufyankamil.renewly`, outside its Documents folder, so the Files app doesn't list it). On Android, `GoogleDriveBackupService` uploads it to the hidden `appDataFolder` of the user's Google Drive with the REST API. `MainActivity.kt` gets a token limited to that folder (`drive.appdata`) from Google Identity's AuthorizationClient.
- **When:** Settings → Back up now, or once a day when the user turns on the switch (`BackupController.backUpIfDue`, at app start and on return to the foreground). The last backup time and the switch are kept on the device (`DevicePreferences`).
- **Restore** (Settings, after a confirmation) downloads the file, checks it isn't from a newer app, unpacks the scans beside the real folder, replaces every row in one transaction, then swaps the scan folder in. If anything fails the phone is left as it was. Only columns this version knows are inserted, named from the schema, never from the file; columns added since the backup take their defaults. Scan entries outside `scans/<id>/` are ignored.
- **With sync:** restored rows are marked pending, and the next sync pulls everything again (`SyncEngine.restartPull`). The server keeps whichever copy of each row is newer (`keep_newer_rows`), so a restore can't overwrite newer changes made on another device. Reminders follow by themselves, since `ReminderSync` watches the data.
- **Setup outside the repo:** the App ID needs the iCloud capability with the container above (a paid Apple Developer team; `ios/Runner/Runner.entitlements`). Google Drive needs a Google Cloud project with the Drive API enabled and an Android OAuth client for `com.sufyankamil.renewly` and each signing key's SHA-1. See `app/README.md`.

### Export (#74)

Settings → Export data works without an account and sends nothing anywhere itself. `DataExporter` (`features/export/data/`) writes `renewly-export-YYYY-MM-DD.zip` to the temporary folder, holding `documents.csv` (every document not deleted, whatever its status) and `subscriptions.csv`. `ExportCsv` (`features/export/domain/`) builds the files:

- column names and values such as `identity` or `app_store` are the stored names, so a later import can read them back;
- dates as `YYYY-MM-DD`, money as a plain decimal in the currency's own minor digits plus its ISO code;
- RFC 4180 quoting, a UTF-8 byte order mark and CRLF lines so Excel reads non-ASCII text, and a leading `'` on text a spreadsheet would run as a formula;
- no scans, no scan text, no ids of other rows.

`FileSharer` (`core/services/file_sharer.dart`, `share_plus`) opens the system share sheet; the user picks where the file goes.

## 7. Environments and configuration

One Supabase project, `renewly`, serves local builds and production ([ADR 0002](decisions/0002-single-supabase-project.md)). Schema changes are tried on the local stack (`supabase start`) before they reach it.

| | Local builds | Store builds |
|---|---|---|
| Supabase project | `renewly` | `renewly` |
| App config | `app/env/dev.json` (git-ignored, copied from `dev.json.example`) | the same values, from a CI secret once releases are automated |
| Bundle ID | `com.sufyankamil.renewly` | `com.sufyankamil.renewly` |

Config is passed with `--dart-define-from-file`. Only the Supabase URL and publishable key go into the app. A build without it runs offline only, and sign-in says accounts are coming soon.

## 8. Family sharing (#78)

[ADR 0004](decisions/0004-family-sharing-chosen-items.md): a family has up to 6 accounts, and each person chooses what to share. A document or subscription is visible to the family only after its owner turns on **Share with family**. Members can see it but not change it. Settings, scans and scan text are never shared.

- **Tables:** `families` (name, `reset_at`), `family_members` (family, user, display name, owner or member, joined at; one family per user) and `family_invites` (code, expires at, used, cancelled). All have RLS and are read-only through the Data API; the app changes them through functions (`create_family`, `create_family_invite`, `cancel_family_invite`, `preview_family_invite`, `join_family`, `leave_family`, `remove_family_member`). Server side: #88, see [`supabase/README.md`](../supabase/README.md).
- **Columns:** `items.shared_with_family` and `subscriptions.shared_with_family`, `boolean not null default false`, set by the owner and synced like any other column. drift (schema v4, #92) mirrors them and adds a local `owner_id` on people, items and subscriptions: null for the user's own rows, the member's id on a read-only copy. Local `families` and `family_members` tables are refreshed on every sync, so names ("Shared by Sara") work offline. Repositories refuse to save or delete copies, and `all()` (Export) returns only the user's own rows.
- **Access:** members can select a shared row when `shared_with_family and user_id in (select public.my_family_member_ids())` (ADR 0004 called the helper `shares_family_with`; a set is checked once per query instead of once per row). Insert, update and delete stay owner-only. A person referenced by a shared item can be read for its name and kind.
- **Sync:** pulls accept other members' shared rows and keep them read-only in drift. Joining, leaving, being removed, or an item stopping being shared moves `families.reset_at`; a device that sees a new value (or no family any more) re-pulls the others' rows in full and drops the ones it no longer gets.
- **App:** edit actions are hidden on rows the user doesn't own. Detail screens say "Shared by Sara" and "Scan on Sara's phone".
- **Reminders:** planned from every row in drift. A Settings switch, Shared by family (kept on the device, in `DevicePreferences`), leaves out rows the user doesn't own.
- **Screens:** the Share with family switch shows on the forms and the owner's detail screens only in a family. Others' rows are marked on lists, open read-only ("Shared by Sara", no edit actions) and aren't counted in You spend.
- **Backup and export:** only rows the user owns.

## 9. App lock (#76)

Settings → App lock asks for Face ID, Touch ID, a fingerprint or the device passcode before Renewly opens. It's kept on the device (`DevicePreferences`) and never syncs.

- `DeviceAuth` (`core/services/device_auth.dart`) wraps `local_auth`. A cancel or any error counts as not passed. Android needs `MainActivity` to be a `FlutterFragmentActivity` and the `USE_BIOMETRIC` permission. iOS needs `NSFaceIDUsageDescription`.
- `AppLockController` (`features/app_lock/data/`) locks on a cold start, and on return after `AppLockPolicy.grace` (30 seconds) away. The app lifecycle feeds it from `app.dart`: hidden is leaving, inactive covers the screen, and resumed is returning. While the system prompt is up, lifecycle changes don't count as leaving. Turning the switch on or off needs the prompt too.
- `AppLockGate`, the `MaterialApp.router` builder, puts `LockView` (`s-lock`) over everything while locked, and a plain cover while the app is out of the foreground, so the app switcher snapshot shows no documents.

## 10. Document types (#116)

[ADR 0005](decisions/0005-lead-times-and-linked-documents.md): a document may have a type from a catalogue built into the app. A type is what lets later work remind people when to start a renewal (#117) and warn when one document blocks another (#118).

- **Catalogue:** `DocumentType` (`features/items/domain/document_type.dart`), a pure-Dart enum. Each type has a stable `wire` key (`passport`, later `ae.residence_visa`), a category, a country (null for global types), a typical lead time in days, a checklist (`ChecklistStep`) and its dependencies (`requires`). Labels live in l10n (`docType*`, `checklist*`), through `DocumentTypeUi` in `presentation/widgets/document_type_ui.dart`. Tests check unique keys, valid dependencies with no cycles, and an Arabic label for every name.
- **Stored as text:** `items.doc_type` holds the key, nullable, 1 to 60 characters, with no list of allowed values. Supabase migration `20261213120000_document_types.sql`; drift schema v5. A key from a newer app is kept as it is and shown as "Other type" (`DocumentType.fromWire` returns null for it). It syncs and is exported like any other column.
- **Where you live:** `HomeCountryPreference` (`features/settings/data/home_country.dart`) is kept in `DevicePreferences` and never syncs. Until the user picks, it follows the device's region (`deviceRegionProvider`). `DocumentType.offeredIn` lists that country's types first, then the global ones.
- **Form:** `ItemFormViewModel.setDocType` sets the type and its category, and suggests reminders (`suggestedReminders`) unless the user has changed them.
