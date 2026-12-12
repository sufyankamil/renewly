# 0004 — Family sharing shares everything in the family

- **Status:** Proposed
- **Date:** 2026-12-12
- **Issue:** #78

## Context

Settings shows **Family sharing** as *Coming soon*. A household keeps track of the same renewals: passports, car insurance, streaming plans. Each person now keeps their own copy, or one person keeps everyone's. Today every Supabase row belongs to one account (`user_id`), and Row Level Security lets only that account read it.

We had two options: share each member's whole account, or let each person pick the items to share. The product owner chose **share everything**. It's simpler to explain and to use, and it fits a household that trusts each other.

## Decision

### What is shared

- **Everything, both ways.** A family member sees every document, subscription and person that every other member keeps, including what they added before joining. Nothing is hidden per item.
- **Every member can edit and delete** anything in the family, the way a shared household list works. Each row keeps its owner (`user_id`, the person who added it), and the app shows it ("Added by Sam"). Conflicts resolve as today: last write wins on `updated_at`.
- **Not shared:** settings (reminder time, currency, switches), scan images and scan text. Scans stay on the phone that took them (AGENTS.md §6). Other members see the details and "Scan on Sam's phone".

### Families and roles

- **One family per account, up to 6 members.**
- **Signed in only.** A family is made of accounts, and there is no sharing without sync.
- **The owner** created the family. They can invite and remove members. Any member can leave.
- If the owner leaves, the member who joined earliest becomes the owner. When the last member leaves, the family is deleted.

### Invites

- **A code, not an email.** The owner creates an invite: 8 characters, without look-alike letters, single use, expiring after 7 days. They send it through the share sheet; the app asks for no one's email address.
- The person invited enters the code in Settings → Family → Join a family. Before joining, the screen says that everyone in the family will see and can edit everything they keep, and that they will see everyone else's.

### Leaving or being removed

- Your own rows stay yours. Rows owned by others are removed from your phone at the next sync, and yours are removed from theirs.
- Edits others made to your rows while you were in the family are kept.

### Reminders

- Every member's phone reminds them of everything in the family, shared items included, using that phone's own reminder settings.
- A new switch, Settings → Reminders → **Family members' items**, turns off reminders for rows they don't own. It is on to start.

### Backup and export

- Backup to your own cloud (#65) and Export (#74) cover only the rows you own. Each member backs up their own.

### Server

- New tables `families`, `family_members` and `family_invites`, all with RLS.
- `people`, `items` and `subscriptions` get read, update and delete policies for "the owner, or someone in the owner's family", through a `security definer` helper `public.shares_family_with(owner uuid)`. Inserting stays owner-only (`user_id = auth.uid()`).
- Joining or leaving resets the device's pull cursor, so the next sync fetches or drops the other members' rows in full.
- pgTAP tests cover every policy, including a former member who can no longer read.

## Consequences

- AGENTS.md §1 and §6, `docs/architecture.md` (new §8) and the wireframes (`s-family`, `s-family-invite`, `s-family-join`) describe this.
- Everyone in a family can change or delete everyone else's items. That's deliberate. If misuse becomes a problem, a later ADR can add per-item locks or read-only members.
- Choosing items one by one, or sharing with only some members, would need a new ADR and a per-row sharing table.
- A member's data reaches other people's phones. The join screen and the privacy copy in Settings → About and on the website must say so.
- Rows now arrive from other accounts, so sync must accept rows whose `user_id` isn't the signed-in user. Signing in with a different account (#55) still replaces the device's data.
- Plan limits (Settings → Plan) are undecided. Family sharing ships free and may become a paid feature later. That would be a product decision with its own ADR.
