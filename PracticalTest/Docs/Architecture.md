# Architecture

This project implements the assignment using **Clean Architecture + MVVM**, an **offline‑first** data model, and **safe concurrency**.

## Goals
- Correctness under concurrency: continuous generation + periodic sync + optional LLM
- Offline-first durability (no data loss without internet)
- Testability (domain logic behind protocols)
- Clear ownership and lifecycle (start/stop pipelines on login/logout)

## Layers

### UI (SwiftUI)
- `LoginView`, `DashboardView`
- Presentation only (no SQL / Firestore / HTTP)

### App State / Composition Root
- `AppState` wires repositories + services and controls pipeline lifecycle.

### Domain
- `RandomNumberEngine`: generates 1 event/sec
- `SyncManager`: uploads pending events every 5 minutes
- `LLMProcessor` (optional): summarizes the last 60 numbers every minute via Ollama

### Data
- Local: SQLite via `actor SQLiteStore`
- Remote: Firebase Firestore (and optionally Messaging)

## Threading model
- SQLite access is serialized by `actor SQLiteStore` to prevent race conditions/corruption.
- Long-running work uses structured concurrency:
  - Each pipeline owns a cancellable `Task` (preferred) or a `Timer`.
- UI updates always happen on `@MainActor`.

## Local LLM Architecture

This project integrates an on-device Large Language Model using `llama.cpp`.

### Key points
- No server calls are used for text generation
- A `.gguf` model is bundled with the app
- Inference runs fully offline

### Flow
Swift UI
→ LocalLlamaService
→ Objective-C++ Bridge (LlamaBridge.mm)
→ llama.cpp (via xcframework)
→ GGUF model


## Data flow (high level)

```
Login/Signup
   |
   v
 AppState sets currentUser
   |
   +--> RandomNumberEngine (1/sec) -> EventRepository -> SQLiteStore(events)
   |
   +--> SyncManager (5 min) -> EventRepository.pending -> Firestore -> markSynced()
   |
   +--> LLMProcessor (1 min) -> Ollama HTTP -> LLMResponseRepository -> SQLiteStore(llm_responses)
```

## Key decisions
- **SQLite over Core Data**: explicit schema + easier batch operations.
- **Actor-serialized persistence**: simplest safe model under generator + sync + LLM concurrency.
- **Batch upload docs**: one Firestore document per sync batch (easy to debug + easy to trigger server-side work).

## Tradeoffs / constraints
- True push notifications usually require Apple Developer Program + APNs setup in Firebase.
- Ollama is optional; app should continue functioning if `ollama serve` isn’t running.
