"""Redact before display or persistence; never retain raw hardware identifiers."""
import re

SENSITIVE = (
    r"password|passwd|passphrase|token|access_token|refresh_token|id_token|"
    r"secret|authorization|cookie|apple[ _-]?id|dsid|ecid|udid|uuid|"
    r"serial(?:[ _-]?(?:number|num))?|serialnumber|sn"
)
ASSIGNMENT = re.compile(
    r"(?i)([\"']?\b(?:" + SENSITIVE + r")\b[\"']?\s*[:=]\s*)"
    r"(?:\[redacted\]|\"[^\"]*\"|'[^']*'|(?:Bearer\s+)?[^\s,;<>}\]]+)"
)


def redact(value):
    text = str(value)
    text = re.sub(r"\x1b\[[0-?]*[ -/]*[@-~]", "", text)
    text = re.sub(r"[\x00-\x08\x0b\x0c\x0e-\x1f\x7f]", "", text)
    text = ASSIGNMENT.sub(lambda m: m.group(1) + "[redacted]", text)
    text = re.sub(r"(?i)\bBearer\s+[A-Za-z0-9._~+/=-]+", "Bearer [redacted]", text)
    text = re.sub(r"(?i)\b[A-Z0-9._%+-]+@[A-Z0-9.-]+\.[A-Z]{2,}\b", "[email]", text)
    text = re.sub(r"/Users/[^/\s\"']+", "/Users/[user]", text)
    text = re.sub(r"(https?://[^\s?\#<>\"']+)[?\#][^\s<>\"']*", r"\1?[redacted]", text)
    text = re.sub(r"\b[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}\b", "[uuid]", text)
    text = re.sub(r"\b(?:[0-9A-Fa-f]{2}:){5}[0-9A-Fa-f]{2}\b", "[mac-address]", text)
    text = re.sub(r"\b(?:0x)?[0-9A-Fa-f]{16,}\b", "[identifier]", text)
    return text


def scrub(value):
    if isinstance(value, dict):
        return {k: scrub(v) for k, v in value.items()}
    if isinstance(value, list):
        return [scrub(v) for v in value]
    return redact(value) if isinstance(value, str) else value
