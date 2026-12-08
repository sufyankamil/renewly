-- billing_day keeps a monthly or yearly billing day (issue #30), and a settings currency may
-- be left unset (issue #40).
-- Run locally with `supabase test db` (needs Docker) or in CI (.github/workflows/supabase-ci.yml).
begin;

create extension if not exists pgtap with schema extensions;

select plan(7);

insert into auth.users (id, email) values
  ('00000000-0000-0000-0000-0000000000d1', 'd@example.test');

set local role authenticated;
set local request.jwt.claims to '{"sub": "00000000-0000-0000-0000-0000000000d1", "role": "authenticated"}';

select lives_ok(
  $$ insert into public.subscriptions (name, currency, next_renewal_on, billing_day)
     values ('Monthly', 'AED', '2027-02-28', 31) $$,
  'a monthly subscription keeps billing day 31'
);

select lives_ok(
  $$ insert into public.subscriptions (name, currency, next_renewal_on, billing_cycle, billing_day)
     values ('Yearly', 'AED', '2027-02-28', 'yearly', 29) $$,
  'a yearly subscription keeps billing day 29'
);

select lives_ok(
  $$ insert into public.subscriptions (name, currency, next_renewal_on)
     values ('Unset', 'AED', '2027-02-28') $$,
  'billing day may be left unset'
);

select throws_ok(
  $$ insert into public.subscriptions (name, currency, next_renewal_on, billing_day)
     values ('Too big', 'AED', '2027-02-28', 32) $$,
  '23514',
  null,
  'billing day 32 is rejected'
);

select throws_ok(
  $$ insert into public.subscriptions (name, currency, next_renewal_on, billing_cycle, billing_day)
     values ('Weekly', 'AED', '2027-02-28', 'weekly', 5) $$,
  '23514',
  null,
  'weekly subscriptions have no billing day'
);

select lives_ok(
  $$ insert into public.user_settings (reminder_time) values ('08:30') $$,
  'settings may leave the currency unset (follow the device)'
);

select throws_ok(
  $$ update public.user_settings set currency = 'usd' $$,
  '23514',
  null,
  'a set currency must still be an ISO 4217 code'
);

select * from finish();
rollback;
