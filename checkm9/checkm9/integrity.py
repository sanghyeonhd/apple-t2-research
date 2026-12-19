"""Local checks of user-selected files. Never execute or modify the input."""
from datetime import datetime, timezone
import hashlib
import os
from pathlib import Path
import re
import stat

MAX_SIGNED = 64 * 1024 * 1024
CHUNK = 1024 * 1024


def _regular(path):
    if not Path(path).is_file():
        raise ValueError("일반 파일을 선택하세요.")
    return Path(path).open("rb")


def _bounded(path, maximum, description):
    with _regular(path) as stream:
        value = stream.read(maximum + 1)
    if len(value) > maximum:
        raise ValueError(description)
    return value


def check_file(path, *, expected="", public_key=None, signature=None):
    """Hash one snapshot and optionally verify a detached signature over those bytes."""
    expected = expected.strip().lower()
    if expected and not re.fullmatch("[a-f0-9]{64}", expected):
        raise ValueError("비교할 SHA-256은 16진수 64자리로 입력하세요.")
    if (public_key is None) != (signature is None):
        raise ValueError("공개키와 서명 파일을 함께 선택하세요.")

    verifier = None
    if public_key is not None:
        from .signatures import Ed25519Verifier
        pem = _bounded(public_key, 16384, "공개키 파일이 16 KiB를 초과합니다.")
        try:
            verifier = Ed25519Verifier(pem)
        except ValueError as exc:
            raise ValueError("유효한 Ed25519 PEM 공개키 하나를 선택하세요.") from exc
        sig = _bounded(signature, 64, "서명은 64바이트 원본 파일이어야 합니다.")
        if len(sig) != 64:
            raise ValueError("서명은 64바이트 원본 파일이어야 합니다.")

    signed = "not_checked"
    digest = hashlib.sha256()
    with _regular(path) as stream:
        start = os.fstat(stream.fileno())
        if not stat.S_ISREG(start.st_mode):
            raise ValueError("일반 파일을 선택하세요.")
        if verifier is not None:
            if start.st_size > MAX_SIGNED:
                raise ValueError("서명 검증은 64 MiB 이하 파일만 지원합니다. SHA-256만 계산할 수 있습니다.")
            data = stream.read(MAX_SIGNED + 1)
            if len(data) > MAX_SIGNED:
                raise ValueError("서명 검증은 64 MiB 이하 파일만 지원합니다.")
            digest.update(data)
            signed = "match" if verifier.verify(data, sig) else "mismatch"
        else:
            for block in iter(lambda: stream.read(CHUNK), b""):
                digest.update(block)
        end = Path(path).stat()
        if (not os.path.samestat(start, end) or stream.tell() != start.st_size or
                start.st_size != end.st_size or start.st_mtime_ns != end.st_mtime_ns):
            raise ValueError("검사 중 파일이 변경됐습니다. 다시 확인하세요.")

    actual = digest.hexdigest()
    return {
        "checked_at": datetime.now(timezone.utc).isoformat(),
        "size": start.st_size,
        "sha256": actual,
        "checksum": ("match" if actual == expected else "mismatch") if expected else "not_checked",
        "signature": signed,
    }
