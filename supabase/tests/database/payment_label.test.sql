-- The payment label can never hold a card number (issue #24).
-- Run locally with `supabase test db` (needs Docker) or in CI (.github/workflows/supabase-ci.yml).
begin;

create extension if not exists pgtap with schema extensions;

select plan(9);

insert into auth.users (id, email) values
  ('00000000-0000-0000-0000-0000000000c1', 'c@example.test');

set local role authenticated;
set local request.jwt.claims to '{"sub": "00000000-0000-0000-0000-0000000000c1", "role": "authenticated"}';

-- Exactly one check covers payment_label: the old, weaker one is gone.
select is(
  (select count(*)::int from pg_constraint
   where conrelid = 'public.subscriptions'::regclass
     and contype = 'c'
     and pg_get_constraintdef(oid) like '%payment_label%'),
  1,
  'payment_label has exactly one check constraint'
);

-- Accepted: labels with a short number, and no label at all.
select lives_ok(
  $$ insert into public.subscriptions (name, currency, next_renewal_on, payment_label)
     values ('Netflix', 'AED', '2026-12-09', 'Visa ending 4821') $$,
  'a label with the last four digits is accepted'
);

select lives_ok(
  $$ insert into public.subscriptions (name, currency, next_renewal_on, payment_label)
     values ('Spotify', 'AED', '2026-12-09', 'Visa 4821, exp 12/25') $$,
  'short digit groups separated by letters are accepted'
);

select lives_ok(
  $$ insert into public.subscriptions (name, currency, next_renewal_on, payment_label)
     values ('Gym', 'AED', '2026-12-09', null) $$,
  'no payment label is accepted'
);

-- Rejected: card numbers, however they are split.
select throws_ok(
  $$ insert into public.subscriptions (name, currency, next_renewal_on, payment_label)
     values ('X', 'AED', '2026-12-09', '4111111111111111') $$,
  '23514', null,
  'an unbroken card number is rejected'
);

select throws_ok(
  $$ insert into public.subscriptions (name, currency, next_renewal_on, payment_label)
     values ('X', 'AED', '2026-12-09', '4111 1111 1111 1111') $$,
  '23514', null,
  'a card number split by spaces is rejected'
);

select throws_ok(
  $$ insert into public.subscriptions (name, currency, next_renewal_on, payment_label)
     values ('X', 'AED', '2026-12-09', '4111-1111-1111-1111') $$,
  '23514', null,
  'a card number split by dashes is rejected'
);

select throws_ok(
  $$ insert into public.subscriptions (name, currency, next_renewal_on, payment_label)
     values ('X', 'AED', '2026-12-09', 'Mastercard 5555.4444') $$,
  '23514', null,
  'digits split by dots are rejected'
);

-- Updates are checked too, not only inserts.
select throws_ok(
  $$ update public.subscriptions set payment_label = '4111 1111 1111 1111'
     where name = 'Netflix' $$,
  '23514', null,
  'changing a label to a card number is rejected'
);

reset role;

select * from finish();
rollback;
