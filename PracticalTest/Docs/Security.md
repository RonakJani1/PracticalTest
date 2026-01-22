# Security & Privacy Review

This app generates user-associated events locally and can sync them to Firestore.
Optional LLM runs locally via Ollama.

## Risks & mitigations

### 1) Local data exposure (SQLite on disk)
- Risk: SQLite file can be read if the macOS account is compromised.
- Mitigation: store passwords as salted hashes; consider DB encryption (SQLCipher) if sensitive.

### 2) Local-only authentication
- Risk: identity is local and not server-verified.
- Mitigation: document scope; if expanded, use Firebase Auth and UID-based Firestore rules.

### 3) Firestore rules misconfiguration
- Risk: permissive rules can expose all users’ data.
- Mitigation: strict per-user rules (with Auth), validate doc shape, separate dev/prod.

### 4) Untrusted push payload
- Risk: remote payload can be spoofed/malformed.
- Mitigation: treat as refresh hint; validate keys; re-fetch actual state.

### 5) LLM prompt leakage / model behavior
- Risk: prompts may include sensitive data; output can be unexpected.
- Mitigation: keep prompts numeric-only; allow disabling LLM; avoid logging sensitive prompts.


## Local LLM Security

- Model inference runs fully offline
- No prompts or outputs leave the device
- No API keys or network access required
- Suitable for privacy-sensitive data
