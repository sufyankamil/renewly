# 0001 — Tech stack

- **Status:** Accepted
- **Date:** 2026-12-06
- **Issue:** #3

## Context

Renewly is a camera-, offline- and notification-heavy mobile app for iOS and Android that handles sensitive documents. We want one codebase, a strict and testable architecture, near-zero running cost at launch, and private storage by default.

## Decision

| Concern | Choice |
|---|---|
| App framework | **Flutter** (iOS + Android from one codebase) |
| Architecture | **MVVM**: View → ViewModel → Repository → Data source |
| State management and DI | **Riverpod 3** with code generation (`@riverpod`) |
| Immutable models and state | `freezed` + `json_serializable` |
| Navigation | `go_router` |
| Local database | **drift** (SQLite), the source of truth |
| Scanning and OCR | `google_mlkit_document_scanner`, `google_mlkit_text_recognition` (on-device) |
| Notifications | `flutter_local_notifications` + `timezone` |
| Backend | **Supabase**: Auth, Postgres with RLS, Edge Functions (AI extraction) |
| Payments (later) | RevenueCat (`purchases_flutter`) |
| Lints | `very_good_analysis` |
| Tests | `flutter_test`, `mocktail` |

## Why

- **Flutter over React Native:** its ML Kit scanner and OCR plugins are more mature, drift gives typed, reactive SQLite, notifications are reliable, and custom UI looks the same on both platforms. React Native's main advantages, over-the-air updates and web code reuse, matter less for this app.
- **Riverpod:** compile-safe dependency injection, easy test overrides, `AsyncValue` for loading and error states, and ViewModels that aren't tied to `BuildContext`.
- **drift + Supabase instead of one or the other:** local-first keeps the app instant and offline, and keeps images private. Supabase adds accounts, sync of small metadata rows, and a server-side place to hold the AI key, all within its free tier.
- **Images not stored on our servers:** this removes storage cost and most privacy risk. Backups go to the user's own cloud.

## Consequences

- We maintain a sync layer (queue, cursor, conflict rules) instead of relying on a hosted real-time database.
- Code generation adds a `build_runner` step. Generated files are committed so CI and reviewers see them.
- The free tier limits (Supabase: 500 MB database, 50k monthly active users) are far above MVP needs, so we revisit this before launch.
