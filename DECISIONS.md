# Architecture Decisions

This document records three key architectural decisions made in ParentLink and the reasons behind them.

## 1. Riverpod for State Management and Dependency Injection

- **Choice:** Use `flutter_riverpod` (with `riverpod_annotation` / `riverpod_generator`) for application state and dependency injection.
- **Reasons:**
  - **Testability:** Any repository, service, clock (`nowProvider`), or configuration provider can be overridden per test via `ProviderScope(overrides: [...])`, allowing widget and integration tests to run deterministically without real network, camera, or Firebase dependencies.
  - **Async state handling:** `AsyncValue` provides built-in `loading`, `error`, and `data` states, which keeps loading indicators and retry actions consistent across parent, teacher, leadership, and AI summary screens.
  - **Separation of concerns:** Business logic and derived state (such as parent record filtering, attendance rates, and flavour-based data-source selection) live in providers and domain files rather than inside widget `build()` methods.

## 2. Repository and Service Interfaces

- **Choice:** Define abstract interfaces for data sources and platform services (`SchoolDataRepository`, `AuthRepository`, `StudentRepository`, `MessagingRepository`, `CameraScannerService`, `TermSummaryService`) with separate implementations for in-memory/local JSON, REST, Firebase, and test fakes.
- **Reasons:**
  - **Swappable backends:** `schoolDataSourceProvider` selects Firebase, REST, or local persistence based on `AppFlavor` and `--dart-define` flags without changing any UI screen.
  - **Safe production guard:** In the `production` flavour, missing backend configuration fails fast with a `StateError` instead of silently falling back to local demo data.
  - **Offline and CI testing:** Screens and workflows are verified in CI using in-memory and fake implementations (`FakeFirebaseFirestore`, `FakeTermSummaryService`, fake `CameraScannerService`) without needing live external services.

## 3. Keeping the AI Provider Key on the Server

- **Choice:** Route AI term summary requests through the Express backend (`backend/src/ai_summary.js`) instead of calling the Gemini API directly from the Flutter app.
- **Reasons:**
  - **Secret protection:** Embedding an API key in a mobile APK or web bundle exposes it to extraction; keeping `GEMINI_API_KEY` on the server ensures the credential never ships in client builds.
  - **Privacy and payload control:** The Flutter client sends only anonymous term metrics (term name, attendance counts, subject scores, and behavior note text/severity) after explicit user consent, and never transmits student names, student IDs, parent details, or auth tokens.
  - **Validation and safe fallback:** The backend validates inputs, enforces output token limits, and handles provider errors cleanly so the app can fall back to a local template summary if the AI service is unavailable.
