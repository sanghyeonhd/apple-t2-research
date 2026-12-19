import hashlib
from importlib.util import find_spec
import json
from pathlib import Path
import tempfile
import unittest
from unittest.mock import patch

from checkm9 import logs
from checkm9.integrity import check_file
from checkm9.report import envelope, write_bundle


class IntegrityTests(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.root = Path(tmp.name)
        self.path = self.root / "sample.bin"
        self.path.write_bytes(b"abc")
        self.digest = "ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad"

    def test_hash_is_not_a_verification(self):
        result = check_file(self.path)
        self.assertEqual(result["sha256"], self.digest)
        self.assertEqual(result["checksum"], "not_checked")
        self.assertEqual(result["signature"], "not_checked")

    def test_compare_expected_digest(self):
        self.assertEqual(check_file(self.path, expected=self.digest.upper())["checksum"], "match")
        self.assertEqual(check_file(self.path, expected="0"*64)["checksum"], "mismatch")
        for value in ("xyz", "1"*63, "z"*64, "1"*65):
            with self.subTest(value=value), self.assertRaises(ValueError):
                check_file(self.path, expected=value)

    def test_stream_large_files(self):
        data = b"\0\xff" * 600000
        self.path.write_bytes(data)
        self.assertEqual(check_file(self.path)["sha256"], hashlib.sha256(data).hexdigest())

    def test_missing_pair_or_bad_path(self):
        for args in ({"signature":self.path}, {"public_key":self.path}):
            with self.assertRaises(ValueError):
                check_file(self.path, **args)
        for path in (self.root, self.root / "missing.txt"):
            with self.assertRaises(ValueError):
                check_file(path)

    @unittest.skipUnless(find_spec("cryptography") and find_spec("nacl"), "Requires signatures")
    def test_detached_verification_and_hash_are_independent(self):
        from cryptography.hazmat.primitives.asymmetric.ed25519 import Ed25519PrivateKey
        from cryptography.hazmat.primitives.serialization import Encoding, PublicFormat
        key = Ed25519PrivateKey.generate()
        pem, sig = self.root / "pub.pem", self.root / "sample.sig"
        pem.write_bytes(key.public_key().public_bytes(Encoding.PEM, PublicFormat.SubjectPublicKeyInfo))
        sig.write_bytes(key.sign(self.path.read_bytes()))
        args = {"public_key":pem, "signature":sig}
        result = check_file(self.path, expected="0"*64, **args)
        self.assertEqual((result["checksum"], result["signature"]), ("mismatch", "match"))
        self.path.write_bytes(b"updated")
        self.assertEqual(check_file(self.path, **args)["signature"], "mismatch")
        with patch("checkm9.integrity.MAX_SIGNED", 3), self.assertRaises(ValueError):
            check_file(self.path, **args)
        for size in (0, 63, 65):
            sig.write_bytes(bytes(size))
            with self.subTest(size=size), self.assertRaises(ValueError):
                check_file(self.path, **args)

    def test_export_only_preserves_computed_digest(self):
        fixture = Path(__file__).resolve().parents[1] / "examples/synthetic-recovery.ndjson"
        found = logs.collect(files=[fixture])
        found["origin"] = "예시 로그"
        found["events"][0]["message"] = "Restore " + "b"*64
        data = envelope(logs=found, integrity=check_file(self.path, expected=self.digest))
        root = write_bundle(data, self.root / "report")
        for ext in ("html", "md", "json"):
            text = (root / ("report."+ext)).read_text()
            self.assertIn(self.digest, text)
            self.assertIn("예시 로그", text)
            for raw in ("b"*64, "sample-secret", "sample@example.invalid", "sample.bin"):
                self.assertNotIn(raw, text)
        self.assertEqual(json.loads(text)["integrity"]["checksum"], "match")
