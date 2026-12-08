-- Issue #30: keep a 29th to 31st billing day across renewals.
--
-- Monthly and yearly renewals clamp to the end of shorter months (31 Jan -> 28 Feb). Once the
-- clamped date is saved, the original day was lost. billing_day keeps it, so the app can roll
-- 28 Feb on to 31 Mar. It is set only for monthly and yearly cycles. Existing rows start from
-- the day of their next renewal, which is what they renewed on so far.
--
-- Adding a nullable column changes no RLS policy: the existing row policies on
-- public.subscriptions already cover every column.
alter table public.subscriptions
  add column billing_day smallint;

update public.subscriptions
  set billing_day = extract(day from next_renewal_on)::smallint
  where billing_cycle in ('monthly', 'yearly');

alter table public.subscriptions
  add constraint subscriptions_billing_day_check check (
    billing_day is null
    or (billing_day between 1 and 31 and billing_cycle in ('monthly', 'yearly'))
  );

comment on column public.subscriptions.billing_day is
  'Day of the month (1 to 31) a monthly or yearly subscription renews on. Null for weekly and '
  'custom cycles. Kept when a shorter month clamps next_renewal_on.';

-- Issue #40 (Settings): the currency for new subscriptions follows the device's region until
-- the user picks one. Null means "follow the device", so the column drops NOT NULL and its
-- USD default. The ISO 4217 check still applies to any value that is set.
alter table public.user_settings
  alter column currency drop not null,
  alter column currency drop default;

comment on column public.user_settings.currency is
  'ISO 4217 currency for new subscriptions. Null follows the device''s region.';
