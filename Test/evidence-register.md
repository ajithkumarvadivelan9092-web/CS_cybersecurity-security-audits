# Evidence Register — All 8 Configuration Weaknesses

**Rating method used:** 1–3 Likelihood × Impact matrix defined in `Research/04_rating_method.md`.  
**Evidence chain format (per Project 1 Brief Section 6):** `Expected result → Actual result → Config line / Log entry / Observation → Conclusion → What this does NOT establish → Component-specific recommendation`.

> **Discipline check:** For every finding below, **"What this does NOT establish"** is written **before** recommendations, and log-unrelated findings are explicitly marked **"No log evidence"** rather than artificially tied to the `09:00–09:05` sequence.

---

## Summary Table

| ID | Finding | Affected Component | Log Link | L | I | Score | Rating | Fix Status |
|---|---|---|---|---|---|---|---|---|
| **F-01** | Authorisation enforced in UI only | Export endpoint (`can_export`) | **Direct** (`09:04`) | 3 | 3 | **9** | **Critical** | Remediated in mock (`local_mock_fixed.py`); Python retest **Not run** |
| **F-02** | Uploads accept all extensions | Upload handler (`accept_filename`) | **Filename clue** (`09:05`) | 2 | 3 | **6** | **High** | Remediated in mock (`local_mock_fixed.py`); Python retest **Not run** |
| **F-03** | Unlimited login attempts | Login endpoint (`allow_login_attempt`) | **Direct** (`09:00–09:03`) | 3 | 2 | **6** | **High** | Remediated in mock (`local_mock_fixed.py`); Python retest **Not run** |
| **F-04** | Weak/hardcoded default password | Auth config (`PASSWORD`) | **None** | 3 | 2 | **6** | **High** | Remediated in dummy config (`config_audit_check.ps1` **PASS**) |
| **F-05** | Unencrypted backup | Backup storage (`BACKUP_ENCRYPTED`) | **None** | 1 | 3 | **3** | **Medium** | Remediated in dummy config (`config_audit_check.ps1` **PASS**) |
| **F-06** | Debug mode on in production | Error handler / runtime (`DEBUG`) | **None** | 2 | 2 | **4** | **Medium** | Remediated in dummy config (`config_audit_check.ps1` **PASS**) |
| **F-07** | Cookie missing `Secure` flag | Session cookie config (`COOKIE_SECURE`) | **None** | 1 | 2 | **2** | **Low** | Remediated in dummy config (`config_audit_check.ps1` **PASS**) |
| **F-08** | Unversioned dependencies | Build manifest (`DEPENDENCIES_VERSIONED`) | **None** | 2 | 1 | **2** | **Low** | Remediated in dummy config (`config_audit_check.ps1` **PASS**) |

**Severity separation check:** 1 Critical · 3 High · 2 Medium · 2 Low.

---

## Detailed Evidence Entries

### F-01 — Authorisation Enforced in the Interface Only
- **Severity:** **Critical** — Likelihood `3 (High)` × Impact `3 (High)` = **9**
- **Affected component:** Export endpoint / `DemoApp.can_export(role)`
- **Expected result:** Only explicitly authorised roles (e.g., `admin`, `export_operator`) are permitted to execute `export_all`; `viewer` is denied server-side even if invoked directly.
- **Actual result:** `can_export('viewer')` returns `True` unconditionally in baseline code; UI hiding alone is relied upon.
- **Evidence (reproducible):**
  - Brief / config statement: `Brief/starter-brief.txt` — `"roles enforced only in UI"`
  - Code line: `Build/baseline/local_mock.py:4` — `def can_export(self, role): return True  # TODO enforce role`
  - Synthetic log: `Brief/synthetic-log.txt` — `09:04 export_all by viewer`
  - Static check: `Test/static_mock_inspection_output.txt` (`SC-01` confirms baseline stub; `SC-04` confirms allowlist in fixed copy)
  - Unit test status: `Build/test_desired_behaviour.py` (`test_viewer_export_denied_server_side`) — **Not run** (Python 3 not installed locally)
- **Conclusion:** Server-side access control is missing on the export function in the baseline model, creating a direct path to bulk registration data exposure by a low-privilege `viewer` role.
- **What this does NOT establish:** That data was actually exfiltrated outside the application, which human or script operated the `viewer` account, whether the account was compromised versus misused by an authorised insider, or whether a real deployed backend shares this bug.
- **Component-specific recommendation:** Enforce deny-by-default role-based access control (RBAC) server-side inside the export endpoint/handler (`ALLOWED_EXPORT_ROLES` allowlist), normalise role casing/type, return HTTP `403 Forbidden` on denial, and log denied attempts with user ID and request ID.

---

### F-02 — File Uploads Accept All Extensions
- **Severity:** **High** — Likelihood `2 (Medium)` × Impact `3 (High)` = **6**
- **Affected component:** File upload handler / `DemoApp.accept_filename(filename)`
- **Expected result:** Upload validation allows only an explicit list of benign registration file types (e.g., `.pdf`, `.png`, `.jpg`, `.jpeg`, `.csv`, `.txt`) and rejects executables, deceptive double extensions, and path traversal characters.
- **Actual result:** `accept_filename('invoice.exe')` returns `True` unconditionally in baseline code.
- **Evidence (reproducible):**
  - Brief / config statement: `Brief/starter-brief.txt` — `"uploads accept all extensions"`
  - Code line: `Build/baseline/local_mock.py:8` — `def accept_filename(self, filename): return True  # TODO safe allowlist`
  - Synthetic log clue: `Brief/synthetic-log.txt` — `09:05 upload invoice.exe`
  - Static check: `Test/static_mock_inspection_output.txt` (`SC-03` confirms baseline stub; `SC-06` and `SC-07` confirm allowlist & traversal checks in fixed copy)
  - Unit test status: `Build/test_desired_behaviour.py` (`test_exe_filename_rejected`, `test_double_extension_and_traversal_rejected`) — **Not run** (Python 3 not installed locally)
- **Conclusion:** The baseline upload check performs no extension filtering at all. The log line indicates an `.exe` filename was recorded as uploaded, making this a strong weakness to remediate even though execution risk is unverified locally.
- **What this does NOT establish:** That `invoice.exe` actually contained malware, that it was stored in a web-accessible or executable location, that it was ever executed or downloaded, or that it is linked to an external compromise (never execute `invoice.exe`). *(Note: PDF brief Section 2 emphasises UI-only roles and unlimited login attempts as the primary log-to-config links; `09:05` is recorded strictly as an unverified filename clue.)*
- **Component-specific recommendation:** Enforce a server-side extension allowlist on the upload handler, reject path separators/traversal/null bytes and dangerous double extensions, validate file content/magic bytes (beyond filename alone), rename files to random UUIDs, store uploads outside the web root with non-executable permissions, and cap file size.

---

### F-03 — No Limit on Login Attempts
- **Severity:** **High** — Likelihood `3 (High)` × Impact `2 (Medium)` = **6**
- **Affected component:** Authentication / login endpoint / `DemoApp.allow_login_attempt()`
- **Expected result:** Login attempts are bounded (e.g., max 5 consecutive failed attempts per account/IP window) before throttling, backoff, or temporary lockout is triggered.
- **Actual result:** `allow_login_attempt()` increments `self.attempts` and always returns `True`, even on attempt 6+.
- **Evidence (reproducible):**
  - Brief / config statement: `Brief/starter-brief.txt` — `"unlimited login attempts"`
  - Code lines: `Build/baseline/local_mock.py:5-7` — `self.attempts += 1; return True  # TODO bounded attempts in this simulation`
  - Synthetic log: `Brief/synthetic-log.txt` — `09:00 fail userA; 09:01 fail; 09:02 fail; 09:03 success`
  - Static check: `Test/static_mock_inspection_output.txt` (`SC-02` confirms baseline stub; `SC-05` confirms `MAX_LOGIN_ATTEMPTS = 5` in fixed copy)
  - Unit test status: `Build/test_desired_behaviour.py` (`test_first_five_attempts_allowed_sixth_denied`) — **Not run** (Python 3 not installed locally)
- **Conclusion:** Because there is no attempt limit or backoff, the login endpoint permits unlimited password guessing. The 3-failure-then-success sequence is directly related to this control gap.
- **What this does NOT establish:** That a brute-force or credential-stuffing attack occurred at `09:00–09:03`. Three failures followed by a success is equally consistent with a legitimate user mistyping or forgetting their password. It also does not prove the `09:03` success used a guessed password or came from an unauthorised party.
- **Component-specific recommendation:** Implement bounded consecutive failed-login throttling (e.g., max 5 attempts per account/IP window with progressive backoff and temporary lockout) on the login endpoint, reset counter only after verified authentication, emit structured alerts on high-volume failures, and avoid user-enumeration messages.

---

### F-04 — Weak / Hardcoded Default Password in Configuration
- **Severity:** **High** — Likelihood `3 (High)` × Impact `2 (Medium)` = **6**
- **Affected component:** Application authentication configuration (`PASSWORD` setting)
- **Expected result:** No hardcoded or weak default password exists in source or config files; credentials are injected from an environment variable or secret manager and stored only as strong salted hashes (e.g., Argon2id/bcrypt).
- **Actual result:** Fictional brief cites `password=demo123` (trivial dictionary credential). Starter `dummy-config.txt` line 2 stores a hardcoded `PASSWORD=` key with a safe placeholder (`length=27`, redacted in report output). *(Discrepancy explicitly noted: brief vs. starter dummy file differ so no real/reusable credential sits in the starter file.)*
- **Evidence (reproducible):**
  - Brief statement: `Brief/starter-brief.txt` — `"password=demo123"`
  - Config line: `Build/baseline/dummy-config.txt:2` — `PASSWORD=<redacted dummy placeholder, len=27>`
  - Automated check (baseline): `Test/config_audit_baseline_output.txt` — `F-04 | PASSWORD | FAIL | L2` (`ExitCode=1`)
  - Automated check (remediated): `Test/config_audit_remediated_output.txt` — `F-04 | PASSWORD_SOURCE | PASS | L4` (`ENV:APP_ADMIN_PASSWORD_HASH`, `ExitCode=0`)
- **Conclusion:** Storing a hardcoded/weak password in configuration creates an immediate credential-guessing and secret-leakage risk, compounded by F-03 (no login rate limit).
- **What this does NOT establish:** **No log evidence.** The 6-line log does not reveal what password `userA` typed, whether `demo123` belongs to `userA` or an admin account, whether this credential is active anywhere, or that any real secret exists in the starter files.
- **Component-specific recommendation:** Remove literal `PASSWORD` keys from configuration files and version control; supply secrets via environment variables or a secret manager (`PASSWORD_SOURCE=ENV:...`), hash user passwords with Argon2id or bcrypt, enforce minimum length/passphrase policy, and rotate any previously hardcoded default credentials.

---

### F-05 — Unencrypted Backup Configuration
- **Severity:** **Medium** — Likelihood `1 (Low)` × Impact `3 (High)` = **3**
- **Affected component:** Backup storage / export pipeline (`BACKUP_ENCRYPTED` setting)
- **Expected result:** Registration database backups are encrypted at rest with managed keys and access is restricted to least-privilege backup operators.
- **Actual result:** `BACKUP_ENCRYPTED=false` is configured.
- **Evidence (reproducible):**
  - Brief statement: `Brief/starter-brief.txt` — `"unencrypted backup"`
  - Config line: `Build/baseline/dummy-config.txt:4` — `BACKUP_ENCRYPTED=false`
  - Automated check (baseline): `Test/config_audit_baseline_output.txt` — `F-05 | BACKUP_ENCRYPTED | FAIL | L4`
  - Automated check (remediated): `Test/config_audit_remediated_output.txt` — `F-05 | BACKUP_ENCRYPTED | PASS | L8` (`BACKUP_ENCRYPTED=true`)
- **Conclusion:** Application-level backup encryption is disabled in the baseline config. If an attacker or unauthorised operator accesses backup storage, attendee records could be read offline without touching the web app.
- **What this does NOT establish:** **No log evidence.** No backup job, download, or bucket access appears in `Brief/synthetic-log.txt`. This finding also does not establish where backups reside, whether cloud/disk volume encryption is enabled separately, or that any backup was exposed. *(Impact scenario is **unverified** locally.)*
- **Component-specific recommendation:** Enable authenticated encryption at rest (e.g., AES-256-GCM / KMS-managed keys) in the backup pipeline, store encryption keys separately from backup archives, restrict bucket/folder IAM permissions to least privilege, and test encrypted restore procedures.

---

### F-06 — Debug Mode Enabled in Production
- **Severity:** **Medium** — Likelihood `2 (Medium)` × Impact `2 (Medium)` = **4**
- **Affected component:** Application runtime / error handler (`DEBUG` setting)
- **Expected result:** Production runtime disables debug mode (`DEBUG=false`) so users receive generic error responses while detailed diagnostics go strictly to internal protected logs.
- **Actual result:** `DEBUG=true` is configured.
- **Evidence (reproducible):**
  - Brief statement: `Brief/starter-brief.txt` — `"DEBUG=true"`
  - Config line: `Build/baseline/dummy-config.txt:1` — `DEBUG=true`
  - Automated check (baseline): `Test/config_audit_baseline_output.txt` — `F-06 | DEBUG | FAIL | L1`
  - Automated check (remediated): `Test/config_audit_remediated_output.txt` — `F-06 | DEBUG | PASS | L3` (`DEBUG=false`)
- **Conclusion:** Enabling debug mode in production creates a well-known risk of verbose error pages exposing stack traces, library versions, file paths, or configuration details that assist reconnaissance.
- **What this does NOT establish:** **No log evidence.** No error response or stack trace exists in `Brief/synthetic-log.txt`, and `local_mock.py` has no HTTP error handler — therefore, whether sensitive data or secrets would actually appear in an error response is **unverified**.
- **Component-specific recommendation:** Set `DEBUG=false` in production configuration, enforce a startup check rejecting `DEBUG=true` when `ENV=production`, return generic error pages with opaque correlation IDs to clients, and route full exception details only to protected server-side logs.

---

### F-07 — Session Cookie Missing `Secure` Flag
- **Severity:** **Low** — Likelihood `1 (Low)` × Impact `2 (Medium)` = **2**
- **Affected component:** HTTP session cookie configuration (`COOKIE_SECURE` setting)
- **Expected result:** Session cookies are issued with `Secure=true` (and companion `HttpOnly=true`, `SameSite=Lax/Strict`) so browsers never transmit them over cleartext HTTP.
- **Actual result:** `COOKIE_SECURE=false` is configured.
- **Evidence (reproducible):**
  - Brief statement: `Brief/starter-brief.txt` — `"cookie Secure=false"`
  - Config line: `Build/baseline/dummy-config.txt:3` — `COOKIE_SECURE=false`
  - Automated check (baseline): `Test/config_audit_baseline_output.txt` — `F-07 | COOKIE_SECURE | FAIL | L3`
  - Automated check (remediated): `Test/config_audit_remediated_output.txt` — `F-07 | COOKIE_SECURE | PASS | L5` (`COOKIE_SECURE=true`)
- **Conclusion:** Without the `Secure` attribute, a browser could transmit the session identifier over plain HTTP if a user visits an `http://` URL or encounters a downgrade attack. Rated Low because active network interception plus HTTP traffic is required (re-rate to Medium if HTTP-only hosting is confirmed).
- **What this does NOT establish:** **No log evidence.** The log records neither protocol (`HTTP` vs `HTTPS`), cookie headers, nor interception. It does not establish whether HSTS/HTTPS redirects run on a reverse proxy or whether `HttpOnly`/`SameSite` flags are configured.
- **Component-specific recommendation:** Set `COOKIE_SECURE=true`, `COOKIE_HTTPONLY=true`, and `COOKIE_SAMESITE=Lax` on the session middleware, enforce HTTPS-only transport with HTTP→HTTPS redirect, and send HSTS headers in production.

---

### F-08 — Unversioned Dependencies
- **Severity:** **Low** — Likelihood `2 (Medium)` × Impact `1 (Low)` = **2**
- **Affected component:** Build / dependency manifest (`DEPENDENCIES_VERSIONED` setting)
- **Expected result:** All third-party dependencies (if used) are pinned to exact versions in a committed manifest/lockfile with integrity hashes.
- **Actual result:** `DEPENDENCIES_VERSIONED=false` is configured; no lockfile is present in baseline.
- **Evidence (reproducible):**
  - Brief statement: `Brief/starter-brief.txt` — `"unversioned dependencies"`
  - Config line: `Build/baseline/dummy-config.txt:5` — `DEPENDENCIES_VERSIONED=false`
  - Automated check (baseline): `Test/config_audit_baseline_output.txt` — `F-08 | DEPENDENCIES_VERSIONED | FAIL | L5`
  - Automated check (remediated): `Test/config_audit_remediated_output.txt` — `F-08 | DEPENDENCIES_VERSIONED | PASS | L9` (`DEPENDENCIES_VERSIONED=true`; template `Build/remediated/requirements.txt` added)
- **Conclusion:** Leaving dependencies unversioned reduces build reproducibility and exposes future deployments to silent breaking changes or malicious upstream updates. Rated Low here because `local_mock.py` uses Python standard library only and no vulnerable package is observed.
- **What this does NOT establish:** **No log evidence.** The log shows no package error or vulnerability exploit. This finding does not establish that any installed dependency has a known CVE, is outdated, or is compromised.
- **Component-specific recommendation:** Pin exact dependency versions (and cryptographic hashes where supported) in `requirements.txt` / lockfile, document stdlib-only usage when no external packages exist, and run periodic offline review before upgrading versions.
