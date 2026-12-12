-- Family sharing (issue #88, ADR 0004): members see only what each person shares, read-only.
-- Run locally with `supabase test db` (needs Docker) or in CI (.github/workflows/supabase-ci.yml).
begin;

create extension if not exists pgtap with schema extensions;

select plan(55);

-- ---------------------------------------------------------------------------
-- Fixtures. O creates the family, M joins with a code, X stays outside. F4–F7 fill it up.
-- ---------------------------------------------------------------------------
insert into auth.users (id, email) values
  ('00000000-0000-0000-0000-0000000000f1', 'o@example.test'),
  ('00000000-0000-0000-0000-0000000000f2', 'm@example.test'),
  ('00000000-0000-0000-0000-0000000000f3', 'x@example.test'),
  ('00000000-0000-0000-0000-0000000000f4', 'f4@example.test'),
  ('00000000-0000-0000-0000-0000000000f5', 'f5@example.test'),
  ('00000000-0000-0000-0000-0000000000f6', 'f6@example.test'),
  ('00000000-0000-0000-0000-0000000000f7', 'f7@example.test');

-- ---------------------------------------------------------------------------
-- Signed out: nothing
-- ---------------------------------------------------------------------------
set local role anon;

select throws_ok(
  $$ select public.join_family('ABCDEFGH', 'Anon') $$,
  '42501', null,
  'signed out, the family functions cannot be called'
);

select throws_ok(
  $$ select * from public.families $$,
  '42501', null,
  'signed out, the family tables cannot be read'
);

-- ---------------------------------------------------------------------------
-- O creates a family and an invite
-- ---------------------------------------------------------------------------
set local role authenticated;
set local request.jwt.claims to '{"sub": "00000000-0000-0000-0000-0000000000f1", "role": "authenticated"}';

select lives_ok(
  $$ select public.create_family('  The Kamil family ', 'Sufyan') $$,
  'O can create a family'
);

select results_eq(
  $$ select f.name, m.display_name, m.role
     from public.families f join public.family_members m on m.family_id = f.id $$,
  $$ values ('The Kamil family'::text, 'Sufyan'::text, 'owner'::text) $$,
  'the creator is its owner, and the name is trimmed'
);

select lives_ok(
  $$ select * from public.create_family_invite() $$,
  'the owner can create an invite'
);

select ok(
  (select code ~ '^[ABCDEFGHJKMNPQRSTUVWXYZ23456789]{8}$'
          and expires_at > now() + interval '6 days 23 hours'
   from public.family_invites),
  'the code has 8 characters without look-alikes and lasts 7 days'
);

select is(
  (select invite_code from public.create_family_invite()),
  (select code from public.family_invites where used_at is null),
  'asking again returns the same open code'
);

-- Keep the code for the steps below.
do $$
begin
  perform set_config('test.code',
                     (select code from public.family_invites where used_at is null), true);
end
$$;

select lives_ok(
  $$ insert into public.people (id, name, kind) values
       ('10000000-0000-0000-0000-0000000000f1', 'Adam', 'person'),
       ('10000000-0000-0000-0000-0000000000f2', 'Private', 'person');
     insert into public.items (id, person_id, title, category, expires_on, shared_with_family) values
       ('20000000-0000-0000-0000-0000000000f1', '10000000-0000-0000-0000-0000000000f1',
        'Adam passport', 'identity', '2028-01-01', true),
       ('20000000-0000-0000-0000-0000000000f2', '10000000-0000-0000-0000-0000000000f2',
        'Private warranty', 'warranty', '2028-01-01', false);
     insert into public.subscriptions (id, name, amount_minor, currency, next_renewal_on,
                                       shared_with_family) values
       ('30000000-0000-0000-0000-0000000000f1', 'Disney+', 3500, 'AED', '2027-01-05', true),
       ('30000000-0000-0000-0000-0000000000f2', 'Gym', 20000, 'AED', '2027-01-05', false) $$,
  'O adds shared and unshared rows'
);

select results_eq(
  $$ select shared_with_family from public.items order by id $$,
  $$ values (true), (false) $$,
  'the switch is kept for a member of a family'
);

-- ---------------------------------------------------------------------------
-- M previews the code and joins
-- ---------------------------------------------------------------------------
set local request.jwt.claims to '{"sub": "00000000-0000-0000-0000-0000000000f2", "role": "authenticated"}';

select is_empty(
  $$ select 1 from public.items $$,
  'before joining, M sees none of O''s rows'
);

select results_eq(
  $$ select family_name, member_names from public.preview_family_invite(
       lower(substr(current_setting('test.code'), 1, 4)) || ' - '
       || lower(substr(current_setting('test.code'), 5, 4))) $$,
  $$ values ('The Kamil family'::text, array['Sufyan']::text[]) $$,
  'the preview shows the family and its members, whatever the case or dash'
);

select throws_ok(
  $$ select public.join_family('ZZZZZZZZ', 'Sara') $$,
  'P0001', 'invite_invalid',
  'an unknown code is refused'
);

select lives_ok(
  $$ select public.join_family(current_setting('test.code'), 'Sara') $$,
  'M joins with the code'
);

-- ---------------------------------------------------------------------------
-- What M can see and do
-- ---------------------------------------------------------------------------
select results_eq(
  $$ select id from public.items $$,
  $$ values ('20000000-0000-0000-0000-0000000000f1'::uuid) $$,
  'M sees the document O shared, not the other one'
);

select results_eq(
  $$ select id from public.subscriptions $$,
  $$ values ('30000000-0000-0000-0000-0000000000f1'::uuid) $$,
  'M sees the subscription O shared, not the other one'
);

select results_eq(
  $$ select name, kind from public.people $$,
  $$ values ('Adam'::text, 'person'::text) $$,
  'M sees the person a shared item is for, and no one else'
);

select is_empty(
  $$ update public.items set title = 'Changed' where id = '20000000-0000-0000-0000-0000000000f1'
     returning id $$,
  'M cannot change a shared document'
);

select is_empty(
  $$ update public.subscriptions set shared_with_family = false
     where id = '30000000-0000-0000-0000-0000000000f1' returning id $$,
  'M cannot stop O''s subscription being shared'
);

select is_empty(
  $$ delete from public.items where id = '20000000-0000-0000-0000-0000000000f1' returning id $$,
  'M cannot delete a shared document'
);

select is_empty(
  $$ delete from public.people where id = '10000000-0000-0000-0000-0000000000f1' returning id $$,
  'M cannot delete the person a shared item is for'
);

select throws_ok(
  $$ insert into public.items (user_id, title, expires_on)
     values ('00000000-0000-0000-0000-0000000000f1', 'Planted', '2028-01-01') $$,
  '42501', null,
  'M cannot add a row in O''s name'
);

select results_eq(
  $$ select display_name, role from public.family_members order by role desc $$,
  $$ values ('Sufyan'::text, 'owner'::text), ('Sara'::text, 'member'::text) $$,
  'M sees the members of the family'
);

select is_empty(
  $$ select 1 from public.family_invites $$,
  'only the owner sees invite codes'
);

select throws_ok(
  $$ select * from public.create_family_invite() $$,
  'P0001', 'not_owner',
  'only the owner can invite'
);

select throws_ok(
  $$ select public.remove_family_member('00000000-0000-0000-0000-0000000000f1') $$,
  'P0001', 'not_owner',
  'only the owner can remove someone'
);

select throws_ok(
  $$ insert into public.family_members (family_id, user_id, display_name)
     values (public.my_family_id(), '00000000-0000-0000-0000-0000000000f3', 'Planted') $$,
  '42501', null,
  'members cannot be added directly'
);

select throws_ok(
  $$ update public.families set name = 'Renamed' $$,
  '42501', null,
  'the family cannot be changed directly'
);

select throws_ok(
  $$ select public.create_family('Second', 'Sara') $$,
  'P0001', 'already_in_family',
  'an account belongs to one family'
);

select lives_ok(
  $$ insert into public.items (id, title, expires_on, shared_with_family)
     values ('20000000-0000-0000-0000-0000000000f3', 'Sara licence', '2028-01-01', true) $$,
  'M shares one of her own documents'
);

-- ---------------------------------------------------------------------------
-- The code is used up; X stays outside
-- ---------------------------------------------------------------------------
set local request.jwt.claims to '{"sub": "00000000-0000-0000-0000-0000000000f3", "role": "authenticated"}';

select throws_ok(
  $$ select * from public.preview_family_invite(current_setting('test.code')) $$,
  'P0001', 'invite_invalid',
  'a used code shows nothing'
);

select throws_ok(
  $$ select public.join_family(current_setting('test.code'), 'Xavier') $$,
  'P0001', 'invite_invalid',
  'a used code cannot be used again'
);

select is_empty(
  $$ select 1 from public.items union all select 1 from public.subscriptions
     union all select 1 from public.people $$,
  'someone outside the family sees no shared rows'
);

select is_empty(
  $$ select 1 from public.families union all select 1 from public.family_members $$,
  'someone outside the family sees neither the family nor its members'
);

-- ---------------------------------------------------------------------------
-- O sees M's shared document; stopping sharing hides a row and marks the family
-- ---------------------------------------------------------------------------
set local request.jwt.claims to '{"sub": "00000000-0000-0000-0000-0000000000f1", "role": "authenticated"}';

select results_eq(
  $$ select id from public.items where user_id <> (select auth.uid()) $$,
  $$ values ('20000000-0000-0000-0000-0000000000f3'::uuid) $$,
  'O sees what M shared'
);

reset role;
update public.families set reset_at = '2000-01-01';
set local role authenticated;

update public.items set shared_with_family = false, updated_at = now() + interval '1 second'
where id = '20000000-0000-0000-0000-0000000000f1';

set local request.jwt.claims to '{"sub": "00000000-0000-0000-0000-0000000000f2", "role": "authenticated"}';

select is_empty(
  $$ select 1 from public.items where id = '20000000-0000-0000-0000-0000000000f1' $$,
  'once O stops sharing, M no longer sees the row'
);

select ok(
  (select reset_at > '2001-01-01' from public.families),
  'stopping sharing marks the family, so devices re-pull'
);

-- ---------------------------------------------------------------------------
-- A full family: 6 members
-- ---------------------------------------------------------------------------
reset role;
insert into public.family_members (family_id, user_id, display_name, joined_at)
select family_id, u.id, u.name, u.joined
from public.family_members,
     (values ('00000000-0000-0000-0000-0000000000f4'::uuid, 'Four', '2030-01-01'::timestamptz),
             ('00000000-0000-0000-0000-0000000000f5'::uuid, 'Five', '2030-01-02'::timestamptz),
             ('00000000-0000-0000-0000-0000000000f6'::uuid, 'Six', '2030-01-03'::timestamptz),
             ('00000000-0000-0000-0000-0000000000f7'::uuid, 'Seven', '2030-01-04'::timestamptz))
       as u (id, name, joined)
where user_id = '00000000-0000-0000-0000-0000000000f1';
-- O and M joined "now"; F4–F7 later, in order.
update public.family_members set joined_at = '2029-01-01'
where user_id = '00000000-0000-0000-0000-0000000000f1';
update public.family_members set joined_at = '2029-06-01'
where user_id = '00000000-0000-0000-0000-0000000000f2';
insert into public.family_invites (code, family_id, created_by)
select 'ABCDEFGH', family_id, user_id from public.family_members where role = 'owner';
set local role authenticated;

set local request.jwt.claims to '{"sub": "00000000-0000-0000-0000-0000000000f1", "role": "authenticated"}';

select throws_ok(
  $$ select * from public.create_family_invite() $$,
  'P0001', 'family_full',
  'a family of 6 cannot invite more'
);

set local request.jwt.claims to '{"sub": "00000000-0000-0000-0000-0000000000f3", "role": "authenticated"}';

select throws_ok(
  $$ select public.join_family('abcd-efgh', 'Xavier') $$,
  'P0001', 'family_full',
  'nobody can join a family of 6, even with an open code'
);

-- ---------------------------------------------------------------------------
-- Removing, leaving, and handing over ownership
-- ---------------------------------------------------------------------------
set local request.jwt.claims to '{"sub": "00000000-0000-0000-0000-0000000000f1", "role": "authenticated"}';

select throws_ok(
  $$ select public.remove_family_member('00000000-0000-0000-0000-0000000000f1') $$,
  'P0001', 'cannot_remove_self',
  'the owner leaves rather than removing themselves'
);

select lives_ok(
  $$ select public.remove_family_member('00000000-0000-0000-0000-0000000000f7') $$,
  'the owner can remove a member'
);

select lives_ok(
  $$ select public.cancel_family_invite() $$,
  'the owner can cancel the open code'
);

select is_empty(
  $$ select 1 from public.family_invites where used_at is null and cancelled_at is null $$,
  'no code is open after cancelling'
);

-- M leaves.
set local request.jwt.claims to '{"sub": "00000000-0000-0000-0000-0000000000f2", "role": "authenticated"}';

select lives_ok(
  $$ select public.leave_family() $$,
  'a member can leave'
);

select results_eq(
  $$ select shared_with_family from public.items $$,
  $$ values (false) $$,
  'after leaving, M''s items stay hers and stop being shared'
);

select is_empty(
  $$ select 1 from public.subscriptions $$,
  'after leaving, M no longer sees what the family shares'
);

select throws_ok(
  $$ select public.leave_family() $$,
  'P0001', 'not_in_family',
  'leaving twice says so'
);

-- O, the owner, leaves.
set local request.jwt.claims to '{"sub": "00000000-0000-0000-0000-0000000000f1", "role": "authenticated"}';

select lives_ok(
  $$ select public.leave_family() $$,
  'the owner can leave'
);

select results_eq(
  $$ select bool_or(shared_with_family) from public.subscriptions $$,
  $$ values (false) $$,
  'after leaving, O''s rows stop being shared'
);

select lives_ok(
  $$ insert into public.items (id, title, expires_on, shared_with_family)
     values ('20000000-0000-0000-0000-0000000000f4', 'No family', '2028-01-01', true) $$,
  'outside a family, a row can still be saved with the switch on'
);

select results_eq(
  $$ select shared_with_family from public.items where id = '20000000-0000-0000-0000-0000000000f4' $$,
  $$ values (false) $$,
  'but it is not shared: sharing needs a family'
);

reset role;

select results_eq(
  $$ select user_id from public.family_members where role = 'owner' $$,
  $$ values ('00000000-0000-0000-0000-0000000000f4'::uuid) $$,
  'when the owner leaves, the member who joined earliest becomes the owner'
);

-- The last three leave.
set local role authenticated;
set local request.jwt.claims to '{"sub": "00000000-0000-0000-0000-0000000000f4", "role": "authenticated"}';
select lives_ok($$ select public.leave_family() $$, 'the new owner leaves');
set local request.jwt.claims to '{"sub": "00000000-0000-0000-0000-0000000000f5", "role": "authenticated"}';
select lives_ok($$ select public.leave_family() $$, 'another member leaves');
set local request.jwt.claims to '{"sub": "00000000-0000-0000-0000-0000000000f6", "role": "authenticated"}';
select lives_ok($$ select public.leave_family() $$, 'the last member leaves');
reset role;

select is_empty(
  $$ select 1 from public.families union all select 1 from public.family_invites $$,
  'when the last member leaves, the family and its codes are deleted'
);

select * from finish();
rollback;
