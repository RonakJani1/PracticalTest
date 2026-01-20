# PracticalTest — Founding macOS/iOS Engineer Assignment

A macOS SwiftUI app that:
- Creates local user accounts and logs in
- Generates **1 random number/sec** with timestamp
- Persists to **SQLite**
- Syncs pending events to **Firebase Firestore every 5 min** (offline safe)
- (Optional) Runs **on-device LLM** via **Ollama** every 1 min
- (Optional) Receives push notification on cloud ingestion

## Requirements coverage
- Data generation + auth + 1/sec events: see `RandomNumberEngine` (assignment requires 1/sec with timestamp).
- SQLite persistence: `SQLiteStore` + repositories.
- Firestore sync every 5 min + offline handling: `SyncManager`.
- LLM every minute (optional): `LLMProcessor` calling Ollama on localhost.
- Push indicator (optional): `PushNotificationManager` + Cloud Function.

## Quick start
1. Open in Xcode → select macOS scheme → Run.
2. In Signing & Capabilities:
   - App Sandbox → enable Outgoing Connections (Client)
3. Create account → you should see the Dashboard and continuously updating stream.

## Firebase (Firestore sync)
Follow `Firebase_UPDATED.md` to:
- create a Firebase project
- add the macOS app + `GoogleService-Info.plist`
- enable Outgoing Connections (Client)
When configured, the app uploads pending events every 5 minutes.

## Ollama (optional LLM)
1. Install Ollama for macOS.
2. In Terminal (NOT inside an Ollama chat session):
   - `ollama pull gemma3`
   - `ollama serve`
3. Keep `ollama serve` running.
4. The app should show a new “Latest LLM Response” roughly every minute.

Tip: If your terminal shows `>>>`, you are inside `ollama run ...`. Type `/bye` to exit back to shell.

## Docs
- `Architecture_UPDATED.md` — decisions + threading model + data flow
- `SQLite_UPDATED.md` — schema + storage path
- `Firebase_UPDATED.md` — Firestore + optional push
- `Security_UPDATED.md` — security review
- `TestCase_UPDATED.md` — manual test plan
