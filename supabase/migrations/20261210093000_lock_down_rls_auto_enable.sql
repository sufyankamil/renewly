-- Issue #56: the security advisor flags public.rls_auto_enable() as a SECURITY DEFINER
-- function that anon and authenticated can call through /rest/v1/rpc/rls_auto_enable.
--
-- It isn't ours: hosted projects get it from Supabase's "enable RLS automatically" setting,
-- where the event trigger `ensure_rls` calls it to switch on RLS for every new table in
-- public. That safety net is worth keeping. Event triggers run whatever the EXECUTE grants
-- say, so revoking EXECUTE closes the API hole without turning the safety net off.
--
-- Local and CI databases don't have the function, hence the check.

do $$
begin
  if exists (
    select 1
    from pg_proc p
    join pg_namespace n on n.oid = p.pronamespace
    where n.nspname = 'public' and p.proname = 'rls_auto_enable'
  ) then
    revoke execute on function public.rls_auto_enable() from public, anon, authenticated;
  end if;
end
$$;
