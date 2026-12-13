# Renewly backend (Supabase)

Database schema, Row Level Security and tests. Rules: [`../AGENTS.md`](../AGENTS.md) §5–6. Data flow: [`../docs/architecture.md`](../docs/architecture.md).

## What's stored here

Only **item details** that sync between a user's devices, and the details of items their owner shares with their family ([ADR 0004](../docs/decisions/0004-family-sharing-chosen-items.md)). Document images, OCR text, reminders, card numbers and document numbers are never stored in Supabase. The `extract-fields` Edge Function passes a scan's redacted text to the AI provider when the user asks for it, without storing or logging it ([ADR 0003](../docs/decisions/0003-ai-reading-sends-redacted-text.md)).

| Table | Holds |
|---|---|
| `people` | Owners of items: self, family, vehicle, home |
| `items` | Documents, warranties, receipts: title, category, dates, where the original is kept, reminder offsets |
| `subscriptions` | Recurring payments and trials: amount (integer minor units + ISO currency), cycle, next renewal and billing day (kept across short months), where subscribed, payment label, how to cancel |
| `user_settings` | Reminder defaults, reminder time, currency for new subscriptions (null follows the device), backup provider |
| `families` | A household of up to 6 accounts; `reset_at` tells devices to re-pull the others' shared rows |
| `family_members` | Who is in each family (one family per account), the name the others see, owner or member |
| `family_invites` | Single-use 8-character codes, one open per family, expiring after 7 days |
| `extraction_usage` | AI readings per user per UTC day, for the `extract-fields` daily limit (counts only) |

### Sync columns (every synced table)

| Column | Set by | Purpose |
|---|---|---|
| `id` | device | UUID (v7 preferred), so offline rows sync without remapping |
| `updated_at` | device | Last-write-wins conflict resolution. The `*_keep_newer` triggers skip an update older than the stored row |
| `server_updated_at` | server trigger | Pull cursor: "give me my rows changed since X" |
| `deleted_at` | device | Soft delete, so deletions reach other devices |

### Security

- RLS is on for every table; each policy is `to authenticated` **and** checks `(select auth.uid()) = user_id`. Updates also check `with check`, so a row can't be handed to another user.
- `anon` has no grants. `authenticated` is granted explicitly, because new tables aren't exposed to the Data API automatically.
- Items can only link to the same user's people (composite foreign key).
- **Family sharing (#88):** `items` and `subscriptions` have `shared_with_family`. Members of the owner's family can read a shared row (and the person it's for) but never change it: insert, update and delete stay owner-only. The read policies use `user_id in (select public.my_family_member_ids())`, which runs once per query.
  - The family tables are read-only through the Data API. Changes go through `security definer` functions that check the rules: `create_family`, `create_family_invite` (owner, returns the open code or a new one), `cancel_family_invite`, `preview_family_invite`, `join_family`, `leave_family`, `remove_family_member` (owner). Errors are short codes the app maps to its own text: `already_in_family`, `not_in_family`, `not_owner`, `family_full`, `invite_invalid`, `cannot_remove_self`, `not_a_member`.
  - Leaving or being removed turns that person's share switches off (moving `updated_at` forward). If the owner leaves, the member who joined earliest becomes owner; the last one out deletes the family. A row saved with the switch on by someone outside a family is stored with it off.
  - Joining, leaving, or a row stopping being shared moves `families.reset_at`, because members can no longer read a row they need to drop.
- `public.rls_auto_enable()` (hosted projects only, from Supabase's "enable RLS automatically" setting) can't be called through the API: migration `lock_down_rls_auto_enable` revokes `EXECUTE`. Its event trigger keeps working.
- `payment_label` rejects five or more digits in a row, even when split by spaces, dots, dashes, underscores or slashes, so a card number can't be stored by mistake (same rule as the app's `SubscriptionRules.isSafePaymentLabel`).

## Working on the schema

```bash
supabase migration new <name>   # always create migration files with the CLI
supabase db start               # local Postgres with all migrations (needs Docker)
supabase test db                # pgTAP tests in tests/database/
supabase db advisors            # security and performance checks
```

CI (`.github/workflows/supabase-ci.yml`) runs migrations, lint, advisors and tests on every PR that touches `supabase/`.

## Edge Functions

### `extract-fields` (#63)

Turns a scan's redacted OCR text into document fields with Gemini ([ADR 0003](../docs/decisions/0003-ai-reading-sends-redacted-text.md)).

- **Request:** `POST /functions/v1/extract-fields` with the user's `Authorization: Bearer <access token>` and `{"text": "..."}`. The text can be up to 20,000 characters.
- **Reply (200):** `{"type", "name", "issued", "expires"}`. Each is `{"value", "confidence"}` or `null`.
  - `type` is one of the app's `DocumentKind` names.
  - Dates are `YYYY-MM-DD`.
  - A field below 0.5 confidence, a date that isn't real, or a name with a long number or a letter-digit code comes back `null`.
  - If the model declines, all four are `null`.
- **Errors:**

  | Status | Body | When |
  |---|---|---|
  | 401 | `unauthorized` | No token, or the token isn't valid |
  | 400 | `bad_request` | Not JSON, or `text` is missing, empty or too long |
  | 429 | `limited` | The user's 20 readings for today (UTC) are used up |
  | 502 | `unavailable` | The AI provider failed |
  | 405 | `method_not_allowed` | Not a POST |

- **Allowance:** `claim_extraction(user)` (migration `extraction_usage`) counts readings per user per UTC day. Only the service role can call it, and the limit is in the function, so changing it takes a migration. A bad request doesn't use the allowance; a reading that fails at the provider does.
- **Privacy:** the function logs only the outcome (`ok`, `limited`, `provider_error TypeError`, ...), never the text or the reply. Nothing from the text is stored.
- **Model:** Gemini on the free tier, `gemini-3.5-flash-lite` by default (set the `GEMINI_MODEL` secret to change it), temperature 0, with structured outputs. If Gemini blocks the text for safety, all four fields come back `null`.
- **Free tier:** Google may use the text it receives to improve its products. Only billing-enabled projects are excluded (ADR 0003). The free quota belongs to the one key and is shared by all users. When it runs out the function returns 502 and the app keeps its on-device guesses.

```bash
cd supabase/functions/extract-fields
deno task test                  # unit tests: auth, allowance, body checks, reply cleaning
deno task check                 # type-check, lint, format
```

Deploy (from the repo root, after `supabase link`):

```bash
supabase secrets set GEMINI_API_KEY=...      # from Google AI Studio, free tier; never commit it
supabase db push                             # applies the extraction_usage migration
supabase functions deploy extract-fields
```

`SUPABASE_URL`, `SUPABASE_ANON_KEY` and `SUPABASE_SERVICE_ROLE_KEY` are provided to the function by the platform. To try it locally, run `supabase start`, then `supabase functions serve extract-fields --env-file supabase/functions/.env`, where the git-ignored `.env` holds `GEMINI_API_KEY`. Then call it with a signed-in user's access token.

### `delete-account` (#105)

Deletes the caller's account, as App Store Guideline 5.1.1(v) and Google Play require.

- **Request:** `POST /functions/v1/delete-account` with the user's `Authorization: Bearer <access token>`. No body: the account is always the token's.
- **Reply (200):** `{"deleted": true}`.
- **Errors:** 401 `unauthorized` (no or invalid token), 405 `method_not_allowed`, 502 `unavailable` (the deletion failed).
- **What goes:** the function calls `auth.admin.deleteUser` (hard delete, so the email can sign up again). Every table references `auth.users` with `on delete cascade` (people, items, subscriptions, user settings, AI reading counts, family membership, invites the user created), so the rows go with it. `after_family_member_left` hands a family over to the member who joined first, or deletes a family left with nobody, and marks it so the others' devices drop the shared copies. `tests/database/account_deletion.test.sql` checks all of this.
- **Privacy:** logs only the outcome (`deleted`, `unauthorized`, `failed TypeError`), never who asked.

```bash
cd supabase/functions/delete-account
deno task test
deno task check
supabase functions deploy delete-account     # from the repo root, after `supabase link`
```

It needs no secrets of its own: `SUPABASE_URL`, `SUPABASE_ANON_KEY` and `SUPABASE_SERVICE_ROLE_KEY` come from the platform.

## Environments

There is one hosted project, `renewly`, used by local builds (`app/env/dev.json`) and store builds alike ([ADR 0002](../docs/decisions/0002-single-supabase-project.md)). It holds real user data.

Try every migration on the local stack first (`supabase start`, then `supabase db reset` and `supabase test db`). Then apply it to the hosted project with `supabase link` and `supabase db push`. Never change the hosted schema by hand in the dashboard, and never run destructive SQL against it.
