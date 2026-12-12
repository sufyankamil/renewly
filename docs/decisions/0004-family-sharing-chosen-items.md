# 0004 — Family sharing shares only the items each person chooses

- **Status:** Proposed
- **Date:** 2026-12-12
- **Issue:** #78

## Context

Settings shows **Family sharing** as *Coming soon*. A household keeps track of some of the same renewals: the car insurance, the children's passports, a shared streaming plan. But not everything one person tracks is the others' business. Today every Supabase row belongs to one account (`user_id`), and Row Level Security lets only that account read it.

We had two options: share each member's whole account, or let each person choose what to share. The product owner chose **only what each person shares**. Nothing is visible to the family until its owner shares it.

## Decision

### What is shared

- **Nothing by default.** Each document and subscription has a **Share with family** switch, off to start. It appears on the review and subscription forms and on the detail screens.
- **A shared item is shared with the whole family.** There is no choosing particular members; a later ADR can add that.
- **Family members can only see shared items.** They can't edit, delete, renew or cancel them. Only the owner, the person who added the item, can change it or stop sharing it. Members see "Shared by Sara".
- **What a member sees:** the item's details, its reminders, and the name of the person it's for (for example "Adam"), so the Vault can group it. Other people records aren't shared.
- **Never shared:** items the owner hasn't shared, settings, scan images and scan text. Scans stay on the phone that took them (AGENTS.md §6). Members see "Scan on Sara's phone".
- **Stopping sharing** removes the item from the other members' phones at their next sync.

### Families and roles

- **One family per account, up to 6 members.**
- **Signed in only.** A family is made of accounts, and there is no sharing without sync.
- **The owner** created the family. They can invite and remove members. Any member can leave.
- If the owner leaves, the member who joined earliest becomes the owner. When the last member leaves, the family is deleted.

### Invites

- **A code, not an email.** The owner creates an invite: 8 characters, without look-alike letters, single use, expiring after 7 days. They send it through the share sheet; the app asks for no one's email address.
- The person invited enters the code in Settings → Family sharing → Join with a code. The screen says that the family will see only what they choose to share, and that they'll see what the others share.

### Leaving or being removed

- Items others shared disappear from your phone at the next sync, and the items you shared disappear from theirs.
- Your items stay yours. Their **Share with family** switches turn off, so joining another family later shares nothing until you choose again.

### Reminders

- Shared items remind every member's phone, using that phone's own reminder settings.
- A new switch, Settings → Reminders → **Shared by family**, turns those off. It is on to start.

### Backup and export

- Backup to your own cloud (#65) and Export (#74) cover only the items you own. Each member backs up their own.

### Server

- New tables `families`, `family_members` and `family_invites`, all with RLS.
- `items` and `subscriptions` get a `shared_with_family boolean not null default false` column, set by the owner and synced like any other column.
- New select policies on `items` and `subscriptions`: the owner, or `shared_with_family and public.shares_family_with(user_id)`. The helper is `security definer`. Insert, update and delete stay owner-only.
- `people` gets a select policy for a person referenced by an item shared with someone's family, limited to the name and kind the app needs.
- Joining, leaving, or a change to a shared item resets what the device pulls from others, so the next sync fetches or drops their rows in full.
- pgTAP tests cover every policy: unshared rows are hidden, shared rows are read-only to members, and former members can no longer read.

## Consequences

- AGENTS.md §6, `docs/architecture.md` (new §8) and the wireframes (`s-family`, `s-family-invite`, `s-family-join`, and notes on the forms and detail screens) describe this.
- A member's shared items reach other people's phones. The share switch, the join screen and the privacy copy in Settings → About and on the website say so.
- Members can't fix a mistake in someone else's shared item; they have to ask its owner. If that proves awkward, a later ADR can let members edit shared items.
- Sync must accept read-only rows owned by others, and the app must hide edit actions on them.
- Signing in with a different account (#55) still replaces the device's data.
- Plan limits (Settings → Plan) are undecided. Family sharing ships free and may become a paid feature later. That would be a product decision with its own ADR.
