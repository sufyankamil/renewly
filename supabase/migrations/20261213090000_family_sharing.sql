-- Family sharing, server side (issue #88, ADR 0004).
--
-- A family is up to 6 accounts. Each person chooses what to share: a document or subscription
-- reaches the other members only once its owner turns on `shared_with_family`. Members can read
-- shared rows but never change them. Scans and scan text are never stored here (AGENTS.md §6).
--
-- The three family tables are read-only through the Data API. Every change goes through the
-- functions below, which check the rules: one family per account, 6 members at most, invites
-- created by the owner, single-use codes that expire after 7 days.

-- ---------------------------------------------------------------------------
-- Tables
-- ---------------------------------------------------------------------------
create table public.families (
  id         uuid primary key default gen_random_uuid(),
  name       text not null check (char_length(name) between 1 and 60),
  -- Changes when someone joins or leaves, or an item stops being shared. A device that sees a
  -- new value pulls the other members' rows in full and drops the ones it no longer gets.
  reset_at   timestamptz not null default now(),
  created_at timestamptz not null default now()
);

comment on table public.families is 'A household of up to 6 accounts that share the items each member chooses (ADR 0004).';

create table public.family_members (
  family_id    uuid not null references public.families (id) on delete cascade,
  -- One family per account.
  user_id      uuid not null unique references auth.users (id) on delete cascade,
  -- How the others see this member ("Shared by Sara"), chosen by the member.
  display_name text not null check (char_length(display_name) between 1 and 40),
  role         text not null default 'member' check (role in ('owner', 'member')),
  joined_at    timestamptz not null default now(),
  primary key (family_id, user_id)
);

comment on table public.family_members is 'Accounts in each family. Exactly one owner per family.';

create unique index family_members_one_owner_idx
  on public.family_members (family_id) where role = 'owner';

create table public.family_invites (
  -- 8 characters without look-alikes (no 0/O, 1/I/L).
  code         text primary key check (code ~ '^[ABCDEFGHJKMNPQRSTUVWXYZ23456789]{8}$'),
  family_id    uuid not null references public.families (id) on delete cascade,
  created_by   uuid not null references auth.users (id) on delete cascade,
  created_at   timestamptz not null default now(),
  expires_at   timestamptz not null default now() + interval '7 days',
  used_by      uuid references auth.users (id) on delete set null,
  used_at      timestamptz,
  cancelled_at timestamptz
);

comment on table public.family_invites is 'Single-use invite codes. One open code per family; codes expire after 7 days.';

-- One open (unused, not cancelled) code per family. Expired codes are closed when the next one
-- is created.
create unique index family_invites_one_open_idx
  on public.family_invites (family_id) where used_at is null and cancelled_at is null;
create index family_invites_created_by_idx on public.family_invites (created_by);
create index family_invites_used_by_idx on public.family_invites (used_by) where used_by is not null;

-- ---------------------------------------------------------------------------
-- Share switches on items and subscriptions
-- ---------------------------------------------------------------------------
alter table public.items
  add column shared_with_family boolean not null default false;
alter table public.subscriptions
  add column shared_with_family boolean not null default false;

comment on column public.items.shared_with_family is
  'Set by the owner. Members of the owner''s family can read the row, never change it.';
comment on column public.subscriptions.shared_with_family is
  'Set by the owner. Members of the owner''s family can read the row, never change it.';

-- ---------------------------------------------------------------------------
-- Helpers for policies. security definer so a policy on family_members can use them without
-- recursing into its own policy.
-- ---------------------------------------------------------------------------
create function public.my_family_id()
returns uuid
language sql
stable
security definer
set search_path = ''
as $$
  select family_id from public.family_members where user_id = (select auth.uid());
$$;

-- The other members of the caller's family. Policies use `user_id in (select ...)`, which
-- Postgres runs once per query rather than once per row.
create function public.my_family_member_ids()
returns setof uuid
language sql
stable
security definer
set search_path = ''
as $$
  select them.user_id
  from public.family_members me
  join public.family_members them on them.family_id = me.family_id
  where me.user_id = (select auth.uid()) and them.user_id <> me.user_id;
$$;

revoke execute on function public.my_family_id(), public.my_family_member_ids() from public, anon;
grant execute on function public.my_family_id(), public.my_family_member_ids() to authenticated;

-- ---------------------------------------------------------------------------
-- Row Level Security
-- ---------------------------------------------------------------------------
alter table public.families       enable row level security;
alter table public.family_members enable row level security;
alter table public.family_invites enable row level security;

create policy "families: members can read" on public.families
  for select to authenticated using (id = (select public.my_family_id()));

create policy "family_members: members can read" on public.family_members
  for select to authenticated using (family_id = (select public.my_family_id()));

create policy "family_invites: owner can read" on public.family_invites
  for select to authenticated
  using (exists (select 1 from public.family_members m
                 where m.family_id = family_invites.family_id
                   and m.user_id = (select auth.uid())
                   and m.role = 'owner'));

-- Reading: the owner, or a member of the owner's family once the owner shares the row.
-- Deleted rows stay readable so a soft delete reaches the members' phones. Insert, update and
-- delete keep their owner-only policies.
drop policy "items: owner can read" on public.items;
create policy "items: owner or family can read" on public.items
  for select to authenticated
  using ((select auth.uid()) = user_id
         or (shared_with_family and user_id in (select public.my_family_member_ids())));

drop policy "subscriptions: owner can read" on public.subscriptions;
create policy "subscriptions: owner or family can read" on public.subscriptions
  for select to authenticated
  using ((select auth.uid()) = user_id
         or (shared_with_family and user_id in (select public.my_family_member_ids())));

-- A person an item points to ("Adam"), so members can group shared items. Only that person's
-- row: name and kind, nothing else is stored on it.
drop policy "people: owner can read" on public.people;
create policy "people: owner or family can read" on public.people
  for select to authenticated
  using ((select auth.uid()) = user_id
         or (user_id in (select public.my_family_member_ids())
             and exists (select 1 from public.items i
                         where i.person_id = people.id
                           and i.user_id = people.user_id
                           and i.shared_with_family)));

-- Read-only through the Data API: changes go through the functions below.
revoke all on public.families, public.family_members, public.family_invites from anon, authenticated;
grant select on public.families, public.family_members, public.family_invites to authenticated;

-- ---------------------------------------------------------------------------
-- Triggers
-- ---------------------------------------------------------------------------

-- Sharing needs a family. A device that was offline when its owner left could still push a row
-- with the switch on; it is turned off here, and the next pull brings the change back.
create function public.share_needs_family()
returns trigger
language plpgsql
security invoker
set search_path = ''
as $$
begin
  if new.shared_with_family
     and not exists (select 1 from public.family_members where user_id = new.user_id) then
    new.shared_with_family := false;
  end if;
  return new;
end;
$$;

-- When a row stops being shared (or a shared row is deleted outright), members must drop it,
-- but they can no longer read it to find out. Marking the family makes their devices re-pull.
create function public.reset_family_on_unshare()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if not old.shared_with_family then
    return null;
  end if;
  if tg_op = 'UPDATE' then
    if new.shared_with_family then
      return null;
    end if;
  end if;
  update public.families f set reset_at = now()
  from public.family_members m
  where m.user_id = old.user_id and f.id = m.family_id;
  return null;
end;
$$;

create trigger items_share_needs_family
  before insert or update on public.items
  for each row execute function public.share_needs_family();
create trigger subscriptions_share_needs_family
  before insert or update on public.subscriptions
  for each row execute function public.share_needs_family();

create trigger items_reset_family_on_unshare
  after update of shared_with_family or delete on public.items
  for each row execute function public.reset_family_on_unshare();
create trigger subscriptions_reset_family_on_unshare
  after update of shared_with_family or delete on public.subscriptions
  for each row execute function public.reset_family_on_unshare();

-- Someone joined: everyone's devices pull the full set of shared rows again.
create function public.reset_family_on_join()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  update public.families set reset_at = now() where id = new.family_id;
  return null;
end;
$$;

create trigger family_members_reset_on_join
  after insert on public.family_members
  for each row execute function public.reset_family_on_join();

-- Someone left, was removed, or deleted their account.
create function public.after_family_member_left()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_next uuid;
begin
  -- Skipped when the family itself is being deleted (its row is already gone).
  if exists (select 1 from public.families where id = old.family_id) then
    if not exists (select 1 from public.family_members where family_id = old.family_id) then
      -- The last member left.
      delete from public.families where id = old.family_id;
    else
      if old.role = 'owner' then
        -- The member who joined earliest becomes the owner.
        select user_id into v_next
        from public.family_members
        where family_id = old.family_id
        order by joined_at, user_id
        limit 1;
        update public.family_members set role = 'owner'
        where family_id = old.family_id and user_id = v_next;
      end if;
      update public.families set reset_at = now() where id = old.family_id;
    end if;
  end if;

  -- Their items stay theirs and stop being shared, so joining another family later shares
  -- nothing until they choose again. Not needed when the account itself is being deleted.
  -- updated_at moves forward so the change wins last-write-wins on their devices.
  if exists (select 1 from auth.users where id = old.user_id) then
    update public.items
    set shared_with_family = false,
        updated_at = greatest(now(), updated_at + interval '1 millisecond')
    where user_id = old.user_id and shared_with_family;
    update public.subscriptions
    set shared_with_family = false,
        updated_at = greatest(now(), updated_at + interval '1 millisecond')
    where user_id = old.user_id and shared_with_family;
  end if;
  return null;
end;
$$;

create trigger family_members_after_left
  after delete on public.family_members
  for each row execute function public.after_family_member_left();

revoke execute on function
  public.share_needs_family(),
  public.reset_family_on_unshare(),
  public.reset_family_on_join(),
  public.after_family_member_left()
from public, anon, authenticated;

-- ---------------------------------------------------------------------------
-- Functions the app calls. Errors carry a short message the app maps to its own text:
--   not_signed_in, already_in_family, not_in_family, not_owner, family_full,
--   invite_invalid (unknown, used, cancelled or expired), cannot_remove_self, not_a_member.
-- ---------------------------------------------------------------------------

-- Codes are typed by hand: ignore case, spaces and the dash between the two groups of four.
create function public.normalize_invite_code(p_code text)
returns text
language sql
immutable
set search_path = ''
as $$
  select upper(regexp_replace(coalesce(p_code, ''), '[^A-Za-z0-9]', '', 'g'));
$$;

-- Starts a family with the caller as its owner.
create function public.create_family(p_name text, p_display_name text)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := (select auth.uid());
  v_family uuid;
begin
  if v_uid is null then
    raise exception 'not_signed_in' using errcode = '42501';
  end if;
  if exists (select 1 from public.family_members where user_id = v_uid) then
    raise exception 'already_in_family';
  end if;

  insert into public.families (name) values (btrim(p_name)) returning id into v_family;
  insert into public.family_members (family_id, user_id, display_name, role)
  values (v_family, v_uid, btrim(p_display_name), 'owner');
  return v_family;
end;
$$;

-- The family's open invite code, or a new one. Owner only.
create function public.create_family_invite()
returns table (invite_code text, invite_expires_at timestamptz)
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := (select auth.uid());
  v_family uuid;
  -- 31 characters: A–Z without I, L and O, and 2–9.
  v_alphabet constant text := 'ABCDEFGHJKMNPQRSTUVWXYZ23456789';
  v_code text;
  v_bytes bytea;
  v_byte int;
  v_i int;
begin
  select family_id into v_family
  from public.family_members where user_id = v_uid and role = 'owner';
  if v_family is null then
    raise exception 'not_owner';
  end if;
  if (select count(*) from public.family_members where family_id = v_family) >= 6 then
    raise exception 'family_full';
  end if;

  -- Close an expired code so a new one can be made.
  update public.family_invites set cancelled_at = now()
  where family_id = v_family and used_at is null and cancelled_at is null and expires_at <= now();

  return query
    select i.code, i.expires_at from public.family_invites i
    where i.family_id = v_family and i.used_at is null and i.cancelled_at is null;
  if found then
    return;
  end if;

  loop
    -- Random bytes from gen_random_uuid() (bytes 0–5 and 9–15 carry no version or variant
    -- bits). Bytes of 248 and above are skipped so every character is equally likely.
    v_code := '';
    while char_length(v_code) < 8 loop
      v_bytes := uuid_send(gen_random_uuid());
      foreach v_i in array array[0, 1, 2, 3, 4, 5, 9, 10, 11, 12, 13, 14, 15] loop
        v_byte := get_byte(v_bytes, v_i);
        if v_byte < 248 and char_length(v_code) < 8 then
          v_code := v_code || substr(v_alphabet, v_byte % 31 + 1, 1);
        end if;
      end loop;
    end loop;

    insert into public.family_invites (code, family_id, created_by)
    values (v_code, v_family, v_uid)
    on conflict (code) do nothing;
    exit when found;
  end loop;

  return query
    select i.code, i.expires_at from public.family_invites i where i.code = v_code;
end;
$$;

-- Cancels the family's open code. Owner only.
create function public.cancel_family_invite()
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_family uuid;
begin
  select family_id into v_family
  from public.family_members where user_id = (select auth.uid()) and role = 'owner';
  if v_family is null then
    raise exception 'not_owner';
  end if;
  update public.family_invites set cancelled_at = now()
  where family_id = v_family and used_at is null and cancelled_at is null;
end;
$$;

-- What the join screen shows for a code before joining: the family's name and its members.
-- Raises the same errors joining would.
create function public.preview_family_invite(p_code text)
returns table (family_name text, member_names text[])
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_uid uuid := (select auth.uid());
  v_family uuid;
begin
  if v_uid is null then
    raise exception 'not_signed_in' using errcode = '42501';
  end if;
  if exists (select 1 from public.family_members where user_id = v_uid) then
    raise exception 'already_in_family';
  end if;

  select i.family_id into v_family
  from public.family_invites i
  where i.code = public.normalize_invite_code(p_code)
    and i.used_at is null and i.cancelled_at is null and i.expires_at > now();
  if v_family is null then
    raise exception 'invite_invalid';
  end if;
  if (select count(*) from public.family_members where family_id = v_family) >= 6 then
    raise exception 'family_full';
  end if;

  return query
    select f.name,
           array(select m.display_name from public.family_members m
                 where m.family_id = f.id order by m.joined_at, m.user_id)
    from public.families f where f.id = v_family;
end;
$$;

-- Joins the family a code belongs to and uses the code up.
create function public.join_family(p_code text, p_display_name text)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := (select auth.uid());
  v_code text := public.normalize_invite_code(p_code);
  v_family uuid;
begin
  if v_uid is null then
    raise exception 'not_signed_in' using errcode = '42501';
  end if;
  if exists (select 1 from public.family_members where user_id = v_uid) then
    raise exception 'already_in_family';
  end if;

  -- Lock the code so two people can't use it at once.
  select i.family_id into v_family
  from public.family_invites i
  where i.code = v_code
    and i.used_at is null and i.cancelled_at is null and i.expires_at > now()
  for update;
  if v_family is null then
    raise exception 'invite_invalid';
  end if;

  -- Lock the family so the member count can't race past 6.
  perform 1 from public.families where id = v_family for update;
  if (select count(*) from public.family_members where family_id = v_family) >= 6 then
    raise exception 'family_full';
  end if;

  insert into public.family_members (family_id, user_id, display_name, role)
  values (v_family, v_uid, btrim(p_display_name), 'member');
  update public.family_invites set used_by = v_uid, used_at = now() where code = v_code;
  return v_family;
end;
$$;

-- Leaves the caller's family. The after-delete trigger hands over ownership, deletes an empty
-- family and turns the caller's share switches off.
create function public.leave_family()
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  delete from public.family_members where user_id = (select auth.uid());
  if not found then
    raise exception 'not_in_family';
  end if;
end;
$$;

-- Removes another member. Owner only; the owner leaves with leave_family().
create function public.remove_family_member(p_user_id uuid)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := (select auth.uid());
  v_family uuid;
begin
  select family_id into v_family
  from public.family_members where user_id = v_uid and role = 'owner';
  if v_family is null then
    raise exception 'not_owner';
  end if;
  if p_user_id = v_uid then
    raise exception 'cannot_remove_self';
  end if;
  delete from public.family_members where family_id = v_family and user_id = p_user_id;
  if not found then
    raise exception 'not_a_member';
  end if;
end;
$$;

revoke execute on function
  public.normalize_invite_code(text),
  public.create_family(text, text),
  public.create_family_invite(),
  public.cancel_family_invite(),
  public.preview_family_invite(text),
  public.join_family(text, text),
  public.leave_family(),
  public.remove_family_member(uuid)
from public, anon;

grant execute on function
  public.normalize_invite_code(text),
  public.create_family(text, text),
  public.create_family_invite(),
  public.cancel_family_invite(),
  public.preview_family_invite(text),
  public.join_family(text, text),
  public.leave_family(),
  public.remove_family_member(uuid)
to authenticated;
