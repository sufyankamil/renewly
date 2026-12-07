-- Row Level Security and schema guard tests (issue #14).
-- Run locally with `supabase test db` (needs Docker) or in CI (.github/workflows/supabase-ci.yml).
begin;

create extension if not exists pgtap with schema extensions;

select plan(22);

-- ---------------------------------------------------------------------------
-- Fixtures: two users, A and B
-- ---------------------------------------------------------------------------
insert into auth.users (id, email) values
  ('00000000-0000-0000-0000-00000000000a', 'a@example.test'),
  ('00000000-0000-0000-0000-00000000000b', 'b@example.test');

-- ---------------------------------------------------------------------------
-- Structure
-- ---------------------------------------------------------------------------
select is(
  (select count(*)::int from pg_tables where schemaname = 'public' and not rowsecurity),
  0,
  'RLS is enabled on every table in public'
);

select is(
  (select count(*)::int from pg_tables t
   where t.schemaname = 'public'
     and not exists (select 1 from pg_policies p
                     where p.schemaname = 'public' and p.tablename = t.tablename)),
  0,
  'every table in public has at least one policy'
);

-- ---------------------------------------------------------------------------
-- As user A: create and read own rows
-- ---------------------------------------------------------------------------
set local role authenticated;
set local request.jwt.claims to '{"sub": "00000000-0000-0000-0000-00000000000a", "role": "authenticated"}';

select lives_ok(
  $$ insert into public.people (id, name, kind)
     values ('10000000-0000-0000-0000-00000000000a', 'Me', 'self') $$,
  'A can create a person (user_id defaults to auth.uid())'
);

select lives_ok(
  $$ insert into public.items (id, person_id, title, category, expires_on)
     values ('20000000-0000-0000-0000-00000000000a', '10000000-0000-0000-0000-00000000000a',
             'Passport', 'identity', '2027-04-26') $$,
  'A can create an item linked to their own person'
);

select lives_ok(
  $$ insert into public.subscriptions (id, name, amount_minor, currency, next_renewal_on,
                                       subscribed_via, payment_label)
     values ('30000000-0000-0000-0000-00000000000a', 'Netflix', 5600, 'AED', '2026-12-09',
             'app_store', 'Visa ending 4821') $$,
  'A can create a subscription with a safe payment label'
);

select lives_ok(
  $$ insert into public.user_settings (currency) values ('AED') $$,
  'A can create their settings row'
);

select is(
  (select count(*)::int from public.items),
  1,
  'A sees their own item'
);

select ok(
  (select server_updated_at > '2001-01-01' from public.items
   where id = '20000000-0000-0000-0000-00000000000a'),
  'server_updated_at is stamped by the server'
);

select throws_ok(
  $$ update public.items set user_id = '00000000-0000-0000-0000-00000000000b'
     where id = '20000000-0000-0000-0000-00000000000a' $$,
  '42501', null,
  'A cannot hand an item over to another user'
);

-- ---------------------------------------------------------------------------
-- As user B: A's data is invisible and untouchable
-- ---------------------------------------------------------------------------
set local request.jwt.claims to '{"sub": "00000000-0000-0000-0000-00000000000b", "role": "authenticated"}';

select is_empty($$ select id from public.items $$,         'B cannot see A''s items');
select is_empty($$ select id from public.people $$,        'B cannot see A''s people');
select is_empty($$ select id from public.subscriptions $$, 'B cannot see A''s subscriptions');
select is_empty($$ select user_id from public.user_settings $$, 'B cannot see A''s settings');

select is_empty(
  $$ update public.items set title = 'hacked'
     where id = '20000000-0000-0000-0000-00000000000a' returning id $$,
  'B cannot update A''s item'
);

select is_empty(
  $$ delete from public.subscriptions
     where id = '30000000-0000-0000-0000-00000000000a' returning id $$,
  'B cannot delete A''s subscription'
);

select throws_ok(
  $$ insert into public.items (title, user_id)
     values ('Sneaky', '00000000-0000-0000-0000-00000000000a') $$,
  '42501', null,
  'B cannot create an item owned by A'
);

select throws_ok(
  $$ insert into public.items (title, person_id)
     values ('Linked to A''s person', '10000000-0000-0000-0000-00000000000a') $$,
  '23503', null,
  'B cannot link an item to A''s person'
);

-- ---------------------------------------------------------------------------
-- Privacy and data guards
-- ---------------------------------------------------------------------------
select throws_ok(
  $$ insert into public.subscriptions (name, currency, next_renewal_on, payment_label)
     values ('Gym', 'AED', '2026-12-11', '4111111111111111') $$,
  '23514', null,
  'a payment label containing a card number is rejected'
);

select throws_ok(
  $$ insert into public.subscriptions (name, currency, next_renewal_on)
     values ('Gym', 'aed', '2026-12-11') $$,
  '23514', null,
  'currency must be an upper-case ISO 4217 code'
);

select throws_ok(
  $$ insert into public.subscriptions (name, currency, next_renewal_on, billing_cycle)
     values ('Gym', 'AED', '2026-12-11', 'custom') $$,
  '23514', null,
  'a custom billing cycle requires cycle_days'
);

-- ---------------------------------------------------------------------------
-- As anon: no access at all
-- ---------------------------------------------------------------------------
reset request.jwt.claims;
set local role anon;

select throws_ok(
  $$ select id from public.items $$,
  '42501', null,
  'anon has no access to items'
);

select throws_ok(
  $$ select user_id from public.user_settings $$,
  '42501', null,
  'anon has no access to settings'
);

reset role;

select * from finish();
rollback;
