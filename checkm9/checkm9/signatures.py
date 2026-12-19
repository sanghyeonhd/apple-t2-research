"""Detached Ed25519 verification for byte strings. Install checkm9[signatures]."""

from cryptography.exceptions import InvalidSignature
from cryptography.hazmat.primitives.asymmetric.ed25519 import Ed25519PublicKey
from cryptography.hazmat.primitives.serialization import (
    Encoding,
    PublicFormat,
    load_pem_public_key,
)
from nacl.bindings import crypto_core_ed25519_is_valid_point


class Ed25519Verifier:
    """Bind a verifier to one independently trusted Ed25519 public key in PEM."""

    def __init__(self, trusted_public_key_pem: bytes) -> None:
        if not isinstance(trusted_public_key_pem, bytes):
            raise TypeError("Expected PEM public key bytes")
        key = load_pem_public_key(trusted_public_key_pem)
        if not isinstance(key, Ed25519PublicKey):
            raise ValueError("Expected an Ed25519 public key")

        # A PEM loader can consume just one block. Account for the whole input,
        # allowing whitespace differences such as CRLF line endings.
        pem = key.public_bytes(Encoding.PEM, PublicFormat.SubjectPublicKeyInfo)
        if b"".join(trusted_public_key_pem.split()) != b"".join(pem.split()):
            raise ValueError("Expected a single PEM public key without other content")
        if not crypto_core_ed25519_is_valid_point(key.public_bytes_raw()):
            raise ValueError("Invalid Ed25519 public key point")
        self._key = key

    def verify(self, data: bytes, signature: bytes | None) -> bool:
        """Verify exact bytes. Reject bad inputs and propagate backend errors."""
        if not isinstance(data, bytes) or not isinstance(signature, bytes):
            return False
        if len(signature) != 64:
            return False
        try:
            self._key.verify(signature, data)
        except InvalidSignature:
            return False
        return True
