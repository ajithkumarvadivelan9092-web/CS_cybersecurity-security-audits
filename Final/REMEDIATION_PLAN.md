# Prioritised Remediation Plan (Optional Stretch)

> **Label: OPTIONAL STRETCH** — Added after completing all core Project 1 deliverables (brief Section 8 allows a prioritised remediation plan with effort estimates as a clearly labelled stretch). Effort estimates assume a small web registration application team (~1 developer + 1 reviewer) and are planning ranges, **not** quotes.

---

## Priority Roadmap

| Priority | Finding(s) | Concrete Engineering Action (Component-Specific) | Owner Role (Alias) | Estimated Effort | Dependencies | Verification / Acceptance Check |
|---|---|---|---|---|---|---|
| **P1 — Immediate (Day 1–2)** | **F-01** UI-only authorisation (Critical, 9) | Move role checks server-side on export endpoint (`/export_all`) with deny-by-default allowlist (`admin`, `export_operator`), HTTP `403` on denial, and structured audit logging of denials | Backend Engineer | 4–8 hrs | Confirmed role matrix from product owner | `test_viewer_export_denied_server_side` passes; direct API request as `viewer` returns `403` |
| **P2 — Prompt (Week 1)** | **F-03** Unlimited login attempts (High, 6) | Add bounded failed-login throttling (max 5 attempts / window) + exponential backoff + alert on spikes on login endpoint; reset counter only on verified success | Backend Engineer | 4–8 hrs | Shared store (Redis/DB) if multi-instance | 6th consecutive failed attempt denied; valid user can recover cleanly after cooldown |
| **P2 — Prompt (Week 1)** | **F-04** Weak/hardcoded password config (High, 6) | Remove literal `PASSWORD` from config/VCS; inject via env/secret manager; migrate user password storage to Argon2id/bcrypt; rotate any default credentials; plan MFA for privileged roles | DevOps / Backend | 3–6 hrs | Secret store provisioned | `config_audit_check.ps1` passes (`PASSWORD_SOURCE=ENV:...`); zero plain-text secrets in repo |
| **P2 — Prompt (Week 1–2)** | **F-02** Unrestricted upload extensions (High, 6) | Enforce server-side allowlist + reject traversal/null bytes/double-ext on upload handler; check magic bytes/MIME; rename to random UUID; cap file size; store outside web root with non-executable permissions | Backend / Infra | 6–12 hrs | Approved list of registration file types | `invoice.exe`, `invoice.pdf.exe`, and `../../invoice.pdf` rejected; harmless `.pdf` accepted & stored safely |
| **P3 — Scheduled (Week 2)** | **F-06** `DEBUG=true` in production (Medium, 4) | Set `DEBUG=false` in prod config; add startup assertion blocking `DEBUG=true` when `ENV=production`; return generic client error pages with opaque request ID | Backend / DevOps | 2–4 hrs | Internal error log sink configured | Forced 500 error in staging shows generic message (no stack trace, file path, or env value) |
| **P3 — Scheduled (Week 2–3)** | **F-05** Unencrypted backup (Medium, 3) | Enable AES-256/KMS encryption at rest in backup job; separate key management from archive bucket; enforce least-privilege IAM; verify encrypted restore drill; decide retention/re-encryption for old backups | Infra / Ops | 4–8 hrs | KMS key & IAM policy review | Unauthorised role denied bucket read; test restore succeeds using authorised KMS key |
| **P4 — Hardening (Week 3–4)** | **F-07** Cookie `Secure=false` (Low, 2) | Set `Secure=true`, `HttpOnly=true`, `SameSite=Lax` on session cookie config; enforce HTTPS-only redirect + HSTS header on reverse proxy | Backend / Infra | 1–3 hrs | TLS certificate active on staging/prod | Response `Set-Cookie` header includes `Secure; HttpOnly; SameSite=Lax`; HTTP redirects to HTTPS |
| **P4 — Hardening (Week 3–4)** | **F-08** Unversioned dependencies (Low, 2) | Commit pinned manifest/lockfile with SHA-256 hashes (where external packages exist); document stdlib-only usage otherwise; schedule quarterly dependency update review | Dev / Build | 1–3 hrs | Package inventory confirmed | Clean rebuild resolves identical versions; review cadence documented |

**Total estimated effort (indicative):** ~25–52 engineering hours across 4 weeks (excluding live penetration testing or external compliance audit).

---

## Companion Stretch Deliverable Also Included

- **`Build/config_audit_check.ps1`** — A local, dependency-free static checker that automatically detects all 5 config-line findings (`F-04`–`F-08`), redacts any literal password value, and returns exit code `1` on failures or `0` when all pass. Verified outputs saved in `Test/config_audit_baseline_output.txt` and `Test/config_audit_remediated_output.txt`.
