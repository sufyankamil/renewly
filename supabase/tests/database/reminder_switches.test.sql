-- Document and subscription reminders can be turned off (issue #73).
-- Run locally with `supabase test db` (needs Docker) or in CI (.github/workflows/supabase-ci.yml).
begin;

create extension if not exists pgtap with schema extensions;

select plan(5);

insert into auth.users (id, email) values
  ('00000000-0000-0000-0000-0000000000e1', 'e@example.test'),
  ('00000000-0000-0000-0000-0000000000e2', 'f@example.test');

set local role authenticated;
set local request.jwt.claims to '{"sub": "00000000-0000-0000-0000-0000000000e1", "role": "authenticated"}';

insert into public.user_settings (reminder_time) values ('09:00');

select results_eq(
  $$ select document_reminders, subscription_reminders from public.user_settings $$,
  $$ values (true, true) $$,
  'both kinds of reminders start on, for rows from older app versions too'
);

select lives_ok(
  $$ update public.user_settings set subscription_reminders = false $$,
  'subscription reminders can be turned off'
);

select results_eq(
  $$ select document_reminders, subscription_reminders from public.user_settings $$,
  $$ values (true, false) $$,
  'turning one kind off keeps the other'
);

select throws_ok(
  $$ update public.user_settings set document_reminders = null $$,
  '23502',
  null,
  'a switch is never null'
);

-- Another user can't see or change them.
set local request.jwt.claims to '{"sub": "00000000-0000-0000-0000-0000000000e2", "role": "authenticated"}';

select is_empty(
  $$ select 1 from public.user_settings $$,
  'another user does not see these settings'
);

select * from finish();
rollback;
