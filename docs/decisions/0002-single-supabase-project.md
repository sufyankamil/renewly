# 0002 — One Supabase project for development and production

- **Status:** Accepted
- **Date:** 2026-12-12
- **Issue:** #67

## Context

The first plan was two hosted Supabase projects: `renewly-dev` for local builds and `renewly-prod` for store builds, with local builds never pointing at production. Only one project, `renewly`, was ever created. Renewly is built by one person, and a second project means a second set of keys, migrations applied twice, and settings that drift apart.

## Decision

Use the single hosted project `renewly` for local builds and production. Local builds read its URL and publishable key from the git-ignored `app/env/dev.json`.

Safeguards that take the second project's place:

- Every migration is tried on the local stack (`supabase start`, `supabase db reset`, `supabase test db`) before `supabase db push`. CI runs the same checks on every PR that touches `supabase/`.
- The hosted schema changes only through migrations, never by hand in the dashboard.
- Testing on a device uses the developer's own account. Nobody runs destructive SQL against the hosted project by hand.
- Row Level Security still scopes every row to its owner, so a test account sees only its own data.

## Consequences

- Simpler: one project, one set of keys, one place to look.
- Local builds work on real user data. A bad migration or a buggy sync change reaches real users as soon as it runs, which is why migrations go through the local stack and CI first.
- Test accounts and their rows live beside real users. Delete them when they are no longer needed.
- If Renewly gets more contributors or real traffic, revisit this and add a separate development project. That would be a new ADR superseding this one.
