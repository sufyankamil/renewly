-- Issue #63: daily allowance for AI reading (the extract-fields Edge Function, ADR 0003).
--
-- One row per user per day (UTC) counting readings. Only the count is stored: never the scan
-- text, the reply or anything read from it.
--
-- The function claims a reading with claim_extraction() using the service role. Users can read
-- their own count but can't write it, so nobody can reset their own allowance.

create table public.extraction_usage (
  user_id uuid not null references auth.users (id) on delete cascade,
  day     date not null default (now() at time zone 'utc')::date,
  count   integer not null default 0 check (count >= 0),
  primary key (user_id, day)
);

comment on table public.extraction_usage is
  'AI readings per user per UTC day, for the extract-fields daily limit. Counts only.';

alter table public.extraction_usage enable row level security;

create policy "extraction_usage: owner can read" on public.extraction_usage
  for select to authenticated using ((select auth.uid()) = user_id);

revoke all on public.extraction_usage from public, anon, authenticated;
grant select on public.extraction_usage to authenticated;
grant select, insert, update, delete on public.extraction_usage to service_role;

-- Takes one reading from p_user's allowance for today. Returns false once 20 are used.
-- The limit lives here, not in a parameter, so a caller can't raise it. Older days are
-- dropped as it goes, so the table stays one row per active user.
create function public.claim_extraction(p_user uuid)
returns boolean
language plpgsql
security invoker
set search_path = ''
as $$
declare
  today   date := (now() at time zone 'utc')::date;
  claimed boolean;
begin
  delete from public.extraction_usage where user_id = p_user and day < today;

  insert into public.extraction_usage as u (user_id, day, count)
  values (p_user, today, 1)
  on conflict (user_id, day) do update
    set count = u.count + 1
    where u.count < 20
  returning true into claimed;

  return coalesce(claimed, false);
end;
$$;

revoke execute on function public.claim_extraction(uuid) from public, anon, authenticated;
grant execute on function public.claim_extraction(uuid) to service_role;
