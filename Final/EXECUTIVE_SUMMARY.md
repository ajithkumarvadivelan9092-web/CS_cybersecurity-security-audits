# Executive Summary — Fictional Event-Registration App Security Audit

**Engagement:** CareerSwami · Cybersecurity & Security Audits — Project 1 (Local Learning Simulation)  
**Author / Auditor:** `YourName` (alias — replace prior to submission)  
**Date:** `2026-12-29` | **Version:** `v1.0`

> **Bottom line:** This audit reviewed only locally created fictional configuration files, a 6-line synthetic event log, and a simplified Python teaching mock (`DemoApp`). **No third-party system was touched, no real user data or credentials exist, and no destructive testing occurred.** All eight configuration weaknesses were rated using a stated 1–3 Likelihood × Impact matrix (**1 Critical · 3 High · 2 Medium · 2 Low**). Crucially, the synthetic log shows a pattern *consistent with* misuse or compromise — it does **not** prove an account was compromised or that data left the system.

---

## 1. Severity Snapshot (Not Eight Criticals)

| Rating | Count | Findings |
|---|---|---|
| **Critical** (`L×I = 9`) | **1** | **F-01** Authorisation enforced in UI only (export endpoint) |
| **High** (`L×I = 6`) | **3** | **F-02** Unrestricted upload extensions · **F-03** Unlimited login attempts · **F-04** Weak/hardcoded password config *(redacted; no secret shown)* |
| **Medium** (`L×I = 3–4`) | **2** | **F-06** Debug mode enabled (`DEBUG=true`) · **F-05** Unencrypted backup (`BACKUP_ENCRYPTED=false`) |
| **Low** (`L×I = 2`) | **2** | **F-07** Cookie missing `Secure` flag · **F-08** Unversioned dependencies |

---

## 2. What Matters Most — Judgement Over Noise

1. **Strongest immediate risk (`F-01`, Critical):** A low-privilege `viewer` account can invoke bulk registration export (`export_all`) directly because role checks exist only in the interface. Fix: enforce deny-by-default RBAC server-side on the export endpoint.
2. **Clues vs. proof (`09:00–09:05` synthetic log):**
   - Three failed logins followed by success (`09:00–09:03`) is consistent with *both* a forgotten password and low-volume guessing — **not** proof of brute-force compromise.
   - `09:04 export_all by viewer` is the **strongest signal** (correlating with `F-01`), highlighting why insider/legitimate-account misuse belongs in the threat model.
   - `09:05 upload invoice.exe` is an unverified filename clue correlating with `F-02`; the file was **never executed**.
   - Five findings (`F-04` through `F-08`) have **zero evidence in the 6-line log** and are not linked to it.
3. **No dummy passwords exposed:** Per Checkpoint 06 hygiene, literal password values are omitted/redacted from all executive-facing outputs.

---

## 3. Remediation & Verification Status

| Area | Status | Evidence |
|---|---|---|
| 5 configuration-level findings (`F-04`–`F-08`) | Remediated in `Build/remediated/dummy-config-remediated.txt`; **config audit PASS** (`FAIL=5 → FAIL=0`) | `Test/config_audit_baseline_output.txt`, `Test/config_audit_remediated_output.txt` |
| 3 code-level weaknesses (`F-01`–`F-03`) | Remediated in `Build/remediated/local_mock_fixed.py`; **static code inspection 9/9 PASS**; **Python runtime retests `Not run`** (Python 3 absent locally) | `Test/static_mock_inspection_output.txt`, `Test/reproduction-notes.md` |

---

## 4. Key Limitations & Next Step

- This is a **simulation** using synthetic inputs, not a live web app test. Six impact scenarios (data exfiltration, malware execution, verbose error leakage, backup access, HTTP cookie interception, and real compromise) remain **explicitly unverified**.
- **Immediate next step:** Install Python 3 locally and execute the three documented `unittest` commands in `Test/reproduction-notes.md` to promote `F-01`, `F-02`, and `F-03` from *code fixed / runtime retest pending* to *runtime retest PASS*.
