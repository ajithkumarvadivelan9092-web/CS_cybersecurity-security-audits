# Audit Checklist — Examined vs. Deliberately Not Examined

**Purpose:** Record transparently what **was** checked, how it was checked, and what was **deliberately skipped** (and why). In a real audit, undisclosed gaps mislead stakeholders; documented exclusions build trust.

---

## 1. Examined (In-Scope Items)

| Check ID | Item Examined | Method Used | Status | Reference |
|---|---|---|---|---|
| CHK-01 | Project rules, scope boundaries & synthetic brief | Manual document review | Completed | `Brief/starter-brief.txt`, `Research/01_rules_of_engagement.md` |
| CHK-02 | Server-side export authorisation (`can_export`) | Code review of `local_mock.py` + `test_observed_weaknesses.py` / `test_desired_behaviour.py` + PowerShell logic check | Code & config inspected; **Python CLI Not run** (see Note 1) | `Build/baseline/local_mock.py`, `Test/evidence-register.md` (F-01) |
| CHK-03 | Login attempt throttling (`allow_login_attempt`) | Code review of `local_mock.py` + desired-behaviour unit test + PowerShell logic check | Code & config inspected; **Python CLI Not run** (see Note 1) | `Build/baseline/local_mock.py`, `Test/evidence-register.md` (F-03) |
| CHK-04 | Upload filename extension allowlist (`accept_filename`) | Code review of `local_mock.py` + desired-behaviour unit test + PowerShell logic check | Code & config inspected; **Python CLI Not run** (see Note 1) | `Build/baseline/local_mock.py`, `Test/evidence-register.md` (F-02) |
| CHK-05 | Production debug flag (`DEBUG=true`) | Direct file inspection + automated local static check (`config_audit_check.ps1`) | Completed (verified in config file only) | `Brief/dummy-config.txt`, `Test/config_audit_baseline_output.txt` (F-06) |
| CHK-06 | Hardcoded/weak password config (`demo123` brief vs. dummy placeholder) | Direct file inspection + automated local static check (`config_audit_check.ps1`) | Completed (discrepancy noted) | `Brief/starter-brief.txt`, `Brief/dummy-config.txt` (F-04) |
| CHK-07 | Session cookie `Secure` flag (`COOKIE_SECURE=false`) | Direct file inspection + automated local static check (`config_audit_check.ps1`) | Completed (verified in config file only) | `Brief/dummy-config.txt`, `Test/config_audit_baseline_output.txt` (F-07) |
| CHK-08 | Backup encryption setting (`BACKUP_ENCRYPTED=false`) | Direct file inspection + automated local static check (`config_audit_check.ps1`) | Completed (verified in config file only) | `Brief/dummy-config.txt`, `Test/config_audit_baseline_output.txt` (F-05) |
| CHK-09 | Dependency versioning (`DEPENDENCIES_VERSIONED=false`) | Direct file inspection + automated local static check (`config_audit_check.ps1`) | Completed (verified in config file only) | `Brief/dummy-config.txt`, `Test/config_audit_baseline_output.txt` (F-08) |
| CHK-10 | 6-line synthetic authentication/activity log (`09:00`–`09:05`) | Manual timeline correlation & alternative-hypothesis analysis | Completed | `Brief/synthetic-log.txt`, `Test/log-analysis.md` |
| CHK-11 | Remediated mock code & config (`local_mock_fixed.py`, `dummy-config-remediated.txt`) | Code review + re-run of `config_audit_check.ps1` + PowerShell logic harness | Config & PowerShell checks completed; **Python CLI Not run** (see Note 1) | `Build/remediated/`, `Test/config_audit_remediated_output.txt` |

> **Note 1 (Environment Honesty):** Python 3 is **not installed** in the execution environment used to build this package (`python.exe` and `python3.exe` resolve to 0-byte Windows Store aliases). Therefore, `python -m unittest -v` tests are transparently recorded as **`Not run` in this environment** — ready for the learner to execute after installing Python 3. A dependency-free PowerShell logic & config checker **was** executed directly with real captured logs.

---

## 2. Deliberately NOT Examined (and Why)

| Area Not Examined | Reason Excluded | Risk / Limitation Created |
|---|---|---|
| Live HTTP requests, TLS/HSTS headers, `HttpOnly`/`SameSite` flags | No web server is provided or authorised; simulation uses `local_mock.py` (no network stack) | F-07 (`COOKIE_SECURE`) cannot verify proxy-level HTTPS enforcement or companion cookie flags |
| Verbose error HTTP response / stack trace capture | No web framework or error route exists in `local_mock.py` | F-06 (`DEBUG=true`) impact remains **unverified** (only config flag observed) |
| Executing or inspecting real `invoice.exe` binary | Prohibited by Rules of Engagement — never download, create, or execute `.exe` payloads | F-02 (`accept_filename`) checks filename string validation only, not content scanning or execution |
| Backup storage permissions, cloud buckets, or encryption keys | No backup files or storage infrastructure exist in scope | F-05 (`BACKUP_ENCRYPTED=false`) cannot verify whether volume/disk encryption compensates |
| Third-party package CVE / SCA scan | `local_mock.py` uses Python standard library only; no external `requirements.txt` or lockfile exists | F-08 (`DEPENDENCIES_VERSIONED=false`) has no real dependency tree to scan |
| Real brute-force / load testing | Prohibited destructive/automated testing; unnecessary against a local 1-line counter method | F-03 checks logic threshold only (not concurrency, distributed IPs, or timing side channels) |
| Password hashing algorithm (bcrypt/Argon2) or entropy in production DB | No database or user-registration handler is supplied in the mock | F-04 only evaluates the brief/config plain-text setting |
| External systems, third-party APIs, phishing, social engineering | Explicitly forbidden by Project 1 Brief and `01_rules_of_engagement.md` | None — strictly out of scope |
| Log tampering, SIEM alerting, timezone/clock sync | Only 6 static synthetic lines exist; no logging daemon or user-ID mapping | Cannot correlate IP addresses, user agents, or whether `userA` equals `viewer` |
| Penetration testing / automated dynamic scanners (Burp, Nmap, OWASP ZAP) | Not required by brief and prohibited against anything not built locally | No scanner findings exist; **none are invented** |
