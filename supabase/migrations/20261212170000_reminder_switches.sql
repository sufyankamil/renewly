-- Issue #73: document and subscription reminders can each be turned off in Settings.
--
-- Both start on, so existing rows and older app versions (which don't send these columns)
-- keep every reminder. Adding columns changes no RLS policy: the existing row policies on
-- public.user_settings already cover every column.
alter table public.user_settings
  add column document_reminders boolean not null default true,
  add column subscription_reminders boolean not null default true;

comment on column public.user_settings.document_reminders is
  'Whether documents get expiry reminders. Reminders are scheduled on the device.';
comment on column public.user_settings.subscription_reminders is
  'Whether subscriptions get renewal and trial reminders. Reminders are scheduled on the device.';
