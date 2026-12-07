-- Renewly initial schema: synced item details only (issue #14).
--
-- Rules (AGENTS.md §5–6):
--   * The device's SQLite database is the source of truth; these tables mirror it for sync.
--   * IDs are UUIDs generated on the device (v7 preferred), so offline rows sync without remapping.
--   * `updated_at` is set by the client and drives last-write-wins conflict resolution.
--   * `server_updated_at` is set by the server on every write and is the pull cursor for sync.
--   * Deletes are soft (`deleted_at`) so they propagate to other devices.
--   * No document images, OCR text, card numbers or document numbers are stored here.
--   * Every table has RLS; each user can only reach their own rows. `anon` gets nothing.

-- ---------------------------------------------------------------------------
-- Shared trigger: stamp server_updated_at on insert and update
-- ---------------------------------------------------------------------------
create function public.set_server_updated_at()
returns trigger
language plpgsql
security invoker
set search_path = ''
as $$
begin
  new.server_updated_at := now();
  return new;
end;
$$;

-- Trigger functions don't need to be callable through the API.
revoke execute on function public.set_server_updated_at() from public, anon, authenticated;

-- ---------------------------------------------------------------------------
-- people: who or what an item belongs to (Me, Spouse, Car…)
-- ---------------------------------------------------------------------------
create table public.people (
  id                uuid primary key default gen_random_uuid(),
  user_id           uuid not null default auth.uid() references auth.users (id) on delete cascade,
  name              text not null check (char_length(name) between 1 and 80),
  kind              text not null default 'person'
                      check (kind in ('self', 'person', 'vehicle', 'home')),
  created_at        timestamptz not null default now(),
  updated_at        timestamptz not null default now(),
  server_updated_at timestamptz not null default now(),
  deleted_at        timestamptz,
  -- Target for composite foreign keys, so items can only link to the same user's people.
  unique (id, user_id)
);

comment on table public.people is 'Owners of items (self, family members, vehicles, home). Synced from the device.';

-- ---------------------------------------------------------------------------
-- items: documents, warranties and receipts with an expiry date
-- ---------------------------------------------------------------------------
create table public.items (
  id                    uuid primary key default gen_random_uuid(),
  user_id               uuid not null default auth.uid() references auth.users (id) on delete cascade,
  person_id             uuid,
  title                 text not null check (char_length(title) between 1 and 120),
  category              text not null default 'other'
                          check (category in ('identity', 'vehicle', 'insurance', 'warranty', 'home', 'health', 'other')),
  issued_on             date,
  expires_on            date,
  original_location     text check (char_length(original_location) <= 120),
  notes                 text check (char_length(notes) <= 2000),
  reminder_offsets_days smallint[] not null default '{60,30,7}'
                          check (cardinality(reminder_offsets_days) <= 10
                                 and 0 <= all (reminder_offsets_days)
                                 and 365 >= all (reminder_offsets_days)),
  status                text not null default 'active'
                          check (status in ('active', 'renewed', 'archived')),
  created_at            timestamptz not null default now(),
  updated_at            timestamptz not null default now(),
  server_updated_at     timestamptz not null default now(),
  deleted_at            timestamptz,
  check (issued_on is null or expires_on is null or issued_on <= expires_on),
  -- person_id must belong to the same user; deleting the person clears only person_id.
  foreign key (person_id, user_id) references public.people (id, user_id)
    on delete set null (person_id)
);

comment on table public.items is 'Documents, warranties and receipts (metadata only, never images or OCR text). Synced from the device.';

-- ---------------------------------------------------------------------------
-- subscriptions: recurring payments and free trials
-- ---------------------------------------------------------------------------
create table public.subscriptions (
  id                   uuid primary key default gen_random_uuid(),
  user_id              uuid not null default auth.uid() references auth.users (id) on delete cascade,
  service_key          text check (char_length(service_key) <= 60),
  name                 text not null check (char_length(name) between 1 and 80),
  amount_minor         bigint not null default 0 check (amount_minor >= 0),
  currency             text not null check (currency ~ '^[A-Z]{3}$'),
  billing_cycle        text not null default 'monthly'
                         check (billing_cycle in ('weekly', 'monthly', 'yearly', 'custom')),
  cycle_days           integer check (cycle_days between 1 and 3660),
  next_renewal_on      date not null,
  subscribed_via       text not null default 'other'
                         check (subscribed_via in ('app_store', 'play_store', 'website', 'other')),
  -- A free-text label such as "Visa ending 4821". Five or more digits in a row are rejected,
  -- so a full card number can never be stored by mistake.
  payment_label        text check (char_length(payment_label) <= 60 and payment_label !~ '[0-9]{5,}'),
  is_trial             boolean not null default false,
  trial_ends_on        date,
  cancel_url           text check (cancel_url ~ '^https://' and char_length(cancel_url) <= 500),
  cancel_steps         text check (char_length(cancel_steps) <= 1000),
  reminder_offset_days smallint not null default 3 check (reminder_offset_days between 0 and 60),
  status               text not null default 'active' check (status in ('active', 'cancelled')),
  started_on           date,
  created_at           timestamptz not null default now(),
  updated_at           timestamptz not null default now(),
  server_updated_at    timestamptz not null default now(),
  deleted_at           timestamptz,
  check ((billing_cycle = 'custom') = (cycle_days is not null)),
  check (is_trial or trial_ends_on is null)
);

comment on table public.subscriptions is 'Recurring payments and trials. Amounts are integer minor units (ISO 4217 currency). Synced from the device.';

-- ---------------------------------------------------------------------------
-- user_settings: one row per user
-- ---------------------------------------------------------------------------
create table public.user_settings (
  user_id                  uuid primary key default auth.uid() references auth.users (id) on delete cascade,
  default_doc_offsets_days smallint[] not null default '{60,30,7}'
                             check (cardinality(default_doc_offsets_days) <= 10
                                    and 0 <= all (default_doc_offsets_days)
                                    and 365 >= all (default_doc_offsets_days)),
  default_sub_offset_days  smallint not null default 3 check (default_sub_offset_days between 0 and 60),
  reminder_time            time not null default '09:00',
  currency                 text not null default 'USD' check (currency ~ '^[A-Z]{3}$'),
  backup_provider          text not null default 'none'
                             check (backup_provider in ('none', 'icloud', 'google_drive')),
  created_at               timestamptz not null default now(),
  updated_at               timestamptz not null default now(),
  server_updated_at        timestamptz not null default now()
);

comment on table public.user_settings is 'Per-user preferences. Synced from the device.';

-- ---------------------------------------------------------------------------
-- Triggers
-- ---------------------------------------------------------------------------
create trigger people_set_server_updated_at
  before insert or update on public.people
  for each row execute function public.set_server_updated_at();

create trigger items_set_server_updated_at
  before insert or update on public.items
  for each row execute function public.set_server_updated_at();

create trigger subscriptions_set_server_updated_at
  before insert or update on public.subscriptions
  for each row execute function public.set_server_updated_at();

create trigger user_settings_set_server_updated_at
  before insert or update on public.user_settings
  for each row execute function public.set_server_updated_at();

-- ---------------------------------------------------------------------------
-- Indexes: sync pulls ("my rows changed since X") and foreign keys
-- ---------------------------------------------------------------------------
create index people_user_sync_idx        on public.people (user_id, server_updated_at);
create index items_user_sync_idx         on public.items (user_id, server_updated_at);
create index subscriptions_user_sync_idx on public.subscriptions (user_id, server_updated_at);
create index items_person_id_idx         on public.items (person_id) where person_id is not null;

-- ---------------------------------------------------------------------------
-- Row Level Security
-- ---------------------------------------------------------------------------
alter table public.people        enable row level security;
alter table public.items         enable row level security;
alter table public.subscriptions enable row level security;
alter table public.user_settings enable row level security;

-- people
create policy "people: owner can read" on public.people
  for select to authenticated using ((select auth.uid()) = user_id);
create policy "people: owner can insert" on public.people
  for insert to authenticated with check ((select auth.uid()) = user_id);
create policy "people: owner can update" on public.people
  for update to authenticated
  using ((select auth.uid()) = user_id) with check ((select auth.uid()) = user_id);
create policy "people: owner can delete" on public.people
  for delete to authenticated using ((select auth.uid()) = user_id);

-- items
create policy "items: owner can read" on public.items
  for select to authenticated using ((select auth.uid()) = user_id);
create policy "items: owner can insert" on public.items
  for insert to authenticated with check ((select auth.uid()) = user_id);
create policy "items: owner can update" on public.items
  for update to authenticated
  using ((select auth.uid()) = user_id) with check ((select auth.uid()) = user_id);
create policy "items: owner can delete" on public.items
  for delete to authenticated using ((select auth.uid()) = user_id);

-- subscriptions
create policy "subscriptions: owner can read" on public.subscriptions
  for select to authenticated using ((select auth.uid()) = user_id);
create policy "subscriptions: owner can insert" on public.subscriptions
  for insert to authenticated with check ((select auth.uid()) = user_id);
create policy "subscriptions: owner can update" on public.subscriptions
  for update to authenticated
  using ((select auth.uid()) = user_id) with check ((select auth.uid()) = user_id);
create policy "subscriptions: owner can delete" on public.subscriptions
  for delete to authenticated using ((select auth.uid()) = user_id);

-- user_settings
create policy "user_settings: owner can read" on public.user_settings
  for select to authenticated using ((select auth.uid()) = user_id);
create policy "user_settings: owner can insert" on public.user_settings
  for insert to authenticated with check ((select auth.uid()) = user_id);
create policy "user_settings: owner can update" on public.user_settings
  for update to authenticated
  using ((select auth.uid()) = user_id) with check ((select auth.uid()) = user_id);
create policy "user_settings: owner can delete" on public.user_settings
  for delete to authenticated using ((select auth.uid()) = user_id);

-- ---------------------------------------------------------------------------
-- Data API grants. New tables are no longer exposed automatically, so grant explicitly:
-- signed-in users only (RLS still limits them to their own rows); anon gets nothing.
-- ---------------------------------------------------------------------------
revoke all on public.people, public.items, public.subscriptions, public.user_settings from anon;
grant select, insert, update, delete
  on public.people, public.items, public.subscriptions, public.user_settings
  to authenticated;
