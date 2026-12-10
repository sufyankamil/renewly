-- Last-write-wins on the server (AGENTS.md §5, issue #53).
--
-- Devices push with an upsert. Without this guard, a device that was offline could push an
-- older version of a row over a newer one from another device. The guard keeps the row with
-- the later `updated_at` (set by the device at the time of the edit) and silently skips the
-- older write, so sync stays a plain upsert.

create function public.keep_newer_row()
returns trigger
language plpgsql
security invoker
set search_path = ''
as $$
begin
  if new.updated_at < old.updated_at then
    -- Skip this update: the stored row is newer. Later triggers (server_updated_at) don't run.
    return null;
  end if;
  return new;
end;
$$;

revoke execute on function public.keep_newer_row() from public, anon, authenticated;

-- Triggers fire in name order: "*_keep_newer" runs before "*_set_server_updated_at".
create trigger people_keep_newer
  before update on public.people
  for each row execute function public.keep_newer_row();

create trigger items_keep_newer
  before update on public.items
  for each row execute function public.keep_newer_row();

create trigger subscriptions_keep_newer
  before update on public.subscriptions
  for each row execute function public.keep_newer_row();

create trigger user_settings_keep_newer
  before update on public.user_settings
  for each row execute function public.keep_newer_row();

-- Pull cursor for settings, like the other tables.
create index user_settings_user_sync_idx on public.user_settings (user_id, server_updated_at);
