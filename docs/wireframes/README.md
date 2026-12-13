# Renewly — MVP wireframes

Low-fidelity wireframes for the Renewly MVP ([issue #1](https://github.com/sufyankamil/renewly/issues/1)).
They define **screens, content and navigation**. The visual design (light theme "Fresh & calm", [#49](https://github.com/sufyankamil/renewly/issues/49)) lives in `app/lib/core/theme/`; see [`docs/architecture.md`](../architecture.md#visual-design).

**Open the clickable version:** [`index.html`](index.html). Open it in any browser and click an outlined element to jump to the screen it leads to.

## Product in one line

Renewly reminds you before anything expires or renews (documents, warranties, subscriptions) and remembers where each one is: where the original is kept, where you subscribed, and how to cancel.

## Principles behind these screens

1. **Answer "what's next?" first.** Home is a timeline sorted by due date, not a file browser.
2. **Adding takes three taps or fewer.** Scan, pick a subscription, or type it in.
3. **Private by default.** Document images stay on the device, with optional backup to the user's own iCloud or Google Drive. Only item details sync to our backend. Card and document numbers are never stored.
4. **No account to start.** Sign-up is offered only when it adds value: backup, sync, AI scanning or family sharing.
5. **AI suggests, the user confirms.** Extracted fields are marked and editable before saving.

## Screen inventory

| # | Screen | ID | Purpose |
|---|--------|----|---------|
| 1 | Onboarding | `s-onboard` | 3 slides; start without an account |
| 2 | Sign up / Log in | `s-auth` | Apple, Google, email (Supabase Auth) |
| 3 | Home timeline | `s-home` | Overdue · This week · This month · Later |
| 4 | Add item chooser | `s-add` | Scan · Subscription · Manual · Import |
| 5 | Scan | `s-scan` | On-device document scanner + text recognition |
| 6 | Review details | `s-review` | Confirm AI-extracted fields; also the manual-entry form |
| 7 | Pick a subscription | `s-sub-pick` | Bundled catalogue of popular services |
| 8 | Subscription form | `s-sub-form` | Amount, cycle, renewal, subscribed via, paid with, trial |
| 9 | Subscriptions tab | `s-subs` | Monthly/yearly spend and list by next renewal |
| 10 | Subscription detail | `s-sub-detail` | Countdown, cost, how to cancel |
| 11 | Document detail | `s-doc-detail` | Expiry, where the original is, mark as renewed |
| 12 | Vault | `s-vault` | Browse by person or category |
| 13 | Search | `s-search` | Offline full-text search, including scanned text |
| 14 | Settings | `s-settings` | Account, backup, reminder defaults, app lock, plan |
| 15 | Family | `s-family` | Members, invite, leave (ADR 0004: only chosen items are shared) |
| 16 | Invite | `s-family-invite` | One-use code to share |
| 17 | Join a family | `s-family-join` | Enter a code; says only chosen items are shared |
| 18 | Lock screen | `s-lock` | App lock: Face ID, fingerprint or passcode |
| 19 | Delete account | `s-delete-account` | What you'd lose, what to do instead, then delete (#105) |

Bottom navigation: **Home · Vault · Subs · Settings**. Search is opened from the Home and Vault headers. The **+** button is on Home and Vault.

## Navigation map

```mermaid
flowchart LR
  onboard[Onboarding] -->|Get started| home[Home]
  onboard -->|Have account| auth[Sign up / Log in]
  home -->|+| add[Add chooser]
  add -->|Scan| scan[Scan] --> review[Review details]
  add -->|Manual| review
  add -->|Subscription| pick[Pick subscription] --> subform[Subscription form]
  review -->|Save| doc[Document detail]
  subform -->|Save| subdetail[Subscription detail]
  home --> doc
  home --> subdetail
  home --> search[Search]
  subs[Subscriptions tab] --> subdetail
  vault[Vault] --> doc
  vault --> search
  settings[Settings] -->|Sign up| auth
```

## Key flows

1. **Scan a passport:** Home → + → Scan → (auto-capture) → Review (AI fills the type, name and dates) → choose where the original is kept → Save → Document detail. Notification permission is requested now, after the first save.
2. **Track a subscription:** Home → + → Add subscription → Netflix → amount, cycle, renewal date, *App Store*, *Visa ending 4821* → Save.
3. **"How do I cancel this?":** Subs → Netflix → *How to cancel* card → Open cancel page.
4. **"Where's my fridge warranty?":** Search "fridge" → Samsung fridge warranty → receipt image and warranty date.
5. **Renewed my insurance:** Home → Car insurance (Overdue) → Mark as renewed → new expiry date → reminders reschedule.

## Data each screen needs (input for the schema)

**Item** (a document, warranty or receipt)
`id, title, category, person_id, issued_on, expires_on, original_location, notes, image_paths[] (device-local), ocr_text, reminder_offsets_days[], status (active | renewed | archived), created_at, updated_at`

**Subscription**
`id, service_key (catalogue, nullable), name, amount, currency, billing_cycle (weekly | monthly | yearly | custom), cycle_days (custom), next_renewal_on, subscribed_via (app_store | play_store | website | other), payment_label, is_trial, trial_ends_on, cancel_url, cancel_steps, reminder_offset_days, status (active | cancelled), started_on, created_at, updated_at`

**Person** · `id, name, kind (self | person | vehicle | home), avatar`

**Reminder** (device-local, derived) · `id, target_type, target_id, fire_at, notification_id`

**Settings** · `default_doc_offsets, default_sub_offset, reminder_time, currency, backup_provider, app_lock`

Synced to Supabase: Item (without image paths), Subscription, Person and settings.
Never leaves the device: images, Reminder rows.

## Out of MVP (noted on screens as "later")

Family sharing · reading receipts from forwarded emails · bank or card import · encrypted cloud storage for images · paywall details · widgets.

## Open questions for review

1. Free-plan limit: 10 items, or unlimited items with AI scanning limited instead?
2. Should AI scanning work without an account, with a small monthly quota?
3. Should the sample currency be the user's locale by default? (The wireframes use AED.)
4. Do we need a "Warranty" screen distinct from Document detail, or is a field variant enough?
