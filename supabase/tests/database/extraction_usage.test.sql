-- Daily allowance for AI reading (issue #63): claim_extraction() and extraction_usage RLS.
begin;

create extension if not exists pgtap with schema extensions;

select plan(10);

insert into auth.users (id, email) values
  ('00000000-0000-0000-0000-0000000000e1', 'e1@example.test'),
  ('00000000-0000-0000-0000-0000000000e2', 'e2@example.test');

-- ---------------------------------------------------------------------------
-- Users can't claim readings or change their count
-- ---------------------------------------------------------------------------
set local role authenticated;
set local request.jwt.claims to '{"sub": "00000000-0000-0000-0000-0000000000e1", "role": "authenticated"}';

select throws_ok(
  $$ select public.claim_extraction('00000000-0000-0000-0000-0000000000e1') $$,
  '42501', null,
  'a signed-in user can''t call claim_extraction'
);

select throws_ok(
  $$ insert into public.extraction_usage (user_id, count)
     values ('00000000-0000-0000-0000-0000000000e1', 0) $$,
  '42501', null,
  'a signed-in user can''t write their count'
);

reset role;
set local role anon;

select throws_ok(
  $$ select public.claim_extraction('00000000-0000-0000-0000-0000000000e1') $$,
  '42501', null,
  'anon can''t call claim_extraction'
);

-- ---------------------------------------------------------------------------
-- The service role claims up to 20 a day
-- ---------------------------------------------------------------------------
reset role;
set local role service_role;

select is(
  (select bool_and(public.claim_extraction('00000000-0000-0000-0000-0000000000e1'))
   from generate_series(1, 20)),
  true,
  'the first 20 readings of the day are allowed'
);

select is(
  public.claim_extraction('00000000-0000-0000-0000-0000000000e1'),
  false,
  'the 21st is refused'
);

select is(
  (select count from public.extraction_usage
   where user_id = '00000000-0000-0000-0000-0000000000e1'),
  20,
  'a refused claim doesn''t add to the count'
);

select is(
  public.claim_extraction('00000000-0000-0000-0000-0000000000e2'),
  true,
  'each user has their own allowance'
);

-- A row from an earlier day is dropped and the allowance starts again.
update public.extraction_usage set day = day - 1
where user_id = '00000000-0000-0000-0000-0000000000e1';

select is(
  public.claim_extraction('00000000-0000-0000-0000-0000000000e1'),
  true,
  'a new day starts a new allowance'
);

-- ---------------------------------------------------------------------------
-- RLS: each user sees only their own count
-- ---------------------------------------------------------------------------
reset role;
set local role authenticated;
set local request.jwt.claims to '{"sub": "00000000-0000-0000-0000-0000000000e1", "role": "authenticated"}';

select results_eq(
  $$ select user_id::text, count from public.extraction_usage $$,
  $$ values ('00000000-0000-0000-0000-0000000000e1', 1) $$,
  'a user sees only their own row, with today''s count'
);

reset role;

select is(
  (select count(*)::int from pg_policies
   where schemaname = 'public' and tablename = 'extraction_usage' and cmd <> 'SELECT'),
  0,
  'there is no write policy for users'
);

select * from finish();
rollback;
