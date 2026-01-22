# PracticalTest (macOS) — Founding Assignment Demo

A macOS SwiftUI demo app built for the **Founding iOS/macOS App Developer (AI)** assignment.

This project demonstrates:
- ✅ Local authentication (Sign Up / Login) backed by **SQLite**
- ✅ Continuous random number generation (live stream)
- ✅ Local persistence of events with sync state (`pending` → `synced`)
- ✅ Periodic batch sync to **Firebase Firestore**
- ✅ LLM “status message” generated every **1 minute** using a **local on-device model**
  - via `llama.cpp` compiled into an **XCFramework**
  - no Ollama / no external server required
- ✅ Basic security approach (salted password hashing) + session handling
- ✅ Environment-based configuration (Dev / Staging / Prod style)
- ✅ Complete documentation + test cases in `/Docs`

---

## Features Implemented (Assignment Checklist)

### 1) User Authentication (Local)
- Create account + login using email/password
- User stored locally in SQLite (`users` table)
- Password is **not stored as plain text** (salt + hash)

---

### 2) Random Number Stream (Local + UI)
- Random numbers are generated continuously while user is logged in
- Each generated number is saved as an **event** in SQLite (`events` table)
- Dashboard shows:
  - **Live Stream** (latest 60 events)
  - Last generated value
  - Pending count + last sync info

---

### 3) Sync to Firestore (Remote)
- Sync pipeline runs on an interval (default **300s / 5 min**)  
  + one immediate sync on app start
- Only **pending** events are uploaded
- After successful upload, those events are marked **synced** locally

**Firestore structure**
users/{userId}/batches/{batchId}


Each batch contains:
- `batchId`
- `userId`
- `count`
- `createdAt`
- `events: [{ id, value, timestamp }]`

---

### 4) LLM Integration (Local Model via XCFramework)
- Every **60 seconds**, app reads the latest 60 events from SQLite
- Generates a short “status message” using a local **GGUF** model
- Inference is done via `llama.xcframework` (compiled from `llama.cpp`)
- Response is stored in SQLite (`llm_responses` table)
- Dashboard displays **Latest LLM Response (1/min)**

✅ Fully local & offline after model download  
❌ No Ollama, no HTTP server, no paid APIs

---

### 5) Push Notifications (Optional)
- UI contains “Enable Push”
- Push is **optional** for this assignment
- Firebase logs may appear even if push is not fully configured

---

## Project Structure (High Level)

PracticalTest/
│
├── App/ # App entry, root flow, AppDelegate
├── UI/ # Login + Dashboard UI
├── Domain/ # Models (User, RandomEvent, LLMResponse)
├── Data/
│ ├── Local/ # SQLite store, repositories, schema
│ └── Remote/ # Firebase sync layer
├── Infrastructure/ # Hashing, logging, session, timers
├── Resources/
│ └── Models/ # Local GGUF model (NOT committed)
├── ThirdParty/
│ ├── llama.xcframework # Prebuilt native LLM runtime
│ └── llama.cpp # Reference source (optional)
├── Docs/ # Assignment documentation
└── PracticalTest.xcodeproj


---

## Docs Included (Assignment)

All documentation required for the assignment lives inside `/Docs`:

- `Docs/Architecture.md` — system design & data flow
- `Docs/SQLite.md` — schema, migrations, queries
- `Docs/Firebase.md` — Firestore setup & structure
- `Docs/Security.md` — password hashing & session handling
- `Docs/TestCase.md` — test plan & scenarios

---

## Requirements

- macOS (Apple Silicon recommended)
- Xcode 15+
- Firebase project (only if you want to test sync)

> ⚠️ The LLM model file is **NOT included** in GitHub  
> because GitHub rejects files larger than 100MB.

---

## How To Download & Run

### 1️ Clone the Repository
```bash
git clone <your-repo-url>
cd PracticalTest

2️⃣ Open in Xcode

Open:

PracticalTest.xcodeproj


Select scheme:

PracticalTest

or PracticalTest-Staging

Run on:

My Mac
🧠 Local LLM Model Setup (Required)
Why the model is not in Git

GGUF model files are 300–500MB.
GitHub rejects files larger than 100MB.

This is intentional and documented.

Step 1 — Download a GGUF Model

Example tested model:

Qwen2.5-0.5B-Instruct-Q4_K_M.gguf


(Any llama.cpp–compatible GGUF model works.)

Step 2 — Place the Model

Copy the model to:

PracticalTest/Resources/Models/


Example:

PracticalTest/Resources/Models/Qwen2.5-0.5B-Instruct-Q4_K_M.gguf

Step 3 — Verify Filename in Code

Ensure the filename matches what LocalLlamaService loads.

Once present:

LLM response updates every 1 minute

App works offline

🔍 How to Verify XCFramework Usage

Search for LlamaBridge

Look for:

llama_model_load_from_file


There should be no network calls like:

http://127.0.0.1:11434


Disable internet → LLM still works ✅

☁️ Firebase Setup (Optional)

Create Firebase project

Add Apple app (bundle ID)

Download GoogleService-Info.plist

Add to Xcode target

Enable Firestore

Dev rules are acceptable for this assignment.
Production rules are documented in Docs/Firebase.md.

🗄️ SQLite Location (macOS)
~/Library/Containers/<bundle-id>/Data/Library/Application Support/<AppFolder>/<db>.sqlite


DB name configurable in SQLiteStore.

🧪 What to Test Quickly
Authentication

Signup → Dashboard

Logout → Login

Login again → session restored

Random Stream

Live updates

⏳ → ✅ after sync

Firestore

Batches appear under user document

LLM

New response every minute

Stored in SQLite

If responses repeat:

Ensure prompt input changes

Clear llama context between runs

🧩 Third-Party Notes
Why llama.xcframework is committed

Reviewer does not need to build C++ locally

Ensures reproducible, on-device inference

Why llama.cpp exists

Reference for framework build

Not required to run the app

🗂️ Git Notes
.gitignore (Important)
# Xcode
.DS_Store
xcuserdata/
DerivedData/

# Build
build/
*.log

# LLM models (DO NOT COMMIT)
*.gguf
*.bin
*.safetensors

# llama.cpp local models
ThirdParty/llama.cpp/models/

# Optional: ignore dSYMs
**/*.dSYM/
