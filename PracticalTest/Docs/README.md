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

## Local LLM Integration

## Local LLM (Offline) Support

This project supports running a GGUF model fully **on-device** using **llama.cpp**.

### What we did
- Built **llama.cpp** as an **Apple XCFramework** (iOS device + iOS simulator + macOS slices).
- Added the generated `llama.xcframework` to the **repository root** (or `/ThirdParty/llama/`) so the project builds without requiring contributors to compile C++ locally.
- Added an Objective-C++ bridge (`LlamaBridge.mm/.h`) to call llama.cpp C API from Swift.
- Added `LocalLlamaService.swift` which loads the GGUF model once and generates responses via the bridge.

### Why XCFramework?
We use an XCFramework because:
- It bundles multiple architectures (arm64 / x86_64 / simulator) in a single artifact.
- It avoids build failures due to CMake / toolchain setup differences on contributor machines.
- It makes CI and onboarding much faster (clone → build → run).
- It keeps Swift code clean by isolating C/C++ interop inside an Objective-C++ bridge.

### Model
The GGUF model is included in the app bundle under:
`Resources/Models/*.gguf`

Example:
- `Qwen2.5-0.5B-Instruct-Q4_K_M.gguf`

Only the xcframework is linked to the app target.

## Docs
- `Architecture_UPDATED.md` — decisions + threading model + data flow
- `SQLite_UPDATED.md` — schema + storage path
- `Firebase_UPDATED.md` — Firestore + optional push
- `Security_UPDATED.md` — security review
- `TestCase_UPDATED.md` — manual test plan
