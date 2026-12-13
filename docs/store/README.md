# Store listing pack

Everything needed to put Renewly on the App Store, and on Google Play where it costs little
extra. Written for version 1.0 (`app/pubspec.yaml`: `version: 1.0.0+1`). Issue: #104.

| File | What's in it |
|---|---|
| [`listing.md`](listing.md) | Name, subtitle, promotional text, description, keywords, category and URLs, in English and Arabic, for both stores |
| [`screenshots.md`](screenshots.md) | Which screens to capture (wireframe screen IDs), sample data, captions and device sizes |
| [`privacy.md`](privacy.md) | App Privacy questionnaire (Apple) and Data safety form (Google Play) drafts |
| [`review.md`](review.md) | Age rating, export compliance, content rights, and the notes for App Review |
| [`technical-gaps.md`](technical-gaps.md) | What the repo already has and what blocks submission, with an issue for each gap |

## Decisions

Made by the product owner on 2026-12-13.

| Question | Answer |
|---|---|
| Store name | **Renewly: Expiry Reminders**. The name under the icon stays **Renewly**. |
| Support email | Not set up yet. The pack says `SUPPORT_EMAIL`; replace it everywhere before submitting. |
| Price | Free, no in-app purchases in 1.0. A paid plan comes later. |
| Regions | All countries and regions both stores offer. |
| Languages | English (primary) and Arabic, as in the app. |

Still open: the website domain. Every URL below uses `https://WEBSITE_DOMAIN/…` until the site
is hosted (#109).

## Before you press Submit

Blocking for the App Store (each has its own issue):

- [ ] Delete account in Settings: #105
- [ ] Privacy manifest for the Runner target, encryption flag in Info.plist: #106
- [ ] Privacy policy, terms and support pages, hosted on a public URL: #109
- [ ] Settings links to the privacy policy, terms and support: #111
- [ ] No unfinished features in the build (social sign-in buttons, Plan row): #110
- [ ] Release CI with signing, so builds reach TestFlight: #108

Blocking for Google Play only:

- [ ] Upload key, app label, INTERNET permission: #107

Then, in the store consoles:

- [ ] Replace `SUPPORT_EMAIL` and `WEBSITE_DOMAIN` in this pack, then paste the text
- [ ] Create a review account (see [`review.md`](review.md)) and put its password only in App Store Connect and Play Console, never in the repo
- [ ] Capture screenshots (see [`screenshots.md`](screenshots.md))
- [ ] Answer App Privacy, Data safety, age rating and export compliance from this pack
- [ ] Set price to Free and availability to all regions
- [ ] Turn on Play App Signing and add its SHA-1 to the Google Cloud OAuth Android client used for Drive backup (see [`technical-gaps.md`](technical-gaps.md))

When the app or its data handling changes, update this pack in the same PR, especially
[`privacy.md`](privacy.md): store privacy answers must match what the app does.
