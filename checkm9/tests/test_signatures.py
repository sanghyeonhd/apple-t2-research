import unittest
from importlib.util import find_spec
from unittest.mock import Mock, patch

if find_spec("cryptography") is None or find_spec("nacl") is None:
    raise unittest.SkipTest("Install checkm9[signatures] to run signature tests")

from cryptography.hazmat.primitives.asymmetric import ec
from cryptography.hazmat.primitives.asymmetric.ed25519 import (
    Ed25519PrivateKey,
    Ed25519PublicKey,
)
from cryptography.hazmat.primitives.serialization import Encoding, PublicFormat

from checkm9.signatures import Ed25519Verifier


def public_pem(key):
    return key.public_bytes(Encoding.PEM, PublicFormat.SubjectPublicKeyInfo)


class SignatureTests(unittest.TestCase):
    data = b"SYNTHETIC checkm9 sample\x00\xff\r\n"

    @classmethod
    def setUpClass(cls):
        key = Ed25519PrivateKey.generate()
        cls.signature = key.sign(cls.data)
        cls.public_key = key.public_key()
        cls.pem = public_pem(cls.public_key)
        cls.verifier = Ed25519Verifier(cls.pem)

    def test_valid_binary_data(self):
        self.assertIs(self.verifier.verify(self.data, self.signature), True)

    def test_modified_data(self):
        changed = self.data.replace(b"\r\n", b"\n")
        self.assertIs(self.verifier.verify(changed, self.signature), False)

    def test_modified_signature(self):
        changed = bytes([self.signature[0] ^ 1]) + self.signature[1:]
        self.assertIs(self.verifier.verify(self.data, changed), False)

    def test_untrusted_signer(self):
        other_signature = Ed25519PrivateKey.generate().sign(self.data)
        self.assertIs(self.verifier.verify(self.data, other_signature), False)

    def test_missing_or_malformed_signature(self):
        for signature in (
            None, b"", self.signature[:-1], self.signature + b"\0",
            bytes(64), self.signature.hex(), bytearray(self.signature),
            memoryview(self.signature),
        ):
            with self.subTest(signature_type=type(signature), length=len(signature or b"")):
                self.assertIs(self.verifier.verify(self.data, signature), False)

    def test_reject_non_bytes_data(self):
        for data in (None, "sample", bytearray(self.data), memoryview(self.data)):
            with self.subTest(data_type=type(data)):
                self.assertIs(self.verifier.verify(data, self.signature), False)

    def test_bad_key_configuration(self):
        for pem in (b"", b"invalid public key"):
            with self.subTest(pem=pem), self.assertRaises(ValueError):
                Ed25519Verifier(pem)
        for pem in (None, self.pem.decode("ascii"), bytearray(self.pem)):
            with self.subTest(key_type=type(pem)), self.assertRaises(TypeError):
                Ed25519Verifier(pem)

    def test_single_key_with_crlf(self):
        verifier = Ed25519Verifier(self.pem.replace(b"\n", b"\r\n"))
        self.assertIs(verifier.verify(self.data, self.signature), True)

    def test_multiple_key_blocks_rejected(self):
        other = public_pem(Ed25519PrivateKey.generate().public_key())
        for bundle in (self.pem + self.pem, self.pem + other, other + self.pem):
            with self.subTest(bundle=bundle), self.assertRaises(ValueError):
                Ed25519Verifier(bundle)

    def test_unrelated_content_rejected(self):
        for pem in (b"notes\n" + self.pem, self.pem + b"notes\n", self.pem + b"\0"):
            with self.subTest(pem=pem), self.assertRaises(ValueError):
                Ed25519Verifier(pem)

    def test_uninitialized_public_key_rejected(self):
        blank = Ed25519PublicKey.from_public_bytes(bytes(32))
        with self.assertRaises(ValueError):
            Ed25519Verifier(public_pem(blank))

    def test_other_key_algorithm(self):
        key = ec.generate_private_key(ec.SECP256R1()).public_key()
        with self.assertRaises(ValueError):
            Ed25519Verifier(public_pem(key))

    def test_backend_error_propagates(self):
        key = Mock(spec=Ed25519PublicKey, wraps=self.public_key)
        key.verify.side_effect = RuntimeError("backend unavailable")
        with patch("checkm9.signatures.load_pem_public_key", return_value=key):
            verifier = Ed25519Verifier(self.pem)
        with self.assertRaises(RuntimeError):
            verifier.verify(self.data, self.signature)

    def test_rfc8032_empty_message(self):
        # https://www.rfc-editor.org/rfc/rfc8032#section-7.1, TEST 1
        key = Ed25519PublicKey.from_public_bytes(bytes.fromhex(
            "d75a980182b10ab7d54bfed3c964073a0ee172f3daa62325af021a68f707511a"
        ))
        signature = bytes.fromhex(
            "e5564300c360ac729086e2cc806e828a84877f1eb8e5d974d873e06522490155"
            "5fb8821590a33bacc61e39701cf9b46bd25bf5f0595bbe24655141438e7a100b"
        )
        verifier = Ed25519Verifier(public_pem(key))
        self.assertIs(verifier.verify(b"", signature), True)
        self.assertIs(verifier.verify(b"\0", signature), False)
