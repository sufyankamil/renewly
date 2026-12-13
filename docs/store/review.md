# Ratings, compliance and App Review notes

## Age rating

### App Store (age rating questionnaire)

Every content question is **None**, and every yes/no question is **No**:

| Question | Answer | Why |
|---|---|---|
| Cartoon or fantasy violence, realistic violence, prolonged graphic or sadistic violence | None | |
| Profanity or crude humour, mature or suggestive themes, sexual content or nudity, graphic sexual content | None | |
| Horror or fear themes | None | |
| Alcohol, tobacco or drug use or references | None | |
| Medical or treatment information | None | Health insurance cards can be stored, but the app gives no medical information |
| Simulated gambling, contests | None / No | |
| Unrestricted web access | No | Cancel links open in the system browser; there is no in-app browser |
| User-generated content | No | Nothing is published. Family sharing is a private, invite-only household of up to six people who see each other's chosen item details, read-only |
| Messaging and chat | No | No messages between users |
| Advertising | No | |
| Parental controls, age assurance | No | |

Expected rating: **4+**.

### Google Play (IARC questionnaire)

- Category: **Utility, Productivity, Communication, or Other**
- Violence, sex, language, controlled substances, gambling, horror: No
- Does the app let users interact or exchange content? **Yes**, to be safe: family members see the details of items others chose to share. Answer that it's limited to invited people and isn't moderated content.
- Does the app share the user's current location with other users? No
- Does the app allow users to purchase digital goods? No
- Does the app contain ads? No

Expected rating: **Everyone / PEGI 3 / USK 0**, possibly with the "Users Interact" notice.

Also in Play Console → App content: Target audience **18 and over** (or 13+; the app isn't
designed for children, which avoids Families policy requirements), News app: No, Government
app: No, Financial features: none, Health: none, COVID-19: No.

## Export compliance (encryption)

| Question (App Store Connect) | Answer |
|---|---|
| Does your app use encryption? | Yes: HTTPS (TLS) through the OS and standard libraries, and the iOS data protection the OS provides |
| Does it qualify for an exemption? | Yes: it only uses encryption that's exempt (standard protocols for authentication and secure connections, no proprietary encryption) |
| Documentation for France | Not needed (exempt encryption only) |

So `ITSAppUsesNonExemptEncryption` = `NO` goes into `Info.plist` (#106), and App Store Connect
stops asking on every build. The release workflow answers the same (#108). No year-end
self-classification report is needed for exempt-only encryption under the current EAR rules,
but recheck if a custom crypto library is ever added.

Google Play has no separate encryption question; the app is distributed worldwide without a
declaration under the same exemption.

## Content rights

**Does your app contain, show or access third-party content?** No. The subscription picker
lists service names as plain text (no logos or artwork), and nothing is streamed or shown from
other services.

## Sign-in information for App Review

Create two accounts in the production Supabase project (there's only one project, ADR 0002)
before submitting. Use addresses you control, for example plus-addresses of `SUPPORT_EMAIL`,
confirm both emails, and put the passwords **only** in App Store Connect (App Review
Information → Sign-in required) and Play Console (App access). Never commit them.

- **Account A** (given to the reviewer): has synced sample items and subscriptions (see
  [`screenshots.md`](screenshots.md)), owns a family named "Review household".
- **Account B**: a member of that family who shares two items with it, so the reviewer sees
  read-only shared items without needing a second device.

The AI reading daily limit is 20 per account, which is plenty for review.

## Notes for App Review (paste into "Notes")

```
Renewly works fully without an account. Everything below "Without an account" can be tested straight after install.

WITHOUT AN ACCOUNT
1. Open the app and skip past the welcome screens.
2. Tap + to add a document (for example a passport with an expiry date) or a subscription. Choose when to be reminded. Allow notifications when asked.
3. Home shows what's coming up; Search finds items; Vault lists documents.
4. Scan: tap + then Scan. The camera opens; scan any paper. Text is read on the device and the title and dates are suggested on the review screen. Images and text stay on the device.
5. Settings: App lock (Face ID or passcode), backup to the user's own iCloud Drive, export, language follows the device (English or Arabic).

WITH AN ACCOUNT (sync, AI reading, family sharing)
Open Settings, tap "Using Renewly without an account" at the top, choose Log in, and use the demo account provided in Sign-In Information. It already has sample items and belongs to a family.
- Sync: items appear after sign-in; changes sync when online.
- AI reading: scan a document, then tap "Improve with AI" on the form that opens. The app first explains that only the scan's text is sent, with ID and card numbers removed, never the images, and that it's processed by Google's Gemini API. Limit: 20 per day.
- Family: Settings > Family shows the family; items shared by the other member are read-only. Creating an invite shows a one-time code to send through the share sheet.
- Delete account: Settings > Account > Delete account, then Continue to delete. Please use a new account of your own for this, not the demo account, or let us know and we'll recreate it.

OTHER NOTES
- No in-app purchases, no ads, no tracking.
- Notifications are local reminders scheduled on the device; the app doesn't use push notifications.
- Camera is used only for scanning documents; Face ID only for App lock.
- Contact: SUPPORT_EMAIL
```

Check each step against the build being submitted: menu names above follow the wireframes
(`s-settings`, `s-auth`, `s-scan`, `s-review`, `s-family`). Update the notes if a label differs.

On Play Console → App content → **App access**: "All or some functionality is restricted",
with the same account and the same instructions.
