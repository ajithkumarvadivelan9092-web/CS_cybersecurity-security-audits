# Rules of Engagement (RoE)

**Document status:** Written and agreed **before** inspecting configuration files, mock code, or synthetic logs.  
**Engagement:** CareerSwami — Cybersecurity & Security Audits, Project 1 (Local Learning Simulation)  
**Target:** Fictional Event-Registration Application (`local_mock.py` and dummy configuration/log files created locally)  
**Version:** `v1.0`  
**Author / Auditor:** Learner (alias: `YourName` — replace before submitting)  
**Date:** `2026-12-29`

---

## 1. Purpose and Authorisation

This document defines the strict legal and operational boundary for this security audit simulation. In professional security work, acting outside written authorisation is unacceptable and potentially illegal. No technical check begins until this boundary is established.

**Authorisation statement:** Work is strictly limited to fictional files, configuration text, synthetic logs, and local mock Python code created or provided inside the learner's own local workspace (`project1/`). This is a self-contained educational simulation — **not** a live client engagement, **not** a penetration test, and **not** a real-world vulnerability assessment.

---

## 2. In Scope (Authorised Assets & Methods)

| Asset ID | Asset | Location | Authorised Methods |
|---|---|---|---|
| A-01 | Fictional starter brief & 6-line synthetic log | `Brief/starter-brief.txt`, `Brief/synthetic-log.txt` | Read-only review, timeline/alternative-hypothesis analysis |
| A-02 | Dummy configuration file (baseline & remediated copies) | `Brief/dummy-config.txt`, `Build/baseline/dummy-config.txt`, `Build/remediated/dummy-config-remediated.txt` | Manual line inspection and local static config check script (`config_audit_check.ps1`) |
| A-03 | Local teaching mock application (`DemoApp` — baseline & remediated) | `Build/baseline/local_mock.py`, `Build/remediated/local_mock_fixed.py` | Code review, harmless string-based unit tests (`unittest`) and local logic verification |
| A-04 | Audit documentation, worksheets, CSV registers, report | `Research/`, `Test/`, `Final/` | Editing, cross-checking, self-review |

All data used is synthetic and contains **zero** real personal data, real emails, real IP addresses, or live credentials.

---

## 3. Out of Scope (Explicitly Excluded)

> **EXPLICIT EXCLUSION:** **No third-party system is in scope, and no destructive testing will take place.**

The following are strictly **out of scope** under all circumstances:

- **Any third-party system, domain, IP address, API, or cloud account** (including university systems, public "practice" websites, GitHub repos you do not own, or a friend's project).
- **Any private network, corporate LAN, or shared server.**
- **Production or live web servers** — no web server is deployed publicly or probed.
- **External vulnerability scanners or exploitation frameworks** (e.g., Nmap, Burp Suite, SQLMap, Metasploit, Nikto) pointed at any target outside local files.
- **Real user accounts, real credentials, ID documents, or real customer records.**
- **Executing suspicious filenames** — `invoice.exe` is treated strictly as a harmless filename string in unit tests; no executable is created, downloaded, or run.

---

## 4. Prohibited Actions

The auditor **will NOT**:

1. Perform any network scanning, port scanning, fuzzing, or automated probing of any external or unowned host.
2. Perform any **destructive testing**, denial-of-service (DoS), data modification/deletion, or availability disruption — even against local non-project OS services.
3. Conduct phishing, pretexting, vishing, or any form of social engineering.
4. Attempt credential stuffing, password spraying, or brute-force attacks against any real login endpoint.
5. Disable host OS security controls (firewall, antivirus, Windows Defender, sandbox) to run tests.
6. Fabricate scanner output, test executions, screenshots, interviews, or evidence.
7. Overclaim findings (for example, reporting "account compromised" when the log only shows a pattern consistent with multiple explanations).

---

## 5. Stop Conditions & Escalation Contact

Stop immediately and escalate before continuing if any of the following occurs:

- Unexpected real personal data, live API keys, or real passwords appear inside any file.
- A command or script attempts to contact an external host or modify files outside `project1/`.
- A test behaves unexpectedly in a way that could affect system stability.
- Any ambiguity arises about whether an asset belongs to the authorised local scope.

| Role | Contact | Notes |
|---|---|---|
| Engagement Simulation Owner / Support | `support@careerswami.com` (WhatsApp `+91 7383138418`) | Per Project 1 brief, working days; include track name, expected vs. actual result, what was tried, and one specific question |
| Local System Owner / Auditor | Learner (`YourName`, alias) | Responsible for ensuring all scripts run strictly inside `project1/` |
| Mentor / Reviewer | Assigned cohort mentor (fictional role if self-paced) | Reviews submission evidence and feedback |

---

## 6. Data Handling & Honest Reporting Commitments

- Raw starter files are preserved untouched in `Brief/raw_starter_kit/` so any reviewer can compare original vs. working files.
- Presentation summaries and reports avoid displaying dummy passwords unnecessarily (the starter `dummy-config.txt` already replaces `demo123` with `DEMO_ONLY_NOT_A_REAL_SECRET`).
- Every test result clearly records one of: `Pass`, `Fail`, or `Not run` (a blank or not-run check is never labelled a pass).
- External references and AI assistance used during drafting are explicitly disclosed in `Final/WORK_LOG_AND_REFLECTION.md`.

---

## 7. Sign-Off (Simulation Record)

| Field | Entry |
|---|---|
| Scope acknowledged before inspection? | Yes — written prior to analysis |
| Third-party systems excluded? | Yes — explicitly excluded in Section 3 |
| Destructive testing prohibited? | Yes — explicitly prohibited in Sections 3 & 4 |
| Environment note | Local Windows machine, sandboxed folder `project1/`; Python interpreter not installed in this session (documented honestly in `Test/reproduction-notes.md`) |
