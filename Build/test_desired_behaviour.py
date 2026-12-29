"""Desired-behaviour unit tests for DemoApp (F-01, F-02, F-03).

Run against BASELINE (expected: FAIL — proves weaknesses exist):
    $env:MOCK_TARGET='baseline'; python -m unittest -v test_desired_behaviour.py

Run against REMEDIATED (expected: PASS — proves fixes behave as required):
    $env:MOCK_TARGET='remediated'; python -m unittest -v test_desired_behaviour.py

Default MOCK_TARGET is 'remediated'.
Uses Python standard library only. Never executes uploaded filenames or uses network.
"""

import os
import sys
import unittest

BASE_DIR = os.path.dirname(os.path.abspath(__file__))
TARGET = os.environ.get("MOCK_TARGET", "remediated").strip().lower()

if TARGET == "baseline":
    sys.path.insert(0, os.path.join(BASE_DIR, "baseline"))
    from local_mock import DemoApp  # type: ignore
elif TARGET == "remediated":
    sys.path.insert(0, os.path.join(BASE_DIR, "remediated"))
    from local_mock_fixed import DemoApp  # type: ignore
else:
    raise ValueError(f"Unsupported MOCK_TARGET={TARGET!r}; use 'baseline' or 'remediated'.")


class DesiredSecurityBehaviour(unittest.TestCase):
    # --- F-01: Server-side export authorisation ---
    def test_viewer_export_denied_server_side(self):
        self.assertFalse(DemoApp().can_export("viewer"))

    def test_uppercase_viewer_and_unknown_roles_denied(self):
        app = DemoApp()
        for role in ("VIEWER", "guest", "", None, "admin_fake"):
            self.assertFalse(app.can_export(role), f"Role {role!r} must be denied")

    def test_admin_export_allowed(self):
        self.assertTrue(DemoApp().can_export("admin"))

    # --- F-03: Bounded login attempts ---
    def test_first_five_attempts_allowed_sixth_denied(self):
        app = DemoApp()
        results = [app.allow_login_attempt() for _ in range(6)]
        self.assertEqual(results, [True, True, True, True, True, False])

    def test_subsequent_attempts_stay_denied(self):
        app = DemoApp()
        for _ in range(5):
            app.allow_login_attempt()
        self.assertFalse(app.allow_login_attempt())
        self.assertFalse(app.allow_login_attempt())

    # --- F-02: Strict upload filename allowlist ---
    def test_exe_filename_rejected(self):
        self.assertFalse(DemoApp().accept_filename("invoice.exe"))

    def test_double_extension_and_traversal_rejected(self):
        app = DemoApp()
        for name in (
            "invoice.pdf.exe",
            "invoice.exe.pdf",
            "../../invoice.pdf",
            "sub/invoice.pdf",
            ".pdf",
            "noextension",
            "",
        ):
            self.assertFalse(app.accept_filename(name), f"Filename {name!r} must be rejected")

    def test_safe_allowlisted_filename_accepted(self):
        app = DemoApp()
        for name in ("agenda.pdf", "badge.png", "attendees.csv", "notes.txt"):
            self.assertTrue(app.accept_filename(name), f"Filename {name!r} should be accepted")


if __name__ == "__main__":
    print(f"Running DesiredSecurityBehaviour against target: {TARGET}")
    unittest.main(verbosity=2)
