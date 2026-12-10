-- The server keeps the row with the later updated_at (issue #53).
-- Run locally with `supabase test db` (needs Docker) or in CI (.github/workflows/supabase-ci.yml).
begin;

create extension if not exists pgtap with schema extensions;

select plan(5);

insert into auth.users (id, email) values
  ('00000000-0000-0000-0000-0000000000e1', 'e@example.test');

set local role authenticated;
set local request.jwt.claims to '{"sub": "00000000-0000-0000-0000-0000000000e1", "role": "authenticated"}';

insert into public.items (id, title, updated_at)
  values ('00000000-0000-7000-8000-000000000001', 'Passport', '2026-12-10T10:00:00Z');

-- An older edit (from a device that was offline) is ignored.
insert into public.items (id, title, updated_at)
  values ('00000000-0000-7000-8000-000000000001', 'Old title', '2026-12-10T09:00:00Z')
  on conflict (id) do update set title = excluded.title, updated_at = excluded.updated_at;

select is(
  (select title from public.items where id = '00000000-0000-7000-8000-000000000001'),
  'Passport',
  'an older upsert does not overwrite a newer row'
);

-- A newer edit wins.
insert into public.items (id, title, updated_at)
  values ('00000000-0000-7000-8000-000000000001', 'Passport (renewed)', '2026-12-10T11:00:00Z')
  on conflict (id) do update set title = excluded.title, updated_at = excluded.updated_at;

select is(
  (select title from public.items where id = '00000000-0000-7000-8000-000000000001'),
  'Passport (renewed)',
  'a newer upsert replaces the row'
);

-- The same timestamp (a retried push) still applies.
update public.items set notes = 'Retried'
  where id = '00000000-0000-7000-8000-000000000001';

select is(
  (select notes from public.items where id = '00000000-0000-7000-8000-000000000001'),
  'Retried',
  'an update with the same updated_at applies'
);

-- A soft delete from an older device is ignored too.
update public.items set deleted_at = now(), updated_at = '2026-12-10T08:00:00Z'
  where id = '00000000-0000-7000-8000-000000000001';

select is(
  (select deleted_at from public.items where id = '00000000-0000-7000-8000-000000000001'),
  null,
  'an older delete does not remove a newer row'
);

-- Settings follow the same rule.
insert into public.user_settings (reminder_time, updated_at) values ('08:00', '2026-12-10T10:00:00Z');
update public.user_settings set reminder_time = '07:00', updated_at = '2026-12-10T09:00:00Z';

select is(
  (select reminder_time from public.user_settings),
  '08:00'::time,
  'older settings do not overwrite newer ones'
);

select * from finish();
rollback;
