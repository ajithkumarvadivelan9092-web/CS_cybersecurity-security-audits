# Threat Model — Fictional Event-Registration Application

**Framework:** Actor-centred threat model paired with **STRIDE** categories.  
**Scope:** Strictly aligned to `Research/01_rules_of_engagement.md` and `Research/02_data_flow_diagram.md`.

> **Critical modelling check:** A threat model that lists only external attackers ignores the actor the synthetic log most strongly points toward — **a legitimate (insider or already-authenticated) account doing something it should not**. Both internal and external actors are explicitly included below.

---

## 1. Key Assets to Protect

| Asset ID | Asset | Security Goal (CIA) | Why It Matters |
|---|---|---|---|
| AST-1 | Attendee registration records (PII) | Confidentiality, Integrity | Unauthorised bulk export (`export_all`) or leaked backup exposes every registrant |
| AST-2 | User accounts & session tokens | Confidentiality, Authentication | Weak passwords, unlimited login attempts, or insecure cookies enable account misuse/takeover |
| AST-3 | Application server / file storage | Integrity, Availability | Unfiltered executable uploads (`invoice.exe`) risk malware hosting or execution if misconfigured |
| AST-4 | Audit log integrity & config secrets | Confidentiality, Non-repudiation | Debug output or exposed config/backups aid further attacks and hinder incident investigation |

---

## 2. Threat Actors (Internal + External)

| Actor | Type | What They Want | Access Starting Point | Weaknesses That Help Them | Log Relevance |
|---|---|---|---|---|---|
| **TA-1: Authenticated `viewer` (insider misuse or role mistake)** | **Internal / Legitimate account** | View or download bulk registration data beyond assigned permissions; test boundaries; or accidentally/intentionally upload disallowed files | Valid `viewer` session | **F-01** (UI-only role enforcement), **F-02** (unrestricted uploads) | **Strongest direct signal:** `09:04 export_all by viewer`; also consistent with `09:05 upload invoice.exe` |
| **TA-2: External unauthenticated attacker** | External | Gain access to a user account via password guessing; recon internal details; deliver malicious file once inside | Public login endpoint / error responses | **F-03** (unlimited login attempts), **F-04** (weak password `demo123`), **F-06** (`DEBUG=true`) | **Ambiguous clue only:** `09:00–09:03` (3 fails then success) is consistent with guessing *or* a typo |
| **TA-3: Network observer / on-path attacker** | External (network-adjacent) | Intercept a user's session cookie on cleartext HTTP to hijack an authenticated session | Same Wi-Fi / unencrypted network segment | **F-07** (`COOKIE_SECURE=false`) | **No log evidence** (no transport protocol or cookie data logged) |
| **TA-4: Storage / backup accessor** | Internal (ops/contractor) or external (misconfigured storage) | Read attendee records offline without touching the application auth layer | Backup bucket, disk, or archive file | **F-05** (`BACKUP_ENCRYPTED=false`) | **No log evidence** (no backup access events logged) |
| **TA-5: Supply-chain / dependency drift** | Indirect / External | Compromise a widely used unpinned library version pulled at build time | Package repository / rebuild process | **F-08** (`DEPENDENCIES_VERSIONED=false`) | **No log evidence** (no package or CVE events logged) |

*(Note on benign explanation: A **non-malicious legitimate user** who forgot their password or clicked a wrong file represents an ordinary operational scenario — always compare malicious actors against benign explanations before claiming an incident.)*

---

## 3. STRIDE Threat Matrix (Mapped to All 8 Weaknesses)

| Threat ID | STRIDE Category | Threat Scenario | Related Weakness | Actor(s) | Primary Boundary | Control Needed |
|---|---|---|---|---|---|---|
| T-01 | **Elevation of Privilege** & **Information Disclosure** | A `viewer` calls the export endpoint directly (bypassing hidden UI buttons) and retrieves all registration data | **F-01** UI-only role enforcement | TA-1, TA-2 (if inside) | TB-1 → TB-2 | Server-side RBAC check on export endpoint (deny-by-default) |
| T-02 | **Tampering** & **Elevation of Privilege** | An authenticated user uploads an executable/script file (`invoice.exe`) that could be served or executed on a misconfigured host | **F-02** Unrestricted upload extensions | TA-1, TA-2 | TB-1 → TB-2 | Server-side extension allowlist, MIME/magic-byte check, safe rename, non-executable storage |
| T-03 | **Spoofing** | Automated or manual repeated login requests guess passwords without lockout, backoff, or rate limiting | **F-03** Unlimited login attempts | TA-2 | TB-1 | Rate limiting / exponential backoff / bounded attempt counter + alert on spikes |
| T-04 | **Spoofing** | Default/weak credential (`demo123` in brief) allows instant login without special tooling | **F-04** Weak/hardcoded password | TA-2 | TB-1 / TB-4 | Secret stored outside code/config in env/vault, strong password policy + hashing |
| T-05 | **Information Disclosure** | Unencrypted backup archive is read offline by someone with storage access, exposing attendee records | **F-05** Unencrypted backup | TA-4 | TB-3 | Encrypt backups at rest (e.g., AES-256), restrict IAM access, rotate keys |
| T-06 | **Information Disclosure** | Unhandled exception returns verbose stack trace, paths, or config info while `DEBUG=true` | **F-06** Debug mode in production | TA-2 | TB-1 / TB-4 | Set `DEBUG=false` in production; generic user-facing errors + internal logging |
| T-07 | **Spoofing** / **Information Disclosure** | Session cookie sent over HTTP because `Secure` flag is missing, allowing interception on untrusted networks | **F-07** Cookie `Secure=false` | TA-3 | TB-1 | Set `Secure=true`, `HttpOnly=true`, `SameSite=Lax/Strict`, enforce HTTPS/HSTS |
| T-08 | **Tampering** (Supply Chain) | Rebuilds silently pull unverified/compromised package versions because dependencies are not pinned | **F-08** Unversioned dependencies | TA-5 | TB-4 | Pin exact versions in lockfile/manifest, verify hashes, review upgrades periodically |

---

## 4. What the Threat Model Explicitly Notes About the 6-Line Log

- **Log-linked configuration weaknesses (primary):**
  - **F-01** (`roles enforced only in UI`) ← directly linked to `09:04 export_all by viewer`.
  - **F-03** (`unlimited login attempts`) ← directly linked to `09:00–09:03` (3 failed logins then 1 success).
- **Secondary filename clue (execution unverified):**
  - **F-02** (`uploads accept all extensions`) ← `09:05 upload invoice.exe` suggests a disallowed extension reached the upload log, **not** that malware was present or executed.
- **Zero log evidence (must NOT be linked to the log sequence to make them sound urgent):**
  - **F-04** (password config), **F-05** (unencrypted backup), **F-06** (`DEBUG=true`), **F-07** (cookie `Secure=false`), **F-08** (unversioned dependencies).

---

## 5. Key Threat Model Assumptions

1. Because no web server code, database schema, or network diagram is supplied, network exposure (internet-facing vs. internal), HTTPS termination, and storage IAM controls are unknown and marked **unverified**.
2. `userA` and `viewer` are assumed to be distinct labels in the synthetic log — the 6-line log **does not** prove `userA` holds the `viewer` role (though it *may* imply the same session because timestamps are consecutive: `09:03` → `09:04` → `09:05`).
3. No real attack occurred; all threat scenarios describe plausible risks against the fictional application design.
