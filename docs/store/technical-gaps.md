# Technical audit for submission

What the repo had on 2026-12-13 (`main` at 2556a3d), and what still blocks the App Store or
Google Play. Each blocking gap has its own issue; this PR changes no code.

## What's already in place

| Item | iOS | Android |
|---|---|---|
| Bundle ID / application ID | `com.sufyankamil.renewly` | `com.sufyankamil.renewly` (namespace too) |
| Team | `5S8C3WYSVK`, automatic signing | |
| Version | `1.0.0+1` from `pubspec.yaml` → `FLUTTER_BUILD_NAME` / `FLUTTER_BUILD_NUMBER` | `versionName` / `versionCode` from Flutter |
| Minimum OS | iOS 15.0 | Flutter's default `minSdk`; `compileSdk` 37 |
| Devices | iPhone and iPad (`TARGETED_DEVICE_FAMILY = "1,2"`) | Phones and tablets |
| Display name | `Renewly` | `renewly` (lowercase, #107) |
| App icon | Full set incl. 1024 × 1024, opaque (no alpha), from the "Fresh & calm" design (dcad121) | Adaptive icon (`mipmap-anydpi-v26`) and density mipmaps |
| Launch screen | `LaunchScreen.storyboard`, white background with a transparent 1 px image | `LaunchTheme` (`values` and `values-night`) |
| Localizations | `CFBundleLocalizations` en, ar; `InfoPlist.strings` in both | `values` resources follow Flutter l10n |
| Permission strings | `NSCameraUsageDescription`, `NSFaceIDUsageDescription`, both localized | `CAMERA` (camera feature optional), `USE_BIOMETRIC`, `RECEIVE_BOOT_COMPLETED`; `POST_NOTIFICATIONS` and `VIBRATE` merged from flutter_local_notifications |
| Notifications | Asks at runtime (`local_notification_permission.dart`) | Asks at runtime on Android 13+; inexact alarms, so no exact-alarm permission |
| Capabilities | iCloud Documents, container `iCloud.com.sufyankamil.renewly` (backup) | Google Drive `drive.appdata` through Play services auth (backup) |
| Third-party privacy manifests | Shipped by the plugins (shared_preferences, local_auth, url_launcher, package_info_plus, share_plus, flutter_local_notifications, flutter_timezone, app_settings, app_links, cunning_document_scanner) | n/a |
| Secrets | Supabase URL and publishable key via `--dart-define-from-file`, file git-ignored | same |
| Tracking / ads SDKs | None | None |
| Website | One static page, no cookies, no analytics, not hosted yet | |

## Blocking gaps

| Gap | Store | Rule | Issue |
|---|---|---|---|
| No way to delete the account in the app (and no web page for it) | Both | App Store 5.1.1(v); Play account deletion policy | #105 |
| No privacy manifest for the Runner target, though `AppDelegate.swift` reads file modification dates (`contentModificationDateKey`), a required-reason API (`C617.1`); `ITSAppUsesNonExemptEncryption` missing | App Store | ITMS-91053, privacy manifest requirements | #106 |
| No privacy policy, terms or support pages, and the site isn't hosted, so there are no URLs to submit | Both | App Store 5.1.1(i); Play User Data policy | #109 |
| The privacy policy can't be opened from inside the app | App Store (Play recommends) | App Store 5.1.1(i) | #111 |
| "Continue with Apple / Google" buttons that always fail, and a "Coming soon" Plan row | App Store | 2.1 App completeness; 4.8 if Google sign-in ships without Apple | #110 |
| No signing or upload path from CI (TestFlight / App Store) | App Store | (process) | #108 |
| Release build signed with the debug key; lowercase label; `INTERNET` declared only in debug/profile manifests | Play | Play App Signing | #107 |

## Not blocking, worth doing

- **Play App Signing and Drive backup.** Once Play re-signs the app, Google Sign-In for the
  Drive backup only works if the Play app-signing certificate's SHA-1 (and the upload key's) is
  added to the Android OAuth client in Google Cloud. Without it, backup fails for Play installs
  only. Also publish the OAuth consent screen to production with the app's name, logo and
  privacy policy URL. Tracked in #107's scope as a release-time step.
- **iCloud container in production.** The App ID needs the iCloud capability with the same
  container, and the distribution profile must include it (#108). Test a backup and restore
  from a TestFlight build, which uses the production iCloud environment.
- **Launch screen in dark mode.** The storyboard background is fixed white, so dark-mode users
  get a white flash. A system background colour (or the brand colour) would fix it. Cosmetic.
- **iPad layout.** iPad screenshots are required while the target includes iPad. If iPad
  layouts aren't reviewed, consider iPhone-only for 1.0 (see [`screenshots.md`](screenshots.md)).
- **Landscape on iPhone.** `UISupportedInterfaceOrientations` includes landscape. Check the
  main screens rotate cleanly or limit iPhone to portrait.
- **Version numbering.** Keep `version:` in `pubspec.yaml` as the marketing version (1.0.0) and
  let CI set the build number from the run number (#108), so builds never collide.
- **Gemini on a paid project.** Moving AI reading to a billing-enabled Gemini project would
  stop Google using the text, and simplify both privacy forms ([`privacy.md`](privacy.md)).
  That would need a new ADR superseding the free-tier part of ADR 0003.
- **Screenshot automation.** An `integration_test` that seeds sample data and captures the eight
  screens would make store updates repeatable.

## Checked and fine

- **Icons:** the 1024 × 1024 marketing icon has no alpha channel, as App Store Connect requires.
- **Required-reason APIs in plugins:** each iOS plugin in use ships its own `PrivacyInfo.xcprivacy`;
  Flutter's engine ships one too. Only the app's own Swift code needs the new manifest (#106).
- **Permission strings:** every iOS permission the app asks for has a localized usage string.
  No photo library, location, contacts, microphone or tracking permission is requested.
- **Sign in with Apple:** not required while only email sign-in works (4.8 applies to
  third-party or social login). Required again when Google sign-in is added.
- **Account data on deletion:** every table referencing `auth.users` uses `on delete cascade`
  (or `set null` for `family_invites.used_by`), so deleting the auth user removes the account's
  rows. Families left without members need handling (#105).
- **Encryption:** only HTTPS and OS encryption, so exempt (see [`review.md`](review.md)).
