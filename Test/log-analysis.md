# Synthetic Log Analysis — Clues vs. Proof

**Source file (preserved untouched):** `Brief/synthetic-log.txt`  
**Important reminder:** All six lines are entirely fictional and synthetic. **A pattern consistent with a compromise is NOT proof that a compromise occurred.**

---

## 1. Raw Log Timeline

| Time | Raw Log Entry | Category | Config Weakness Relevance | Signal Strength |
|---|---|---|---|---|
| `09:00` | `fail userA` | Authentication failure | **F-03** (unlimited login attempts) | Weak on its own |
| `09:01` | `fail` | Authentication failure (account field omitted in log) | **F-03** (unlimited login attempts) | Weak (note missing username!) |
| `09:02` | `fail` | Authentication failure (account field omitted in log) | **F-03** (unlimited login attempts) | Weak (note missing username!) |
| `09:03` | `success` | Authentication success (account field omitted in log) | **F-03** (unlimited login attempts) | Ambiguous |
| `09:04` | `export_all by viewer` | Privileged bulk export | **F-01** (UI-only role enforcement) | **Strongest signal in log** |
| `09:05` | `upload invoice.exe` | Executable filename upload | **F-02** (unrestricted upload extensions — filename clue) | Moderate / unverified execution |

---

## 2. Competing Explanations (Never Pick Only the Most Dramatic One)

### Sequence A: `09:00–09:03` (3 failures → 1 success)
| Explanation | Consistent With Log? | What Would Confirm or Rule It Out |
|---|---|---|
| **Benign:** `userA` mistyped or forgot their password three times before remembering it (or pasting from a password manager) | **Yes** — 3 attempts in 3 minutes (1/min) is very typical human pacing | Source IP/device matches `userA`'s normal history; MFA passed; normal subsequent actions |
| **Malicious:** Low-volume manual password guessing / credential stuffing against `userA` | **Yes** — absence of rate limiting (F-03) would allow continued attempts | Unfamiliar source IP/geolocation, abnormal user-agent, or failures across many usernames |
| **Mixed / Missing context:** The `09:01–09:03` lines omit usernames, so they might not even belong to `userA` | **Yes** — log format lacks session ID, user ID, and source IP | Structured log showing user ID, session token hash, and client IP per line |

### Event B: `09:04 export_all by viewer`
| Explanation | Consistent With Log? | What Would Confirm or Rule It Out |
|---|---|---|
| **Unauthorised access / misuse by legitimate `viewer`:** Insider or curious user called the export endpoint directly, exploiting UI-only role enforcement (F-01) | **Yes** — matches actor **TA-1** in threat model | Request path, HTTP `200`, byte count transferred, user's normal session |
| **Account compromise:** Whoever succeeded at `09:03` was an external actor who then used the `viewer` session to export data | **Possible, NOT proven** — log does not prove `userA` has role `viewer` or that `09:03` was unauthorised | Correlation of session ID between `09:03` and `09:04` + anomalous IP |
| **Role misconfiguration / policy gap:** A legitimate staff member needed an export and was mistakenly left on a `viewer` label while the endpoint never blocked it | **Yes** — common real-world finding | Change ticket / IAM audit / user confirmation |

### Event C: `09:05 upload invoice.exe`
| Explanation | Consistent With Log? | What Would Confirm or Rule It Out |
|---|---|---|
| **Benign mistake:** User selected the wrong file from Downloads (or renamed/spoofed test file) | **Yes** — harmless mistake happens frequently if extension filtering is missing (F-02) | Safe metadata inspection in sandboxed quarantine (never execute!) |
| **Malicious staging / payload attempt:** Actor tried to upload an executable to host malware or trigger execution | **Consistent, NOT proven** — filename alone does not prove file content or execution | Hash check in offline sandbox (outside this scope), storage permissions, web-access logs |

---

## 3. What This Log **Does** vs. **Does Not** Establish

| Established (Supported by the Synthetic Text) | NOT Established (Would Be Overclaiming) |
|---|---|
| Three `fail` events, one `success`, one `export_all by viewer`, and one `upload invoice.exe` occurred between `09:00` and `09:05` (1-minute spacing) | That **"the account was compromised"** |
| An account labelled `viewer` is recorded performing `export_all` — inconsistent with least-privilege viewer expectations | That registration data was actually downloaded/exfiltrated outside the server (no HTTP status or byte count is logged) |
| A filename ending in `.exe` (`invoice.exe`) appears in an `upload` log line | That `invoice.exe` is malware, was stored safely/unsafely, or was executed |
| The log format itself is incomplete (missing IP, session ID, HTTP status, byte count, and username on lines 2–4) | That `userA` is the same account as `viewer`, or that lines 1–6 share one session |
| Two config gaps (**F-01**, **F-03**) map directly to the logged behaviours (plus **F-02** as a filename clue) | Anything whatsoever about **F-04** (`password=demo123`), **F-05** (unencrypted backup), **F-06** (`DEBUG=true`), **F-07** (`COOKIE_SECURE=false`), or **F-08** (unversioned dependencies) |

---

## 4. Safe Investigation Next Steps (If This Were a Real System)

1. Preserve original raw logs read-only (hash/copy) before analysis.
2. Enrich logging schema to record timestamp with timezone (UTC), `user_id`, `role`, `session_id_hash`, `source_ip`, `endpoint`, `http_status`, and `bytes_sent` (never log passwords or session tokens!).
3. Confirm server-side access controls on `export_all` (**F-01**) and extension filtering on upload (**F-02**) *before* assuming malicious intent.
4. Check `invoice.exe` only as a quarantine/metadata item if it existed in a real incident — **never execute it**.
