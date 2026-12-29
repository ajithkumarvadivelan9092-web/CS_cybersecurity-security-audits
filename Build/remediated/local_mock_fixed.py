# Harmless local teaching model — REMEDIATED copy.
# Fixes the three code-level weaknesses from Build/baseline/local_mock.py:
#   1. F-01: Server-side role allowlist (deny-by-default) on can_export()
#   2. F-03: Bounded login attempts (max 5) on allow_login_attempt()
#   3. F-02: Strict filename extension allowlist + path/double-ext checks on accept_filename()
# No network calls, no real files, no third-party dependencies (stdlib only).

import os


class DemoApp:
    ALLOWED_EXPORT_ROLES = frozenset({"admin", "export_operator"})
    MAX_LOGIN_ATTEMPTS = 5
    ALLOWED_EXTENSIONS = frozenset({".pdf", ".png", ".jpg", ".jpeg", ".csv", ".txt"})
    DANGEROUS_EXTENSIONS = frozenset({
        ".exe", ".bat", ".cmd", ".com", ".msi", ".ps1",
        ".sh", ".js", ".vbs", ".php", ".py", ".dll", ".scr",
    })

    def __init__(self, max_attempts=None):
        self.attempts = 0
        self.max_attempts = (
            self.MAX_LOGIN_ATTEMPTS if max_attempts is None else max_attempts
        )

    def can_export(self, role):
        """Enforce server-side role allowlist (deny-by-default)."""
        if not isinstance(role, str):
            return False
        normalised = role.strip().lower()
        return normalised in self.ALLOWED_EXPORT_ROLES

    def allow_login_attempt(self):
        """Allow up to max_attempts login attempts, then deny."""
        if self.attempts >= self.max_attempts:
            return False
        self.attempts += 1
        return True

    def reset_attempts(self):
        """Reset attempt counter (e.g. after verified successful login or cooldown)."""
        self.attempts = 0

    def accept_filename(self, filename):
        """Validate upload filename string using strict allowlist and safety checks."""
        if not isinstance(filename, str):
            return False
        candidate = filename.strip()
        if not candidate or "\x00" in candidate:
            return False
        # Reject directory traversal or path separators
        if "/" in candidate or "\\" in candidate or ".." in candidate:
            return False
        # Reject hidden dotfiles with no basename (e.g. ".pdf")
        base_name = os.path.basename(candidate)
        if base_name != candidate or base_name.startswith("."):
            return False
        parts = base_name.lower().split(".")
        if len(parts) < 2:
            return False
        final_ext = f".{parts[-1]}"
        if final_ext not in self.ALLOWED_EXTENSIONS:
            return False
        # Reject deceptive double extensions containing executable types (e.g. invoice.exe.pdf)
        for segment in parts[1:-1]:
            if f".{segment}" in self.DANGEROUS_EXTENSIONS:
                return False
        return True
