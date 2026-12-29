# Work Log, Assumptions, AI Disclosure & Reflection

**Project:** CareerSwami · Cybersecurity & Security Audits — Project 1  
**File Version:** `v1.0` | **Date:** `2026-12-29`

---

## 1. Work Log (Honest Summary)

| Date | Goal & Time Spent (Est.) | Deliverables Created / Updated | Blocker / Next Action |
|---|---|---|---|
| `2026-12-29` | Extract starter kit, preserve raw inputs, establish folder layout (~0.5 hr) | `Brief/raw_starter_kit/`, `Brief/synthetic-log.txt`, `Build/baseline/` | None — raw files kept untouched |
| `2026-12-29` | Write RoE first, data-flow sketch, threat model, 1–3 rating rubric, checklist (~2 hrs) | `Research/01..05_*.md` | None — explicitly excludes external & destructive testing |
| `2026-12-29` | Build remediated mock, desired-behaviour unit tests, local PS config checker & static inspector (~2 hrs) | `Build/remediated/*`, `Build/test_desired_behaviour.py`, `Build/config_audit_check.ps1`, `Build/verify_mock_logic.ps1` | Python 3 not installed in environment (`python.exe` is 0-byte Store stub) — logged honestly as `Not run` |
| `2026-12-29` | Execute real PowerShell checks, document evidence register, log analysis, residual risks, CSVs (~2 hrs) | `Test/*.txt`, `Test/*.md`, `Test/*.csv` | Pending: learner installs Python 3 and captures `unittest` outputs |
| `2026-12-29` | Build populated DOCX workbook, executive summary, optional remediation plan, HTML report, README (~2 hrs) | `Final/*`, `README.md` | Replace `YourName` alias and verify link sharing before submitting |

---

## 2. Assumptions & Decisions Log

| ID | Assumption or Decision | Reason / Evidence | How Checked |
|---|---|---|---|
| **A-01** | `starter-brief.txt` says `password=demo123` while `dummy-config.txt` says `PASSWORD=DEMO_ONLY_NOT_A_REAL_SECRET` | Both files read directly; starter kit safely replaced literal `demo123` with a placeholder | Discrepancy documented explicitly in `F-04` (`Test/evidence-register.md`) |
| **A-02** | DB, web UI, backup storage, and reverse-proxy HTTPS are **modelled from brief**, not present in `local_mock.py` | `local_mock.py` is an 8-line Python class with no network or database | Labelled "modelled from brief" in `Research/02_data_flow_diagram.md` & `Research/05_audit_checklist.md` |
| **A-03** | Used a **1–3 Likelihood × Impact rubric** (matching Starter Kit) while keeping PDF brief's Critical rating for `F-01` (`3×3=9`) | Ensures clear separation (`1 Critical · 3 High · 2 Medium · 2 Low`) instead of rating all 8 Critical | Cross-checked in `Research/04_rating_method.md` |
| **A-04** | Classified `F-02` (`09:05 upload invoice.exe`) as a secondary filename clue rather than proof of compromise | PDF brief highlights UI-only roles & unlimited logins; filename alone does not prove malware or execution | Separated clearly in `Test/log-analysis.md` & `Test/evidence-register.md` |
| **A-05** | Used `MAX_LOGIN_ATTEMPTS = 5` and benign extension allowlist `{.pdf,.png,.jpg,.jpeg,.csv,.txt}` in `local_mock_fixed.py` | Sensible educational defaults matching typical event-registration requirements | Verified statically (`SC-05`, `SC-06`, `SC-07`); Python runtime pending |
| **A-06** | Did NOT invent or simulate `python -m unittest` terminal output | Project integrity rule: never fabricate test runs or results | Marked `Not run` across `evidence-log.csv`, `worksheet-03.csv`, `reproduction-notes.md`, HTML report, and workbook |

---

## 3. Credits & AI Assistance Disclosure (Required by Brief Section 8)

- **Source materials reused (credited):**
  - CareerSwami Project 1 PDF Brief (*"Project 1 — Audit a registration app you built yourself, and only that"*)
  - CareerSwami Starter Kit (`CS_cybersecurity-security-audits_Starter_Kit.zip`: `dummy-config.txt`, `local_mock.py`, `test_observed_weaknesses.py`, `student-workbook.docx`, blank CSV templates, `README.md`, `starter-brief.txt`, `student-guide.html`)
  - Python 3 official documentation concept reference: https://docs.python.org/3/tutorial/ (standard library `unittest`, `os`, `frozenset`)
- **AI assistance disclosure:**
  - Google Antigravity (AI coding/writing assistant) assisted in structuring the folder layout, drafting Markdown documentation, CSV entries, the remediated Python mock (`local_mock_fixed.py`), the `unittest` suite (`test_desired_behaviour.py`), PowerShell verification scripts (`config_audit_check.ps1`, `verify_mock_logic.ps1`), the populated DOCX workbook copy, and the standalone HTML report.
  - **What was executed and checked in this environment:** PowerShell `config_audit_check.ps1` (baseline `ExitCode=1` / 5 FAIL; remediated `ExitCode=0` / 5 PASS), PowerShell `verify_mock_logic.ps1` (9/9 static pattern checks PASS), XML integrity & file presence checks.
  - **What the learner must personally check before submitting:**
    1. Read and take ownership of every claim, severity score, and "does not establish" line.
    2. Replace `YourName` placeholders in filenames/docs with your chosen name or alias.
    3. Install Python 3 locally and execute the 3 `unittest` commands in `Test/reproduction-notes.md`, save the real outputs/screenshots, and update `Not run` entries in `Test/evidence-log.csv` and `Test/worksheet-03.csv`.
    4. Spot-check reviewer link sharing ("Anyone with the link can view" — never publicly editable).

---

## 4. Final Reflection — One Strongest Limitation & One Next Step

- **Strongest limitation:** Because this is a self-contained simulation built around an 8-line Python stub and a 5-line dummy config — and because Python 3 was not installed in the build session — **no live HTTP/database behaviour was tested and the Python runtime unit tests remain `Not run`**. Static configuration checks and code inspection confirm written *intent* and text patterns, not live security posture.
- **One concrete next step:** Install Python 3 locally, run `Build/baseline/test_observed_weaknesses.py` and both targets (`MOCK_TARGET=baseline` and `MOCK_TARGET=remediated`) of `Build/test_desired_behaviour.py`, capture the real terminal output inside `Test/`, and update the final submission link to version `v2`.
