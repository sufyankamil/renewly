# Releasing to TestFlight and the App Store

Two manual GitHub Actions workflows build and ship the iOS app (#108). Neither runs on push or
merge, and neither releases a version to the public: a person presses the button in App Store
Connect after Apple approves it.

| Workflow | What it does | Inputs |
|---|---|---|
| **TestFlight Upload** (`.github/workflows/testflight.yml`) | Analyzes and tests, builds a signed release IPA with production config, uploads it to TestFlight | `whats_new`: the "What to Test" text |
| **App Store Release** (`.github/workflows/app-store-release.yml`) | Submits a TestFlight build that has finished processing for App Store review, with manual release | `build_number`, optional `app_version`, `whats_new` (blank for 1.0.0) |

The lanes they call live in `app/ios/fastlane/Fastfile`; Bundler pins fastlane in
`app/ios/Gemfile.lock`.

## Version and build numbers

- **Version** (`CFBundleShortVersionString`) comes from `version:` in `app/pubspec.yaml`, the part
  before `+` (1.0.0 now). Bump it in a PR before shipping a new App Store version.
- **Build number** (`CFBundleVersion`) is the TestFlight workflow's run number, so each upload is
  unique and higher than the last. The run's summary shows it; pass that number to App Store
  Release. The `+1` in `pubspec.yaml` only matters for local builds.

## Shipping a version

1. Merge everything for the version into `main`, with the version bumped in `pubspec.yaml`.
2. Actions → **TestFlight Upload** → Run workflow on `main`. Write what testers should try.
3. Wait for the build to finish processing in App Store Connect (TestFlight tab, usually 5–30
   minutes), then test it from TestFlight on a real phone. Check iCloud backup and restore, which
   uses Apple's production iCloud only in TestFlight and App Store builds.
4. Fill in the version's page in App Store Connect from [`listing.md`](listing.md) (first time
   only, or when the listing changes), including screenshots, App Privacy and review notes.
5. Actions → **App Store Release** → Run workflow with the build number from step 2. For 1.0.0
   leave **whats_new** blank (App Store Connect doesn't accept it on a first version); after that,
   write the What's New text.
6. When Apple approves, release the version in App Store Connect.

Until `ITSAppUsesNonExemptEncryption` is in `Info.plist` (#106), each TestFlight build shows
"Missing Compliance": answer it once per build in App Store Connect (the app only uses exempt
encryption, see [`review.md`](review.md)). App Store Release answers it on submission.

## One-time setup

### 1. Apple Developer portal

- App ID `com.sufyankamil.renewly` (team `5S8C3WYSVK`) with the **iCloud** capability, with iCloud Documents and the
  container `iCloud.com.sufyankamil.renewly` (see
  `app/ios/Runner/Runner.entitlements`).
- An **Apple Distribution** certificate. Export it with its private key from Keychain Access as a
  `.p12` with a password.
- An **App Store Connect** provisioning profile for that App ID and certificate. Create it after
  the iCloud capability is on, or regenerate it, so the profile includes the container.

### 2. App Store Connect

- Create the app record: platform iOS, name **Renewly: Expiry Reminders**, primary language
  English (U.S.), bundle ID `com.sufyankamil.renewly`, SKU for example `renewly-ios`.
- Users and Access → Integrations → App Store Connect API → generate a **Team key** with the
  **App Manager** role. Download the `.p8` (only possible once) and note the key ID and issuer ID.

### 3. GitHub

Both workflows run in a GitHub **environment** called `release` (Settings → Environments). Put
the secrets there rather than at repository level, and consider adding yourself as a required
reviewer, so every release run waits for an approval.

| Secret | What to put in it |
|---|---|
| `BUILD_CERTIFICATE_BASE64` | `base64 -i distribution.p12 \| pbcopy` |
| `P12_PASSWORD` | The `.p12` export password |
| `BUILD_PROVISION_PROFILE_BASE64` | `base64 -i Renewly_App_Store.mobileprovision \| pbcopy` |
| `KEYCHAIN_PASSWORD` | Any long random string (a throwaway keychain on the runner) |
| `APP_STORE_CONNECT_API_KEY_ID` | The API key's ID |
| `APP_STORE_CONNECT_ISSUER_ID` | The issuer ID shown above the keys list |
| `APP_STORE_CONNECT_API_KEY_BASE64` | `base64 -i AuthKey_XXXXXXXXXX.p8 \| pbcopy` |
| `SUPABASE_URL` | The `renewly` project URL (same as in `app/env/dev.json`) |
| `SUPABASE_PUBLISHABLE_KEY` | The project's publishable key (same as in `app/env/dev.json`) |

Only the publishable key ships in the app (AGENTS.md §6). Never add the service-role key or the
Gemini key here. The certificate, profile and API key are written to the runner's temporary
folder and deleted at the end of every run, pass or fail.

When the certificate or profile expires (yearly), replace the two secrets; nothing else changes.

## How signing works

Locally, the Runner target keeps **automatic** signing, so `flutter run` on a phone is unchanged.
In CI the workflow writes `app/ios/Flutter/Signing.xcconfig` (git-ignored, included optionally
from `Release.xcconfig`) to switch the Release build to **manual** signing with the installed
distribution profile, and fills the profile name into `app/ios/ExportOptions.plist`. The export
uses Apple's production iCloud environment.

## Running fastlane locally (rarely needed)

```bash
cd app/ios
bundle install
```

Then export `APP_STORE_CONNECT_API_KEY_ID`, `APP_STORE_CONNECT_ISSUER_ID` and
`APP_STORE_CONNECT_API_KEY_PATH` (a local `.p8` kept outside the repo) and run
`bundle exec fastlane beta ipa:../build/ios/ipa/renewly.ipa`. Prefer the workflows, so every
upload comes from a reviewed commit on `main`.

## Google Play

Not automated yet. It needs the upload key from #107 first; then a similar workflow can build a
signed AAB and upload it to the internal testing track.
