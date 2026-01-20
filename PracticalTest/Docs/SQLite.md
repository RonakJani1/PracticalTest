# SQLite

## Storage location
The DB file is created under **Application Support** in your sandbox container.

- Folder name: `appFolder` (default: `FoundingApp`)
- File name: `filename` (default: `founding_app.sqlite`)

On sandboxed macOS apps you’ll typically see:
`~/Library/Containers/<bundleId>/Data/Library/Application Support/FoundingApp/founding_app.sqlite`

Tip: print the resolved path once on launch:
```swift
let base = try FileManager.default.url(
  for: .applicationSupportDirectory,
  in: .userDomainMask,
  appropriateFor: nil,
  create: true
)
print("SQLite DB Path:", base.appendingPathComponent("FoundingApp/founding_app.sqlite").path)
```

## Pragmas
- `PRAGMA journal_mode=WAL;`
- `PRAGMA foreign_keys=ON;`
- `PRAGMA synchronous=NORMAL;`
- `PRAGMA temp_store=MEMORY;`

## Tables (current schema)

### users
| column | type | notes |
|---|---|---|
| id | TEXT (PK) | user id |
| email | TEXT UNIQUE | normalized lowercase |
| saltBase64 | TEXT | used for password hashing |
| createdAt | DOUBLE | unix timestamp |

### events
| column | type | notes |
|---|---|---|
| id | TEXT (PK) | UUID |
| userId | TEXT (FK) | references users(id) |
| value | INTEGER | random number |
| timestamp | DOUBLE | unix timestamp |
| syncStatus | INTEGER | 0 pending, 1 synced |

Indexes:
- `idx_events_user_ts (userId, timestamp DESC)`
- `idx_events_user_status (userId, syncStatus)`

### llm_responses
| column | type | notes |
|---|---|---|
| id | TEXT (PK) | UUID |
| userId | TEXT (FK) | references users(id) |
| prompt | TEXT | prompt sent to model |
| responseText | TEXT | model output |
| createdAt | DOUBLE | unix timestamp |

Index:
- `idx_llm_user_ts (userId, createdAt DESC)`

## Concurrency
All DB operations run through `actor SQLiteStore`, so concurrent generator/sync/LLM cannot corrupt the DB.
