-- Documents may have a type from the app's catalogue (issue #116, ADR 0005).
-- Run locally with `supabase test db` (needs Docker) or in CI (.github/workflows/supabase-ci.yml).
begin;

create extension if not exists pgtap with schema extensions;

select plan(6);

insert into auth.users (id, email) values
  ('00000000-0000-0000-0000-0000000000d1', 'd1@example.test'),
  ('00000000-0000-0000-0000-0000000000d2', 'd2@example.test');

set local role authenticated;
set local request.jwt.claims to '{"sub": "00000000-0000-0000-0000-0000000000d1", "role": "authenticated"}';

insert into public.items (id, title) values ('00000000-0000-7000-8000-0000000000d1', 'Old document');

select results_eq(
  $$ select doc_type from public.items $$,
  $$ values (null::text) $$,
  'rows from older app versions stay untyped'
);

select lives_ok(
  $$ insert into public.items (id, title, doc_type)
     values ('00000000-0000-7000-8000-0000000000d2', 'Passport', 'passport') $$,
  'a document can have a type'
);

select lives_ok(
  $$ update public.items set doc_type = 'xx.type_from_a_newer_app'
     where id = '00000000-0000-7000-8000-0000000000d1' $$,
  'a key the server has never seen is accepted, so newer app versions can sync'
);

select throws_ok(
  $$ update public.items set doc_type = '' where id = '00000000-0000-7000-8000-0000000000d2' $$,
  '23514',
  null,
  'an empty type is refused'
);

select throws_ok(
  $$ update public.items set doc_type = repeat('a', 61)
     where id = '00000000-0000-7000-8000-0000000000d2' $$,
  '23514',
  null,
  'a type longer than 60 characters is refused'
);

-- Another user can't see them.
set local request.jwt.claims to '{"sub": "00000000-0000-0000-0000-0000000000d2", "role": "authenticated"}';

select is_empty(
  $$ select 1 from public.items where doc_type is not null $$,
  'another user does not see these documents'
);

select * from finish();
rollback;
