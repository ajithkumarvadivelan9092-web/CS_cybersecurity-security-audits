# Data-Flow Sketch — Fictional Event-Registration Application

**Purpose:** Map where registration data enters, moves, is processed, and rests — and mark the **trust boundaries** where security controls must be enforced.

> **Important scope note:** The starter kit provides a simplified Python teaching class (`DemoApp`) and a 5-line config file rather than a full web server or database. Where the diagram shows architectural components implied by the brief (browser UI, session cookie, registration database, backup storage, third-party dependencies), those components are labelled as **modelled from brief** (not directly implemented in `local_mock.py`).

---

## 1. Visual Data-Flow Diagram (Mermaid)

```mermaid
flowchart LR
    subgraph EXT["External / Untrusted Zone"]
        U["Attendee / Public User"]
        V["Viewer Account (Legitimate or Misused)"]
        A["Admin Account"]
        ATT["External Threat Actor"]
    end

    subgraph TB1["TB-1: Network & Browser-to-Server Boundary"]
        UI["Web Registration UI (Client-side role hiding only)"]
    end

    subgraph APP["Application Server Zone (Modelled from Brief + local_mock.py)"]
        AUTH["Auth & Login Handler (allow_login_attempt)"]
        REG["Registration Controller"]
        EXP["Export Endpoint (can_export / export_all)"]
        UPL["Upload Handler (accept_filename)"]
        ERR["Error Handler (DEBUG=true)"]
        CFG["Config & Env (dummy-config.txt)"]
        DEP["Dependencies (unversioned)"]
    end

    subgraph DATA["Data-at-Rest Zone (Modelled from Brief)"]
        DB[("Registration Database")]
        FS[("Uploaded Files Store")]
        LOG[("Audit / Auth Log (6-line synthetic log)")]
        BKP[("Backup Storage (BACKUP_ENCRYPTED=false)")]
    end

    U -->|"Credentials, PII (cookie Secure=false)"| UI
    V -->|"Direct request bypassing UI"| EXP
    V -->|"Filename upload (invoice.exe)"| UPL
    A -->|"Privileged export request"| EXP
    ATT -.->|"Repeated login guesses (no limit)"| AUTH

    UI -->|"HTTP/HTTPS + session cookie"| AUTH
    UI -->|"Registration form data"| REG
    UI -->|"Upload request"| UPL
    UI -->|"Export request"| EXP

    AUTH -->|"Reads PASSWORD config"| CFG
    AUTH -->|"Writes 09:00-09:03 events"| LOG
    REG -->|"Writes attendee records"| DB
    EXP -->|"Reads all registrations"| DB
    EXP -->|"Writes 09:04 export_all"| LOG
    UPL -->|"Stores file (no ext allowlist)"| FS
    UPL -->|"Writes 09:05 upload"| LOG
    DB -->|"Unencrypted copy"| BKP
    ERR -.->|"Verbose errors if DEBUG=true"| UI
    DEP -.->|"Runtime libs (drift/CVE risk)"| APP
```

---

## 2. Plain-Text ASCII Data-Flow Sketch (Portable Fallback)

```text
  [Attendee / Viewer / Admin / Threat Actor]
                      |
                      |  (1) Credentials, session cookie (Secure=false),
                      |      registration form data, file upload, export_all
                      v
  === TB-1: Client <-> Server (Untrusted to Trusted) ===
                      |
         +------------+------------+-------------+
         |            |            |             |
         v            v            v             v
   [Login/Auth] [Reg Form]  [Export API]  [Upload Handler]
   no rate lim  UI hides    role checked   all extensions
   (F-03, F-04) admin btns  in UI ONLY     accepted (F-02)
                            (F-01)               |
         |            |            |             |
         +------------+-----+------+             |
                            |                    |
   === TB-2: App Logic <-> Data Stores ===       |
         |                  |                    v
         v                  v             [Upload File Store]
   [Auth/App Log]    [Registration DB]    (unverified storage)
   6-line synthetic         |
   log (09:00-09:05)        | (unencrypted export)
                            v
   === TB-3: DB <-> Backup Storage ===
                     [Backup Store]
                     BACKUP_ENCRYPTED=false (F-05)

   Cross-cutting (TB-4: App Runtime <-> Config / Build):
   - dummy-config.txt: DEBUG=true (F-06), PASSWORD (F-04), COOKIE_SECURE=false (F-07)
   - Build manifest: DEPENDENCIES_VERSIONED=false (F-08)
```

---

## 3. Data Lifecycle Summary (Enters, Moves, Rests)

| Stage | Data Type | Component | Weakness Touchpoint | Modelled vs. Implemented |
|---|---|---|---|---|
| **Enters** | Username & password | Login endpoint | F-03 (no login limit), F-04 (weak/default password) | `allow_login_attempt()` implemented in mock; password in config |
| **Enters** | Uploaded attachment filename | Upload handler | F-02 (all extensions accepted) | `accept_filename()` implemented in mock (string only) |
| **Enters** | Attendee registration fields | Registration form | F-06 (`DEBUG=true` on malformed input errors) | Modelled from brief |
| **Moves** | Session token in cookie | Browser ↔ server | F-07 (`COOKIE_SECURE=false`) | Flag in `dummy-config.txt` |
| **Moves** | Bulk export payload (`export_all`) | Export endpoint → client | F-01 (UI-only role enforcement) | `can_export()` implemented in mock |
| **Moves** | Error messages / stack traces | Error handler → client | F-06 (`DEBUG=true`) | Flag in `dummy-config.txt` |
| **Rests** | Registration records | Registration database | F-01 (unauthorised read path) | Modelled from brief |
| **Rests** | Backup archives | Backup storage | F-05 (`BACKUP_ENCRYPTED=false`) | Flag in `dummy-config.txt` |
| **Rests** | Uploaded files | File storage | F-02 (unsafe file types stored) | Modelled from brief |
| **Rests** | Event / auth audit trail | Log store | Synthetic 6-line log (`09:00`–`09:05`) | Raw text in `Brief/synthetic-log.txt` |
| **Cross-cutting** | Third-party packages | Build/runtime | F-08 (`DEPENDENCIES_VERSIONED=false`) | Flag in `dummy-config.txt` |

---

## 4. Trust Boundaries

1. **TB-1 — Client / Browser to Server API:** Anything arriving from a client (role claim, hidden button bypass, filename, cookie, password) is untrusted and must be validated **server-side**.
2. **TB-2 — Application Logic to Internal Data Stores:** Least-privilege access must gate reads/exports from the registration DB, uploads to file storage, and tamper-evident writes to logs.
3. **TB-3 — Primary Database to Backup Storage:** Moving data to backup archives creates a second copy outside application access controls; backups require encryption at rest and independent access controls.
4. **TB-4 — Config & Build Pipeline to Runtime:** Production configuration (`DEBUG`, `COOKIE_SECURE`, secret management) and dependency pinning control the security baseline of every request handled inside the app.
