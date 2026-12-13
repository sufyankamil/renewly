# Privacy answers

Drafts for **App Privacy** (App Store Connect) and **Data safety** (Play Console). They follow
from AGENTS.md §6, [ADR 0003](../decisions/0003-ai-reading-sends-redacted-text.md) (AI reading)
and [ADR 0004](../decisions/0004-family-sharing-chosen-items.md) (family sharing), and from
what the code does today. If any of those change, change this file in the same PR.

## What leaves the phone, and where it goes

| Data | Leaves the phone? | Goes to | When |
|---|---|---|---|
| Document images, scan pages | No | | Never (AGENTS.md §6) |
| Full OCR text of a scan | No | | Never |
| Redacted scan text (ID, card and long numbers removed) | Yes | Our Edge Function `extract-fields`, then Google Gemini API (free tier) | Only when a signed-in user asks for AI reading on a scan, after being told Google may use it to improve its products. Not stored or logged on our server (ADR 0003) |
| AI reading count per user per day | Stored | Supabase (`extraction_usage`) | Each AI reading, for the daily limit of 20 |
| Email address, password hash, user ID | Yes | Supabase Auth | Signing up or logging in |
| Item details: titles, categories, document types, dates, notes, "where the original is kept", people's names, reminder offsets | Yes | Supabase (`items`, `people`) | Signed in with sync on |
| Subscription details: name, price (`amount_minor` + currency), cycle, renewal date, "subscribed via", card label, cancel link and steps | Yes | Supabase (`subscriptions`) | Signed in with sync on |
| Settings (default reminders, currency, backup provider) | Yes | Supabase (`user_settings`) | Signed in |
| Family name, member display names, invites | Yes | Supabase (`families`, `family_members`, `family_invites`) | Only when the user creates or joins a family |
| Details of items an owner shares with their family | Yes | The other members' phones, read-only | Only items the owner switched to shared (ADR 0004) |
| Backup file (zip) | Yes | The user's **own** iCloud Drive or Google Drive app folder | When the user backs up. We can't read it |
| Export file | Yes | Wherever the user sends it with the share sheet | When the user exports |
| ML Kit diagnostics (Android only) | Yes | Google | When the scanner and on-device text recognition run (see below) |

Not collected at all: location, contacts, photos library, health, browsing history, search
history, purchases, advertising ID. No ads, no analytics, no crash reporting, no tracking
SDKs. An app used without an account sends nothing to our servers.

Supabase is our processor (hosting, database, auth), so what it holds counts as collected by
us. Supabase keeps request logs with IP addresses for a short time; we don't use them to
locate or identify anyone, so they aren't declared as location.

## App Store: App Privacy

**Do you or your third-party partners collect data from this app?** Yes.

Tracking (App Tracking Transparency): **No data is used to track.** No `NSUserTrackingUsageDescription`,
no tracking domains.

| Category → data type | Purposes | Linked to user | Tracking |
|---|---|---|---|
| Contact Info → **Email Address** | App Functionality | Yes | No |
| Contact Info → **Name** (family display name) | App Functionality | Yes | No |
| Identifiers → **User ID** (Supabase account ID) | App Functionality | Yes | No |
| Financial Info → **Other Financial Info** (subscription prices, card labels such as "Visa ending 4821") | App Functionality | Yes | No |
| User Content → **Other User Content** (item and subscription details; redacted scan text for AI reading) | App Functionality, Other Purposes (Google may use AI reading text to improve its products) | Yes | No |
| Usage Data → **Product Interaction** (daily count of AI readings) | App Functionality | Yes | No |

Not declared:

- **Photos or Videos**, **Emails or Text Messages**, other content: images and full OCR text never leave the phone.
- **Backups** in the user's own iCloud: Apple's definition of "collect" is data that leaves the device in a way we or our partners can access. We can't access the user's iCloud.
- **Diagnostics**: nothing on iOS (scanning uses Apple VisionKit and Vision on the device).
- Data from people who never sign in: none leaves the phone.

Judgment calls, decided conservatively:

- Redacted scan text goes through our server tied to the request's account, though it isn't stored. It's declared as linked.
- Subscription prices and card labels are declared as Other Financial Info even though no payment happens in the app.

The privacy manifest (`PrivacyInfo.xcprivacy`, #106) must list the same collected data types.

## Google Play: Data safety

**Does your app collect or share any of the required user data types?** Yes.

**Is all of the user data collected by your app encrypted in transit?** Yes (HTTPS to Supabase,
Google APIs).

**Do you provide a way for users to request that their data is deleted?** Yes: in the app
(Settings → Delete account, #105) and at `https://WEBSITE_DOMAIN/support#delete-account` (#109).
Both must be live before this answer is true.

| Category → type | Collected | Shared | Optional? | Purposes |
|---|---|---|---|---|
| Personal info → **Email address** | Yes | No | Optional (account is optional) | Account management, App functionality |
| Personal info → **Name** | Yes | No | Optional (families only) | App functionality |
| Personal info → **User IDs** | Yes | No | Optional | Account management, App functionality |
| Financial info → **Other financial info** | Yes | No | Optional (sync only) | App functionality |
| App activity → **Other user-generated content** | Yes | **Yes** (redacted scan text to Google for AI reading) | Optional | App functionality |
| App activity → **App interactions** (AI reading count) | Yes | No | Optional | App functionality, Fraud prevention, security, and compliance |
| App info and performance → **Diagnostics** | Yes (ML Kit) | No | Collected only when scanning | Analytics |
| Device or other IDs → **Device or other IDs** | Yes (ML Kit per-installation ID) | No | Collected only when scanning | Analytics |

Notes:

- **Shared with Google (AI reading).** Play doesn't count transfers to a service provider that processes data only on our behalf as sharing. On Gemini's free tier, Google may use the text for its own products, so it's declared as shared, to be safe. If we move to a paid Gemini project (no training on prompts), this can become "not shared". The Play exemption for user-initiated transfers could also apply, but declaring it is the safer reading.
- **ML Kit.** The Android build bundles ML Kit Text Recognition (`com.google.mlkit:text-recognition`) and the scanner uses Google's ML Kit document scanner. Google's [ML Kit data disclosure](https://developers.google.com/ml-kit/android-data-disclosure) says ML Kit sends diagnostics and usage analytics (device model and OS, app package and version, performance, API configuration, event types, error codes, and a per-installation identifier) to Google over HTTPS, not shared with third parties. There's no documented switch to turn it off. Recheck that page before each submission.
- **Google Drive backup** goes to the user's own Drive app folder through the `drive.appdata` scope. We can't access it, so it isn't declared as collection.
- **Photos and videos, Files and docs**: not collected. Scans stay on the phone.
- **Location**: not collected. Server logs hold IP addresses but they aren't used to find location.

## Privacy policy

The public policy (#109) must say all of the above in plain words, including, for AI reading,
that Google may keep and use the redacted text to improve its products (ADR 0003), and for
family sharing, that shared item details reach the other members' phones (ADR 0004).
