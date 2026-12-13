-- Issue #116, ADR 0005: a document may have a type from the catalogue built into the app,
-- such as 'passport' or 'ae.residence_visa'.
--
-- Plain text, not an enum or a check against a list: the catalogue lives in the app and grows
-- with it, and a key from a newer app version must sync through older ones untouched.
-- Nullable, so existing rows and older app versions (which don't send it) stay untyped.
-- Adding a column changes no RLS policy: the existing row policies on public.items, and the
-- family read policy (ADR 0004), already cover every column.
alter table public.items
  add column doc_type text check (char_length(doc_type) between 1 and 60);

comment on column public.items.doc_type is
  'Document type key from the app''s built-in catalogue (ADR 0005), or null. Not personal data.';
