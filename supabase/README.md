# Renewly backend (Supabase)

Database schema, Row Level Security and tests. Rules: [`../AGENTS.md`](../AGENTS.md) §5–6. Data flow: [`../docs/architecture.md`](../docs/architecture.md).

## What's stored here

Only **item details** that sync between a user's devices. Document images, OCR text, reminders, card numbers and document numbers never reach Supabase.

| Table | Holds |
|---|---|
| `people` | Owners of items: self, family, vehicle, home |
| `items` | Documents, warranties, receipts: title, category, dates, where the original is kept, reminder offsets |
| `subscriptions` | Recurring payments and trials: amount (integer minor units + ISO currency), cycle, next renewal and billing day (kept across short months), where subscribed, payment label, how to cancel |
| `user_settings` | Reminder defaults, reminder time, currency for new subscriptions (null follows the device), backup provider |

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

## Environments

There is one hosted project, `renewly`, used by local builds (`app/env/dev.json`) and store builds alike ([ADR 0002](../docs/decisions/0002-single-supabase-project.md)). It holds real user data.

Try every migration on the local stack first (`supabase start`, then `supabase db reset` and `supabase test db`). Then apply it to the hosted project with `supabase link` and `supabase db push`. Never change the hosted schema by hand in the dashboard, and never run destructive SQL against it.
