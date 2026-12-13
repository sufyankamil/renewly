-- Deleting an account (issue #105): the delete-account Edge Function deletes the auth.users row,
-- and everything the account owns must go with it. A family owner's family is handed over to the
-- member who joined first; a family left with nobody is removed (ADR 0004).
-- Run locally with `supabase test db` (needs Docker) or in CI (.github/workflows/supabase-ci.yml).
begin;

create extension if not exists pgtap with schema extensions;

select plan(14);

-- ---------------------------------------------------------------------------
-- Fixtures. A owns a family that B joined; C has a family of one; D stays.
-- ---------------------------------------------------------------------------
insert into auth.users (id, email) values
  ('00000000-0000-0000-0000-0000000000d1', 'a@example.test'),
  ('00000000-0000-0000-0000-0000000000d2', 'b@example.test'),
  ('00000000-0000-0000-0000-0000000000d3', 'c@example.test'),
  ('00000000-0000-0000-0000-0000000000d4', 'd@example.test');

insert into public.people (id, user_id, name, kind) values
  ('10000000-0000-0000-0000-0000000000d1', '00000000-0000-0000-0000-0000000000d1', 'Adam', 'person'),
  ('10000000-0000-0000-0000-0000000000d4', '00000000-0000-0000-0000-0000000000d4', 'Dina', 'person');

insert into public.items (id, user_id, person_id, title, expires_on, shared_with_family) values
  ('20000000-0000-0000-0000-0000000000d1', '00000000-0000-0000-0000-0000000000d1',
   '10000000-0000-0000-0000-0000000000d1', 'A passport', '2028-01-01', true),
  ('20000000-0000-0000-0000-0000000000d2', '00000000-0000-0000-0000-0000000000d2',
   null, 'B licence', '2028-01-01', false),
  ('20000000-0000-0000-0000-0000000000d4', '00000000-0000-0000-0000-0000000000d4',
   '10000000-0000-0000-0000-0000000000d4', 'D passport', '2028-01-01', false);

insert into public.subscriptions (id, user_id, name, amount_minor, currency, next_renewal_on) values
  ('30000000-0000-0000-0000-0000000000d1', '00000000-0000-0000-0000-0000000000d1',
   'Music plan', 1099, 'USD', '2027-01-05');

insert into public.user_settings (user_id) values
  ('00000000-0000-0000-0000-0000000000d1'),
  ('00000000-0000-0000-0000-0000000000d4');

insert into public.extraction_usage (user_id, count) values
  ('00000000-0000-0000-0000-0000000000d1', 3);

insert into public.families (id, name) values
  ('40000000-0000-0000-0000-0000000000d1', 'A household'),
  ('40000000-0000-0000-0000-0000000000d3', 'C alone');

insert into public.family_members (family_id, user_id, display_name, role, joined_at) values
  ('40000000-0000-0000-0000-0000000000d1', '00000000-0000-0000-0000-0000000000d1', 'Adam', 'owner',
   '2026-12-01T10:00:00Z'),
  ('40000000-0000-0000-0000-0000000000d1', '00000000-0000-0000-0000-0000000000d2', 'Bea', 'member',
   '2026-12-02T10:00:00Z'),
  ('40000000-0000-0000-0000-0000000000d3', '00000000-0000-0000-0000-0000000000d3', 'Cy', 'owner',
   '2026-12-01T10:00:00Z');

insert into public.family_invites (code, family_id, created_by) values
  ('ABCDEFGH', '40000000-0000-0000-0000-0000000000d1', '00000000-0000-0000-0000-0000000000d1');

-- Joining marked the families; start from a known time so the next mark shows.
update public.families set reset_at = '2026-12-02T10:00:00Z';

-- What the Edge Function does: auth.admin.deleteUser removes the auth.users row.
delete from auth.users where id = '00000000-0000-0000-0000-0000000000d1';

-- ---------------------------------------------------------------------------
-- A's rows are gone
-- ---------------------------------------------------------------------------
select is_empty(
  $$ select 1 from public.people where user_id = '00000000-0000-0000-0000-0000000000d1' $$,
  'the deleted account''s people are gone'
);
select is_empty(
  $$ select 1 from public.items where user_id = '00000000-0000-0000-0000-0000000000d1' $$,
  'the deleted account''s items are gone'
);
select is_empty(
  $$ select 1 from public.subscriptions where user_id = '00000000-0000-0000-0000-0000000000d1' $$,
  'the deleted account''s subscriptions are gone'
);
select is_empty(
  $$ select 1 from public.user_settings where user_id = '00000000-0000-0000-0000-0000000000d1' $$,
  'the deleted account''s settings are gone'
);
select is_empty(
  $$ select 1 from public.extraction_usage where user_id = '00000000-0000-0000-0000-0000000000d1' $$,
  'the deleted account''s AI reading counts are gone'
);
select is_empty(
  $$ select 1 from public.family_members where user_id = '00000000-0000-0000-0000-0000000000d1' $$,
  'the deleted account left its family'
);
select is_empty(
  $$ select 1 from public.family_invites where created_by = '00000000-0000-0000-0000-0000000000d1' $$,
  'invites the deleted account created are gone'
);

-- ---------------------------------------------------------------------------
-- The family carries on without A
-- ---------------------------------------------------------------------------
select results_eq(
  $$ select user_id, role from public.family_members
     where family_id = '40000000-0000-0000-0000-0000000000d1' $$,
  $$ values ('00000000-0000-0000-0000-0000000000d2'::uuid, 'owner'::text) $$,
  'the member who joined first becomes the owner'
);
select isnt_empty(
  $$ select 1 from public.families where id = '40000000-0000-0000-0000-0000000000d1'
       and reset_at > '2026-12-02T10:00:00Z' $$,
  'the family is kept and marked, so the other members'' devices drop A''s shared rows'
);
select results_eq(
  $$ select count(*)::int from public.items where user_id = '00000000-0000-0000-0000-0000000000d2' $$,
  $$ values (1) $$,
  'the other member''s items are untouched'
);

-- ---------------------------------------------------------------------------
-- A family of one goes with its only member
-- ---------------------------------------------------------------------------
delete from auth.users where id = '00000000-0000-0000-0000-0000000000d3';

select is_empty(
  $$ select 1 from public.families where id = '40000000-0000-0000-0000-0000000000d3' $$,
  'a family left with nobody is removed'
);

-- ---------------------------------------------------------------------------
-- Other accounts are untouched
-- ---------------------------------------------------------------------------
select results_eq(
  $$ select count(*)::int from public.items where user_id = '00000000-0000-0000-0000-0000000000d4' $$,
  $$ values (1) $$,
  'another account''s items are untouched'
);
select results_eq(
  $$ select count(*)::int from public.people where user_id = '00000000-0000-0000-0000-0000000000d4' $$,
  $$ values (1) $$,
  'another account''s people are untouched'
);
select results_eq(
  $$ select count(*)::int from public.user_settings
     where user_id = '00000000-0000-0000-0000-0000000000d4' $$,
  $$ values (1) $$,
  'another account''s settings are untouched'
);

select * from finish();
rollback;
