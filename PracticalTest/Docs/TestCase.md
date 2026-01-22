# Test Cases

## Authentication
1. Create account with email/password
   - Expect: user row exists in SQLite; session can be restored on relaunch (if implemented).
2. Login with wrong password
   - Expect: error shown; no session created; pipelines not started.
3. Logout
   - Expect: session cleared and generator/sync/LLM tasks stop; UI resets.

## Random number generation (1/sec)
4. Generates exactly one event per second
   - Steps: login → keep app open 60 seconds
   - Expect: ~60 new rows in `events` and UI list grows steadily.
5. Persist across relaunch
   - Steps: login → wait 10 seconds → quit app → reopen
   - Expect: latest events still present (loaded from SQLite).

## SQLite correctness
6. Insert + latest query
   - Expect: ordering by `timestamp DESC`.
7. Pending fetch + markSynced
   - Steps: disable internet → generate a few events → enable internet → wait for sync tick
   - Expect: pending decreases after sync; synced rows have `syncStatus=1`.

## Offline sync (5 min)
8. No internet at sync time
   - Expect: sync logs an error or skips; pending remains unchanged.
9. Internet restored
   - Expect: next sync uploads and pending becomes 0.

## LLM (optional, 1/min)
10. Ollama not running
   - Expect: app does not crash; LLM logs an error and retries next interval.
11. Ollama running
   - Steps: `ollama serve` + pull a model (e.g., `gemma3`) → login → wait 60 sec
   - Expect: `llm_responses` gets a row every interval; UI shows latest response.

## Push notifications (optional)
12. Token registration stored (if implemented)
   - Expect: token doc exists under `users/{userId}/deviceTokens/{token}`.
13. Batch upload triggers push (requires APNs + Cloud Function)
   - Expect: app receives notification; UI indicator updates.


## Local LLM

1. Launch app offline
   - Expect: model loads successfully

2. Generate text repeatedly
   - Expect: different outputs per run

3. Restart app
   - Expect: model loads once, no crash
