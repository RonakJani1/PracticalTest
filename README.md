# PracticalTest (macOS) — Founding Assignment Demo

A macOS SwiftUI demo app built for the **Founding iOS/macOS App Developer (AI)** assignment.

It demonstrates:
- ✅ Local auth (Sign Up / Login) backed by **SQLite**
- ✅ Continuous random number generation (live stream)
- ✅ Local persistence of events with sync state (`pending` → `synced`)
- ✅ Periodic batch sync to **Firebase Firestore**
- ✅ LLM “status message” generated every **1 minute** using **Ollama** (local HTTP server)
- ✅ Basic security approach (salted password hashing) + session handling
- ✅ Environment-based configuration (Staging/Prod style setup)
- ✅ Documentation + test cases included in `/Docs`

---

## Features Implemented (Assignment Checklist)

### 1) User Authentication (Local)
- Create account + login using email/password.
- User is stored locally in SQLite (`users` table).
- Password is **not stored as plain text** (salt + hash).

### 2) Random Number Stream (Local + UI)
- Random numbers are generated continuously while user is logged in.
- Each generated number is saved as an **event** in SQLite (`events` table).
- Dashboard shows:
  - **Live Stream** (latest 60)
  - Last generated value
  - Pending count + last sync info

### 3) Sync to Firestore (Remote)
- Sync pipeline runs on an interval (default **300s / 5 min**) + one immediate sync on start.
- Only **pending** events are uploaded.
- After successful upload, those events are marked **synced** locally.

Firestore path used:
`users/{userId}/batches/{batchId}`

Each batch stores:
- `batchId`, `userId`, `count`, `createdAt`
- `events: [{ id, value, timestamp }]`

### 4) LLM Integration (Local LLM via Ollama)
- Every **60 seconds**, app reads the latest 60 events from SQLite
- Sends them to Ollama `/api/generate`
- Saves the response in SQLite (`llm_responses` table)
- Dashboard displays **Latest LLM Response (1/min)**

> Note: LLM runs locally (offline) using Ollama. No paid API keys required.

### 5) Push Notifications (Optional)
- UI has “Enable Push”.
- For this assignment, push is optional (can be skipped if not required).
- Firebase Messaging logs may appear even if not fully configured for push.

---

## Environment Setup

The app supports environment-based config via `AppConfig` (example: **staging**, **prod**).

You can run:
- `PracticalTest` (default)
- `PracticalTest-Staging` (staging behavior)

Environment is visible on Dashboard:
- `Env: staging` / `Env: prod`

Typical things controlled by environment:
- Firebase project / configuration
- Feature toggles (push optional)
- Logging behavior

---

## Project Structure (High Level)

- `App/` — App entry, Root flow, AppDelegate
- `UI/` — Login + Dashboard UI
- `Domain/` — Models (User, RandomEvent, LLMResponse, etc.)
- `Data/Local/` — SQLiteStore, Repositories, Schema/Migrations
- `Data/Remote/` — Firebase services / sync layer
- `Infrastructure/` — Logging, hashing, network monitor, session store, timers
- `CloudFunctions/` — (Optional/placeholder for future server-side logic)
- `Docs/` — Assignment writeups + test plan

---

## Docs Included (Assignment)
All related docs are inside `/Docs`:

- `Docs/Architecture.md` — system design, modules, data flow
- `Docs/SQLite.md` — schema, DB path, migrations, queries
- `Docs/Firebase.md` — Firestore structure + setup
- `Docs/Security.md` — password hashing approach + storage
- `Docs/TestCase.md` — test plan + scenarios

---

## How To Run

### 1) Open & Run
1. Open `PracticalTest.xcodeproj`
2. Select scheme: `PracticalTest` or `PracticalTest-Staging`
3. Run on **My Mac**

---

## Local Database (SQLite)

SQLite file is created inside the macOS sandbox:

`~/Library/Containers/<bundle-id>/Data/Library/Application Support/<AppFolder>/<db>.sqlite`

Example from logs:
`.../Application Support/FoundingApp/founding_app.sqlite`

If you want it to match the app name, update in `SQLiteStore` init:
- `filename: "practical_test.sqlite"`
- `appFolder: "PracticalTest"`

---

## Firebase Firestore Setup

### Steps
1. Firebase Console → Create project
2. Add **Apple app (iOS/macOS)** using your bundle identifier
3. Download `GoogleService-Info.plist`
4. Add it to Xcode project (Target membership: `PracticalTest`)
5. Firebase Console → Firestore → Create DB

### Rules (Dev/Test)
For assignment testing, you can keep dev-friendly rules temporarily.
(Production rules are documented in `Docs/Firebase.md`)

---

## Ollama Setup (Apple Silicon) — LLM

### Install + Run
1. Install Ollama
2. Start server:
   ```bash
   ollama serve
Pull a model (recommended lightweight):

ollama pull phi3

Verify models:

curl http://127.0.0.1:11434/api/tags


Test generation:

curl http://127.0.0.1:11434/api/generate -d '{
  "model":"phi3",
  "prompt":"Say hello in 1 line",
  "stream":false
}'

Notes :

If you see: model 'phi3' not found → run ollama pull phi3

LLM response should contain the JSON key response when stream:false

What To Test (Quick Checklist)
Login / Signup

Create account → should land on Dashboard

Logout → should return to Login screen

Login again → should restore session + pipelines

Random Stream

Live Stream list should grow (latest 60)

Each new item initially shows ⏳ (pending)

Firestore Sync

After sync interval or initial sync:

pending events become ✅ (synced)

Firestore shows a new batch under users/{userId}/batches/{batchId}

LLM (Ollama)

After 1 minute:

“Latest LLM Response (1/min)” should show a sentence

Also stored in SQLite table llm_responses

Common Notes / Debugging

macOS sandbox network logs (networkd / dnssd) can appear and are usually safe to ignore.

If LLM shows —, confirm:

ollama serve is running

correct model name exists in ollama list / /api/tags

If ✅ appears only after re-login:

check SyncManager.start() is called after login

ensure eventRepo.markSynced(ids:) updates the DB properly
