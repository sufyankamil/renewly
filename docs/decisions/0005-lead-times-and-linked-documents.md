# 0005 — Reminders that know how long a renewal takes, and documents that depend on each other, for expats in the Gulf

- **Status:** Proposed
- **Date:** 2026-12-13
- **Issue:** #115

## Context

Many apps remind people before something expires, and several of them are called "Renewly". Ours does the same thing at the moment: each document reminds 60, 30 and 7 days before it expires, whatever it is.

That breaks down where it matters most:

- **Some renewals take weeks.** A reminder 30 days before a passport expires can already be too late. A reminder 60 days before a gym membership ends is just noise.
- **Some renewals are blocked by another document.** A residence visa usually can't be renewed on a passport that is about to expire. Car registration needs valid insurance. People find this out at the counter.
- **Expats carry the most of these.** In the UAE and Saudi Arabia a household tracks residence visas, ID cards, work permits, car registration, tenancy and insurance for every member, and late renewals often bring daily fines. The app already speaks English and Arabic.

The product owner chose to make these three points what sets the app apart.

## Decision

### Document types

- The app ships a **catalogue of document types**, written in pure Dart and versioned with the app. No server or remote config is involved.
- Each type has a stable key (for example `ae.residence_visa` or `passport`), a category, a country (or global), a **typical lead time** in days, a **checklist** of what is usually needed, and **dependency rules**.
- A document may have a type. It is optional: an untyped document works exactly as today.
- Labels and checklists go through l10n, in English and Arabic.
- Every lead time and dependency in the catalogue cites an official source and the date it was checked. The app presents them as **typical estimates** and tells people to confirm with the issuing authority. It quotes no fine amounts.
- A key the app doesn't know, from a newer version, is kept and shown as "Other".

### Lead times: remind when to start

- For a typed document, **start by = expiry − lead time**.
- The app reminds ahead of the start-by date and on it, as well as before expiry. Home shows "Start renewal by 10 Jan · expires 14 Mar" and sorts by the start-by date.
- The user can change the lead time on any document. Checklist ticks stay on the device.

### Linked documents

- A dependency rule reads: *type A needs type B valid for at least N days on A's start-by date.*
- Documents are **linked automatically** when they belong to the same person (`personId`) and match a rule. There are no manual links and no new table.
- The app warns when a needed document is missing or expires too soon, on Home and on the document's detail. It also reminds about the blocking document early enough to renew it first.

### Launch market

- **The UAE and Saudi Arabia first**, plus global types (passport, national ID, driving licence, car registration and insurance, health insurance) for everyone.
- Settings → **Where you live** (country) filters the type picker. It is suggested from the device region and stored only on the device.
- The store listing and website lead with this story, under a new name (#120).

### What syncs

- Only the type key and the lead-time override sync, as new nullable columns on `items`. RLS doesn't change.
- The catalogue, the country setting and checklist ticks stay on the device. Nothing about this sends new personal data off the phone.

## Consequences

- Work is split into #116 (catalogue and type field), #117 (lead-time reminders), #118 (linked documents), #119 (UAE and Saudi types) and #120 (name and listing).
- Keeping the catalogue correct is ongoing work: rules change, and every value needs a source. Outdated values only make a reminder early or late; they never block the user.
- Automatic links cover the common cases without new synced data. If people need to link documents by hand, or across family members, a later ADR can add that.
- Other GCC countries can follow by adding catalogue entries, with no schema change.
- The reminder planner gets a new reminder kind, and the 64-pending limit on iOS is shared with it.
