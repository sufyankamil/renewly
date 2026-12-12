# 0003 — AI reading sends a scan's redacted text, never its images

- **Status:** Accepted
- **Date:** 2026-12-12
- **Issue:** #63

## Context

AGENTS.md §6 said document images and OCR text stay on the device. `docs/architecture.md` §4 already planned an Edge Function, `extract-fields`, that sends OCR text to an AI model, so the two disagreed. The on-device reader (#62) finds the kind of document and its dates from labels. It misses documents with unusual wording, and it can't suggest a better name than the kind of document.

## Decision

AI reading may send a scan's text, and only its text, to the AI provider through the `extract-fields` Edge Function, under these rules:

- **Opt-in, per scan.** The user asks for it on the review screen. Nothing is sent automatically or in the background.
- **Text only, redacted first.** The app sends the text it already keeps beside the pages (`ScanText.redact`: machine-readable zone lines, long digit runs and letter-digit codes removed). Images never leave the device.
- **Nothing kept on the server.** The function passes the text to the provider and returns the fields. It doesn't store or log the text or the reply. Only a per-user daily count is stored, for the rate limit.
- **Signed in only, with a daily limit** per user, enforced in Postgres.
- **No document numbers come back.** The reply is checked against a strict schema, and a suggested name that contains a long number or a letter-digit code is dropped.
- **The provider key is a Supabase secret**, never in the repo or the app.

The provider is Anthropic's Claude API, called with structured outputs so the reply is always valid JSON.

## Consequences

- AGENTS.md §6, `docs/architecture.md` §4 and `supabase/README.md` say what may leave the phone, and on what terms.
- The text goes to a third party (the AI provider), under its API data terms. The review screen will say so in one line (#64), and the privacy copy in Settings → About is updated with it.
- Signed-out and offline scans keep working with the on-device reader.
- Each reading costs money. The daily limit caps it per user. Raising the limit takes a migration.
- Sending images (for better reading of photos with little text) would need a new ADR.
