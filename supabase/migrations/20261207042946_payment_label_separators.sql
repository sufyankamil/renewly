-- Issue #24: the payment_label check missed card numbers split by separators.
--
-- The old check rejected only five or more digits in a row, so "4111 1111 1111 1111" or
-- "4111-1111-1111-1111" could be stored. The new check removes whitespace, dots, dashes,
-- underscores and slashes before looking for a run of five digits. This matches the app's
-- SubscriptionRules.isSafePaymentLabel, so synced data from any client obeys the same rule.

-- Drop the old check by what it checks, not by its generated name.
do $$
declare
  old_check record;
begin
  for old_check in
    select conname
    from pg_constraint
    where conrelid = 'public.subscriptions'::regclass
      and contype = 'c'
      and pg_get_constraintdef(oid) like '%payment_label%'
  loop
    execute format('alter table public.subscriptions drop constraint %I', old_check.conname);
  end loop;
end
$$;

alter table public.subscriptions
  add constraint subscriptions_payment_label_check check (
    char_length(payment_label) <= 60
    and regexp_replace(payment_label, '[[:space:]._/-]', '', 'g') !~ '[0-9]{5,}'
  );

comment on constraint subscriptions_payment_label_check on public.subscriptions is
  'A label such as "Visa ending 4821", never a card number: at most 60 characters and no '
  'run of five digits, even when split by spaces, dots, dashes, underscores or slashes.';
