"""Exercise the actual desktop command handlers with temporary local inputs."""
from importlib.util import find_spec
import json
from pathlib import Path
import sys
import tempfile
import threading
import unittest
from unittest.mock import patch

if sys.platform != "darwin" or not all(find_spec(pkg) for pkg in ("WebKit", "nacl", "cryptography")):
    raise unittest.SkipTest("Requires the macOS desktop and signatures extras")

from cryptography.hazmat.primitives.asymmetric.ed25519 import Ed25519PrivateKey
from cryptography.hazmat.primitives.serialization import Encoding, PublicFormat
from macos.Checkm9 import Desktop, SAMPLE


class DesktopFlow(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.root = Path(tmp.name)
        self.app = Desktop.alloc().init()
        self.app.files, self.app.parts = {}, {}
        self.app.busy = False
        self.app.cancel = threading.Event()
        self.messages = []
        self.app.send = lambda **values: self.messages.append(values)
        callback = patch("macos.Checkm9.AppHelper.callAfter", side_effect=lambda fn, arg: fn(arg))
        callback.start()
        self.addCleanup(callback.stop)

    def perform(self, action, paths=None, **options):
        self.app.handle({"action":action, **options}, paths)
        if hasattr(self.app, "worker"):
            self.app.worker.join(5)
        self.assertFalse(self.app.busy)
        self.assertNotIn("error", self.messages[-1])

    def test_verify_export_and_invalidate(self):
        key = Ed25519PrivateKey.generate()
        files = {
            "data": b"abc",
            "public_key": key.public_key().public_bytes(Encoding.PEM, PublicFormat.SubjectPublicKeyInfo),
            "signature": key.sign(b"abc"),
        }
        for field, content in files.items():
            path = self.root / field
            path.write_bytes(content)
            self.perform("pick", [path], field=field)
        self.perform("sample")
        self.perform("check", expected="ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad")
        self.perform("export", [self.root])
        folder = self.app.saved
        self.assertEqual({p.name for p in folder.iterdir()}, {"report.html", "report.md", "report.json"})
        report = json.loads((folder / "report.json").read_text())
        self.assertEqual(report["integrity"]["signature"], "match")
        self.assertEqual(report["integrity"]["checksum"], "match")
        self.assertEqual(report["logs"]["matched_events"], 5)
        self.assertNotIn(str(self.root), json.dumps(report))
        self.perform("clear", field="public_key")
        self.perform("export", [self.root])
        self.assertNotEqual(folder, self.app.saved)
        self.assertNotIn("integrity", json.loads((self.app.saved / "report.json").read_text()))

    def test_import_replaces_sample_and_preserves_origin(self):
        self.perform("sample")
        self.assertIn("합성", self.app.parts["logs"]["origin"])
        log = self.root / "추가 기록.txt"
        log.write_text("Restore failed error=4013", encoding="utf-8")
        self.perform("import", [SAMPLE, log])
        result = self.app.parts["logs"]
        self.assertEqual(result["matched_events"], 6)
        self.assertEqual(result["severities"]["error"], 2)
        self.assertEqual(result["origin"], "가져온 파일 2개")
