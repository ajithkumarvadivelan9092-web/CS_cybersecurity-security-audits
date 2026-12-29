import unittest
from local_mock import DemoApp
class ObservedWeaknesses(unittest.TestCase):
    def test_viewer_export_currently_allowed(self):
        self.assertTrue(DemoApp().can_export('viewer'))
    def test_sixth_attempt_currently_allowed(self):
        app = DemoApp()
        self.assertTrue(all(app.allow_login_attempt() for _ in range(6)))
    def test_exe_filename_currently_accepted(self):
        self.assertTrue(DemoApp().accept_filename('invoice.exe'))
if __name__ == '__main__': unittest.main()
