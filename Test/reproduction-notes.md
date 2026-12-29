# Reproduction Notes & Environment Honesty Record

**Date:** `2026-12-29`  
**Operating System:** Windows (PowerShell `5.1.26100.9711`)  
**Workspace:** `c:\Users\Ajithkumar v\Downloads\project1`  
**Python 3 status:** **Not installed** in this environment (`python.exe` and `python3.exe` in `WindowsApps` are 0-byte Microsoft Store alias stubs).

> **Integrity commitment:** No Python test output is fabricated or simulated as executed. Every Python unit test command below is marked **`Not run`** until executed on a machine with Python 3 installed. The PowerShell static config & code checks **were** genuinely executed and their exact outputs are saved in `Test/`.

---

## 1. Checks Actually Executed in This Session (Real Captured Output)

### A. Baseline Configuration Static Audit (`config_audit_check.ps1`)
- **Command run:**
  ```powershell
  powershell -NoProfile -ExecutionPolicy Bypass -File Build\config_audit_check.ps1 -ConfigPath Build\baseline\dummy-config.txt
  ```
- **Observed exit code:** `1` (expected — failures detected)
- **Observed summary:** `PASS=0 | FAIL=5 | WARN=0`
- **Detections:** `F-06` (`DEBUG=true`, L1), `F-04` (`PASSWORD` hardcoded, redacted length=27, L2), `F-07` (`COOKIE_SECURE=false`, L3), `F-05` (`BACKUP_ENCRYPTED=false`, L4), `F-08` (`DEPENDENCIES_VERSIONED=false`, L5)
- **Captured evidence:** `Test/config_audit_baseline_output.txt`

### B. Remediated Configuration Static Audit (`config_audit_check.ps1`)
- **Command run:**
  ```powershell
  powershell -NoProfile -ExecutionPolicy Bypass -File Build\config_audit_check.ps1 -ConfigPath Build\remediated\dummy-config-remediated.txt
  ```
- **Observed exit code:** `0` (expected — all checks pass)
- **Observed summary:** `PASS=5 | FAIL=0 | WARN=0`
- **Captured evidence:** `Test/config_audit_remediated_output.txt`

### C. Static Code Inspection of Python Mocks (`verify_mock_logic.ps1`)
- **Command run:**
  ```powershell
  powershell -NoProfile -ExecutionPolicy Bypass -File Build\verify_mock_logic.ps1
  ```
- **Observed exit code:** `0`
- **Observed summary:** `PASS=9 | FAIL=0` (`SC-01`–`SC-03` confirm baseline weak stubs; `SC-04`–`SC-07` confirm remediated controls; `SC-08`–`SC-09` confirm test method counts: 3 baseline, 8 desired-behaviour)
- **Captured evidence:** `Test/static_mock_inspection_output.txt`
- **Important limit:** Static text inspection confirms control code is present; it does **not** prove runtime execution or catch subtle Python syntax/logic bugs.

---

## 2. Python Unit Test Steps (Ready to Run Once Python 3 Is Installed)

Status in this environment: **`Not run` (Python 3 unavailable locally)**. Run these three commands in order after installing Python 3 (save terminal screenshots or redirect stdout to `Test/`):

### Step 1 — Reproduce the 3 baseline weaknesses (Starter Kit test)
```powershell
cd Build\baseline
python -m unittest -v test_observed_weaknesses.py
```
- **Expected result:** `3 tests run — OK` (passes because starter assertions assert the *current weak behaviour*: viewer export allowed, 6th login allowed, `invoice.exe` accepted).

### Step 2 — Prove desired-behaviour tests FAIL against baseline (Red step)
```powershell
cd Build
$env:MOCK_TARGET='baseline'
python -m unittest -v test_desired_behaviour.py
```
- **Expected result:** `FAILED` (specifically `test_viewer_export_denied_server_side`, `test_uppercase_viewer_and_unknown_roles_denied`, `test_first_five_attempts_allowed_sixth_denied`, `test_subsequent_attempts_stay_denied`, `test_exe_filename_rejected`, and `test_double_extension_and_traversal_rejected` fail while `test_admin_export_allowed` and `test_safe_allowlisted_filename_accepted` pass).

### Step 3 — Prove desired-behaviour tests PASS against remediated mock (Green step)
```powershell
cd Build
$env:MOCK_TARGET='remediated'
python -m unittest -v test_desired_behaviour.py
```
- **Expected result:** `8 tests run — OK`.

### Reset Step
```powershell
Remove-Item Env:MOCK_TARGET -ErrorAction SilentlyContinue
```
Baseline files in `Build/baseline/` and `Brief/raw_starter_kit/` are never modified by any test.

---

## 3. Safe Non-Execution Checks

- **`invoice.exe`:** Never created, downloaded, or executed. Passed only as a plain string `'invoice.exe'` to `accept_filename()`.
- **No network/scanner calls:** Zero HTTP requests, DNS lookups, or external scans performed.
