# CareerSwami · Cybersecurity & Security Audits — Project 1

**Title:** *Audit a registration app you built yourself, and only that*  
**Package Version:** `v1.0` (`CS_cybersecurity-security-audits_YourName_v1`)  
**Scope Notice:** Strictly local fictional learning simulation. **No third-party systems, real credentials, network scanning, destructive tests, or executable payloads.**

> **Before submitting:** Replace `YourName` in `Final/` filenames and inside documents with your chosen name or alias, and set your shared link to **Anyone with the link can view** (never publicly editable).

---

## Start Here — What to Open First

1. **`Final/CS_cybersecurity-security-audits_YourName_v1_Report.html`** — Complete visual, offline, printable audit report (open in any browser; `Ctrl+P` → Save as PDF).
2. **`Final/EXECUTIVE_SUMMARY.md`** — Concise 1-page summary (zero secrets/passwords shown).
3. **`Research/01_rules_of_engagement.md`** — Written **before** any inspection, explicitly excluding third-party and destructive testing.
4. **`Test/evidence-register.md`** & **`Test/log-analysis.md`** — All 8 findings (`1 Critical · 3 High · 2 Medium · 2 Low`) with `"does NOT establish"` written before recommendations, plus clues-vs-proof log analysis.
5. **`Final/CS_cybersecurity-security-audits_YourName_v1_Workbook.docx`** — Populated editable copy of the Student Workbook.

---

## Folder Map

| Folder | Contents | Notes |
|---|---|---|
| `Brief/` | `starter-brief.txt`, `dummy-config.txt`, `synthetic-log.txt`, and `raw_starter_kit/` | Untouched raw copies preserved read-only |
| `Research/` | `01_rules_of_engagement.md`, `02_data_flow_diagram.md`, `03_threat_model.md`, `04_rating_method.md`, `05_audit_checklist.md` | Checkpoints 01 & 02 |
| `Build/` | `baseline/` (raw mock + tests), `remediated/` (fixed mock, safe config, `requirements.txt`), `test_desired_behaviour.py`, `config_audit_check.ps1` *(optional stretch)*, `verify_mock_logic.ps1` | Local code & static checkers (no network/external packages) |
| `Test/` | `evidence-register.md`, `log-analysis.md`, `reproduction-notes.md`, `residual-risk-register.md`, `config_audit_*_output.txt`, `static_mock_inspection_output.txt`, `worksheet-01.csv`–`06.csv`, `evidence-log.csv`, `file-index.csv` | Checkpoints 03–06 + real captured outputs |
| `Final/` | `CS_cybersecurity-security-audits_YourName_v1_Report.html`, `EXECUTIVE_SUMMARY.md`, `REMEDIATION_PLAN.md` *(optional stretch)*, `WORK_LOG_AND_REFLECTION.md`, `CS_cybersecurity-security-audits_YourName_v1_Workbook.docx` | Ready-to-share submission pack |

---

## Tools, Versions & Honest Execution Status

- **OS:** Windows (PowerShell `5.1.26100.9711`)
- **Python 3:** **Not installed** in the build environment (`python.exe` / `python3.exe` are 0-byte Windows Store aliases).
  - **Executed & verified locally:**
    - `Build/config_audit_check.ps1` on baseline config → `PASS=0 | FAIL=5 | WARN=0` (`ExitCode=1`) — saved in `Test/config_audit_baseline_output.txt`
    - `Build/config_audit_check.ps1` on remediated config → `PASS=5 | FAIL=0 | WARN=0` (`ExitCode=0`) — saved in `Test/config_audit_remediated_output.txt`
    - `Build/verify_mock_logic.ps1` static inspection → `PASS=9 | FAIL=0` (`ExitCode=0`) — saved in `Test/static_mock_inspection_output.txt`
  - **Status `Not run` (awaiting Python 3 installation):**
    - `Build/baseline/test_observed_weaknesses.py`
    - `Build/test_desired_behaviour.py` (`MOCK_TARGET=baseline` and `MOCK_TARGET=remediated`)

---

## Exact Setup, Run, Reset & Test Commands

### 1. Run Local Static Config Checker (Works Immediately on Windows PowerShell)
```powershell
# Baseline (expected: FAIL=5, ExitCode=1)
powershell -NoProfile -ExecutionPolicy Bypass -File Build\config_audit_check.ps1 -ConfigPath Build\baseline\dummy-config.txt

# Remediated (expected: PASS=5, ExitCode=0)
powershell -NoProfile -ExecutionPolicy Bypass -File Build\config_audit_check.ps1 -ConfigPath Build\remediated\dummy-config-remediated.txt

# Static code pattern check (expected: PASS=9, ExitCode=0)
powershell -NoProfile -ExecutionPolicy Bypass -File Build\verify_mock_logic.ps1
```

### 2. Run Python Unit Tests (Once Python 3 Is Installed)
```powershell
# Step A — Baseline observed-weakness tests (expected: 3 tests OK)
cd Build\baseline
python -m unittest -v test_observed_weaknesses.py

# Step B — Desired-behaviour tests against weak baseline (expected: FAILED)
cd ..
$env:MOCK_TARGET='baseline'
python -m unittest -v test_desired_behaviour.py

# Step C — Desired-behaviour tests against remediated copy (expected: 8 tests OK)
$env:MOCK_TARGET='remediated'
python -m unittest -v test_desired_behaviour.py

# Reset env var
Remove-Item Env:MOCK_TARGET -ErrorAction SilentlyContinue
```

---

## Final Handover & Submission Checklist

- [x] Rules of engagement written first, explicitly excluding third-party & destructive testing
- [x] Data-flow diagram & threat model (includes legitimate `viewer` insider actor `TA-1`)
- [x] Stated 1–3 Likelihood × Impact matrix separating findings (`1 Critical · 3 High · 2 Medium · 2 Low`)
- [x] Every finding carries Evidence, Affected Component, Rating, `"Does NOT establish"`, and Component-specific Fix
- [x] Log clues separated from proof (`F-01`/`F-03` linked, `F-02` filename clue, `F-04`–`F-08` no log evidence)
- [x] Raw starter files preserved untouched in `Brief/raw_starter_kit/`
- [x] All CSV worksheets (`01`–`06`), `evidence-log.csv`, and `file-index.csv` completed honestly
- [x] Optional stretch clearly labelled (`Build/config_audit_check.ps1`, `Final/REMEDIATION_PLAN.md`)
- [x] Zero real secrets; dummy password redacted in reports
- [x] Sources, credits, environment limits, and AI assistance disclosed in `Final/WORK_LOG_AND_REFLECTION.md`
- [ ] **Learner action before submitting:** Replace `YourName`, install Python 3 & run the 3 `unittest` commands to update `Not run` entries, verify link is set to *Anyone with the link can view*.
