# Severity Rating Method (1–3 Likelihood × Impact Matrix)

**Purpose:** State a clear, repeatable rating method **before** assigning severities so any developer, manager, or reviewer can independently re-apply it and understand why findings differ in priority.

> **Why this matters:** Rating by instinct produces "eight criticals," which gives teams zero prioritisation value. Every finding below is scored with explicit rationale — **not** treated as a mathematically precise measurement of risk.

---

## 1. Scale Definitions (1–3 Integer Scale)

### Likelihood (How easily can the weakness be triggered in a realistic deployment?)

| Score | Label | Criteria |
|---|---|---|
| **3** | **High** | Triggerable directly with normal client/browser requests or trivial guessing; no special tooling, rare conditions, or prior internal access required. |
| **2** | **Medium** | Requires specific preconditions (e.g., an authenticated session, triggering an application error, or a future dependency rebuild), though still practically achievable without advanced tooling. |
| **1** | **Low** | Requires uncommon preconditions such as network interception (on-path/MITM + HTTP downgrade) or prior access to private backup storage/media. |

### Impact (What is the worst realistic harm if the weakness *were* exploited?)

| Score | Label | Criteria |
|---|---|---|
| **3** | **High** | Bulk disclosure of all registration records, potential code execution / malware distribution, or major systemic compromise. |
| **2** | **Medium** | Compromise of a single account/session, or disclosure of internal technical details (stack traces, paths, versions) that assist reconnaissance. |
| **1** | **Low** | Maintenance, drift, or supply-chain hygiene weakness with no confirmed vulnerable component or direct data/session exposure. |

---

## 2. Severity Matrix (`Score = Likelihood × Impact`)

> **Interpretation caveat:** Multiplication (`L × I`) is a **simple prioritisation rubric**, not a precise statistical probability calculation. Two scores of `6` can have very different remediation urgency depending on exposure context and compounding risk (explained individually in `Test/evidence-register.md`).

| Likelihood \ Impact | 1 — Low | 2 — Medium | 3 — High |
|---|---|---|---|
| **3 — High** | `3` (**Medium**) | `6` (**High**) | `9` (**Critical**) |
| **2 — Medium** | `2` (**Low**) | `4` (**Medium**) | `6` (**High**) |
| **1 — Low** | `1` (**Low**) | `2` (**Low**) | `3` (**Medium**) |

| Score Band | Severity Rating | Typical Action Priority |
|---|---|---|
| **9** | **Critical** | Immediate fix (Priority 1) — direct, high-impact exposure |
| **6** | **High** | Prompt fix (Priority 2) — clear path to account takeover or unsafe file handling |
| **3–4** | **Medium** | Scheduled fix (Priority 3) — defence-in-depth, backup/error exposure |
| **1–2** | **Low** | Hygiene / hardening backlog (Priority 4) — conditional or unconfirmed risk |

---

## 3. Alignment With the Project Brief Worked Example

The PDF brief Section 3 gives one worked example:
- **Finding:** Authorisation enforced in the interface only
- **Likelihood:** High (`3`) — requires only a direct request, no special tooling
- **Impact:** High (`3`) — full registration data disclosure
- **Rating:** **Critical** (`3 × 3 = 9`) — matches this matrix exactly.

---

## 4. Applied Summary Across All 8 Findings (Check for Separation)

| ID | Weakness | L | I | Score | Rating | Primary Basis / Separation Note |
|---|---|---|---|---|---|---|
| **F-01** | Authorisation enforced in UI only | 3 (High) | 3 (High) | **9** | **Critical** | Direct request → bulk registration disclosure (also corroborated by `09:04` log) |
| **F-02** | Uploads accept all extensions | 2 (Medium) | 3 (High) | **6** | **High** | Needs upload path; potential malware/exec impact (**unverified locally**) |
| **F-03** | Unlimited login attempts | 3 (High) | 2 (Medium) | **6** | **High** | Easy repeated guessing; enables takeover paired with weak passwords |
| **F-04** | Weak/default password (`demo123` in brief) | 3 (High) | 2 (Medium) | **6** | **High** | Trivial credential; single-account impact (privilege level unknown) |
| **F-05** | Unencrypted backup | 1 (Low) | 3 (High) | **3** | **Medium** | Requires prior backup-storage access; full record exposure if accessed |
| **F-06** | Debug mode on in production (`DEBUG=true`) | 2 (Medium) | 2 (Medium) | **4** | **Medium** | Error-triggered; reconnaissance/disclosure (**error output unverified**) |
| **F-07** | Cookie missing `Secure` flag | 1 (Low) | 2 (Medium) | **2** | **Low** | Needs on-path HTTP interception; would rise to Medium if HTTP-only confirmed |
| **F-08** | Unversioned dependencies | 2 (Medium) | 1 (Low) | **2** | **Low** | Drift risk over time; no vulnerable third-party package present in mock |

**Distribution check:** **1 Critical · 3 High · 2 Medium · 2 Low.**  
Every band is represented and defended — proving the method separates real risk instead of flattening everything to Critical.

---

## 5. Escalation / Re-Rating Triggers

Re-rate a finding immediately if new evidence shows:
- **F-04** (`PASSWORD`) belongs to an **admin** account → Impact rises `2 → 3` (Score `9`, **Critical**).
- **F-05** (backup) is confirmed stored in a **publicly readable** bucket → Likelihood rises `1 → 3` (Score `9`, **Critical**).
- **F-06** (`DEBUG=true`) is proven to leak **secrets/DB credentials** in error responses → Impact rises `2 → 3` (Score `6`, **High**).
- **F-07** (`COOKIE_SECURE=false`) operates on an **HTTP-only site with no HSTS** → Likelihood rises `1 → 2` (Score `4`, **Medium**).
