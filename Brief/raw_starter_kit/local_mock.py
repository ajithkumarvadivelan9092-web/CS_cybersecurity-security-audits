# Harmless local teaching model. Intentionally weak. No network or real files.
class DemoApp:
    def __init__(self): self.attempts = 0
    def can_export(self, role): return True  # TODO enforce role
    def allow_login_attempt(self):
        self.attempts += 1
        return True  # TODO bounded attempts in this simulation
    def accept_filename(self, filename): return True  # TODO safe allowlist
