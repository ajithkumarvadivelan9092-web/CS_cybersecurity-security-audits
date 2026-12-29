# Remediation Summary & Residual-Risk Register (Checkpoint 05)

**Rule enforced:** A changed configuration line or edited Python file is **not** counted as fully verified behaviour until the matching runtime test executes and passes. Runtime Python retests are clearly labelled **`Not run`** until executed under Python 3.

---

## 1. Before / After Matrix (3 Code Examples + 5 Config Findings)

| Finding | Before (Baseline Evidence) | Change Made (Remediated Copy) | Repeated Check | Current Status | Residual Risk |
|---|---|---|---|---|---|
| **F-01** UI-only role enforcement | `local_mock.py:4` returns `True` for all roles; `09:04 export_all by viewer` | `local_mock_fixed.py`: `ALLOWED_EXPORT_ROLES = {"admin", "export_operator"}` deny-by-default check | `SC-04` static check **PASS**; `test_desired_behaviour.py` (Python) **Not run** | **Code fixed / runtime retest pending** | Does not implement real auth tokens, DB row-level permissions, or audit alert pipeline; verify in real framework |
| **F-02** Unrestricted upload extensions | `local_mock.py:8` returns `True` for `'invoice.exe'`; `09:05 upload invoice.exe` | `local_mock_fixed.py`: `ALLOWED_EXTENSIONS` allowlist + traversal, null-byte & dangerous double-ext rejection | `SC-06`/`SC-07` static checks **PASS**; `test_desired_behaviour.py` (Python) **Not run** | **Code fixed / runtime retest pending** | Extension check alone cannot detect disguised content (polyglot/spoofed extension); needs magic-byte inspection, UUID renaming, size cap, non-executable storage |
| **F-03** Unlimited login attempts | `local_mock.py:5-7` increments `attempts` and always returns `True`; `09:00–09:03` log | `local_mock_fixed.py`: `MAX_LOGIN_ATTEMPTS = 5` enforcement + `reset_attempts()` helper | `SC-05` static check **PASS**; `test_desired_behaviour.py` (Python) **Not run** | **Code fixed / runtime retest pending** | In-memory counter only — resets on restart, does not track per-IP/distributed credential stuffing, and needs cooldown/lockout policy to prevent DoS lockout of legitimate users |
| **F-04** Weak/hardcoded password | `dummy-config.txt:2` has hardcoded `PASSWORD=` key (`FAIL`, `ExitCode=1`); brief cites `demo123` | `dummy-config-remediated.txt:4`: replaced with `PASSWORD_SOURCE=ENV:APP_ADMIN_PASSWORD_HASH` | `config_audit_check.ps1` **PASS** (`ExitCode=0`) | **Config flag verified** (runtime env secret store N/A) | Must still verify real secret manager permissions, rotation cadence, MFA, and Argon2id/bcrypt password hashing in production |
| **F-05** Unencrypted backup | `dummy-config.txt:4` `BACKUP_ENCRYPTED=false` (`FAIL`) | `dummy-config-remediated.txt:8` `BACKUP_ENCRYPTED=true` | `config_audit_check.ps1` **PASS** (`ExitCode=0`) | **Config flag verified** (storage encryption unverified) | Changing a flag does not encrypt existing old backups or verify KMS key separation, IAM rules, or restore testing |
| **F-06** Debug mode in production | `dummy-config.txt:1` `DEBUG=true` (`FAIL`) | `dummy-config-remediated.txt:3` `DEBUG=false` | `config_audit_check.ps1` **PASS** (`ExitCode=0`) | **Config flag verified** (HTTP error page unverified) | Must test an actual unhandled error response in the real framework to confirm zero stack trace/path leakage |
| **F-07** Cookie missing `Secure` flag | `dummy-config.txt:3` `COOKIE_SECURE=false` (`FAIL`) | `dummy-config-remediated.txt:5-7` `COOKIE_SECURE=true`, `COOKIE_HTTPONLY=true`, `COOKIE_SAMESITE=Lax` | `config_audit_check.ps1` **PASS** (`ExitCode=0`) | **Config flag verified** (live HTTP headers unverified) | Requires HTTPS termination, HTTP→HTTPS redirect, and HSTS header verification in live/staging environment |
| **F-08** Unversioned dependencies | `dummy-config.txt:5` `DEPENDENCIES_VERSIONED=false` (`FAIL`) | `dummy-config-remediated.txt:9` `DEPENDENCIES_VERSIONED=true` + `Build/remediated/requirements.txt` template | `config_audit_check.ps1` **PASS** (`ExitCode=0`) | **Config flag verified** (no real packages to pin/scan) | Once external packages are added, real pinning with SHA-256 hashes and periodic vulnerability review are required |

---

## 2. Unverified Impact Scenarios (Carried Forward Explicitly)

1. **Data exfiltration (`F-01`):** Whether any real registration records were ever downloaded or copied.
2. **Malware execution (`F-02`):** Whether `invoice.exe` contained harmful code or could ever execute on the target host.
3. **Verbose error leakage (`F-06`):** Whether `DEBUG=true` leaks secrets, DB paths, or stack traces (no HTTP error route in mock).
4. **Backup exposure (`F-05`):** Whether any unencrypted archive exists or is accessible outside authorised storage admins.
5. **Session interception (`F-07`):** Whether traffic ever traverses unencrypted HTTP.
6. **Account compromise (`09:00–09:03`):** Whether the login sequence was benign user error or malicious guessing.

---

## 3. Acceptance Check Note

Changing a configuration flag (`dummy-config-remediated.txt`) proves **configuration intent only**, not runtime security behaviour. The three Python code fixes (`local_mock_fixed.py`) require running `Build/test_desired_behaviour.py` with Python 3 to promote status from **Code fixed / runtime retest pending** to **Retest PASS**.
