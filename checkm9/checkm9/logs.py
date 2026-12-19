"""Evidence-based parsing of Apple recovery logs, without recovery actions."""
from collections import Counter
import json
from pathlib import Path
import re

from .privacy import redact
from .runner import capture

MAX_INPUT_BYTES = 8 * 1024 * 1024
MAX_EVENTS = 2000
RECOVERY_WORDS = re.compile(r"restor|reviv|\bdfu\b|bridgeos|firmware|recovery|amrestore|복원|복구", re.I)
PROCESSES = {"AMPDevicesAgent", "AMPDeviceDiscoveryAgent", "Apple Configurator", "Apple Configurator 2",
             "cfgutil", "MobileDeviceUpdater", "mobiledeviceupdater", "MDRemoteServiceSupport"}
PREDICATE = (
    '(process == "AMPDevicesAgent" OR process == "AMPDeviceDiscoveryAgent" OR '
    'process == "Apple Configurator" OR process == "Apple Configurator 2" OR process == "cfgutil" OR '
    'process == "MobileDeviceUpdater" OR subsystem CONTAINS[c] "MobileDevice" OR '
    'subsystem CONTAINS[c] "MobileRestore" OR subsystem CONTAINS[c] "configurator" OR '
    'senderImagePath CONTAINS[c] "/MobileDevice.framework/" OR '
    'senderImagePath CONTAINS[c] "/MobileRestore.framework/" OR '
    '(process == "Finder" AND (eventMessage CONTAINS[c] "DFU" OR eventMessage CONTAINS[c] "firmware"))) '
    'AND (eventMessage CONTAINS[c] "restor" OR eventMessage CONTAINS[c] "reviv" OR '
    'eventMessage CONTAINS[c] "DFU" OR eventMessage CONTAINS[c] "firmware" OR '
    'eventMessage CONTAINS[c] "recovery" OR eventMessage CONTAINS[c] "bridgeOS")'
)


def error_codes(message):
    found = []
    patterns = [r"\berror(?:[_ ]?code)?\s*[:=]?\s*(-?0x[0-9a-f]+|-?\d+)\b",
                r"\b\w*ErrorDomain\s*\(\s*(-?\d+)\s*\)"]
    if re.search(r"error\s*domain", message, re.I):
        patterns.append(r"\bCode\s*[:=]?\s*(-?0x[0-9a-f]+|-?\d+)\b")
    for pattern in patterns:
        for raw in re.findall(pattern, message, re.I):
            try:
                value = int(raw, 16 if 'x' in raw.lower() else 10)
            except ValueError:
                continue
            if value and raw not in found:
                found.append(raw)
    return found


def classify_message(message, level=""):
    lower = message.lower()
    codes = error_codes(message)
    failure_text = re.sub(r"\bno (?:errors?|failures?)\b|\btimeout(?:\s*[:=]\s*\d+|\s+(?:set|value|interval))", "", lower)
    failure = bool(re.search(r"\b(?:failed|failure|unsuccessful(?:ly)?|timed out|timeout)\b|not (?:completed|successful)|with errors|복원 실패", failure_text))
    no_error = bool(re.search(r"\bno errors?\b|\berrors?\s*[:=]\s*0\b", lower))
    severity = "error" if codes or failure or (str(level).lower() in ("error", "fault") and not no_error) else "info"
    if re.search(r"disconnected|connection (?:lost|closed)|device (?:removed|detached)|연결 끊", lower):
        return "disconnection", "error" if severity == "error" else "warning", codes
    if re.search(r"timed out|timeout", failure_text):
        return "timeout", "error", codes
    if re.search(r"no space|disk full|insufficient (?:disk|storage)|공간 부족", lower):
        return "storage", "error", codes
    if severity == "error":
        return "error", severity, codes
    if re.search(r"(?:restore|revive|recovery)(?: operation)? (?:completed|finished|succeeded)(?:\b)|복원 완료", lower):
        if re.search(r"\b(?:component|step|stage|pending|not|with errors?)\b", lower):
            return "phase", "info", codes
        return "completion_record", "info", codes
    if re.search(r"download|fetch|다운로드", lower):
        return "download", "info", codes
    if re.search(r"activation|authenticate|인증", lower):
        return "authentication", "info", codes
    if re.search(r"\bdfu\b", lower):
        return "dfu", "info", codes
    return "phase", "info", codes


def apple_metadata(record):
    process = str(record.get("processImagePath", record.get("process", ""))).rsplit("/", 1)[-1]
    subsystem = str(record.get("subsystem", ""))
    sender = str(record.get("senderImagePath", ""))
    return (process in PROCESSES or
            any(name in subsystem.lower() for name in ("com.apple.mobiledevice", "com.apple.mobilerestore", "com.apple.configurator")) or
            any(name in sender for name in ("/MobileDevice.framework/", "/MobileRestore.framework/")) or
            (process == "Finder" and re.search(r"dfu|firmware", str(record.get("eventMessage", "")), re.I)))


def parse_logs(text, source, structured_only=False):
    """Parse JSON arrays, ndjson, or manually supplied text. No source text is evaluated."""
    raw, malformed, text_format = [], 0, False
    stripped = text.lstrip()
    if stripped.startswith('['):
        try:
            data = json.loads(stripped)
            if not isinstance(data, list):
                raise ValueError('Expected event array')
            raw = [(i+1, row) for i, row in enumerate(data) if isinstance(row, dict)]
        except (ValueError, TypeError):
            return [], {"parse_errors": 1, "matched": 0, "discarded": 0}
    else:
        for line_number, line in enumerate(text.splitlines(), 1):
            if not line.strip():
                continue
            if line.lstrip().startswith('{'):
                try:
                    row = json.loads(line)
                    if isinstance(row, dict):
                        raw.append((line_number, row))
                except ValueError:
                    malformed += 1
            elif not structured_only:
                raw.append((line_number, {"eventMessage": line, "_text": True}))
                text_format = True
            else:
                malformed += 1
    events, discarded = [], 0
    for line_number, row in raw:
        message = row.get("eventMessage", row.get("message", ""))
        if not isinstance(message, str) or not RECOVERY_WORDS.search(message):
            discarded += 1
            continue
        if structured_only and not apple_metadata(row):
            discarded += 1
            continue
        process = str(row.get("processImagePath", row.get("process", ""))).rsplit("/", 1)[-1]
        kind, severity, codes = classify_message(message, row.get("messageType", ""))
        timestamp = str(row.get("timestamp", ""))
        if not timestamp and row.get("_text"):
            stamp = re.match(r"\[?(\d{4}-\d{2}-\d{2}[ T]\d{2}:\d{2}:\d{2}(?:[.,]\d+)?(?:Z|[+-]\d{2}:?\d{2})?)", message)
            if stamp:
                timestamp = stamp.group(1)
        clean = redact(message)
        events.append({"timestamp": redact(timestamp), "process": redact(process) or "unrecorded",
                       "source": redact(source), "line": line_number, "category": kind,
                       "severity": severity, "error_codes": codes, "message": clean[:2048],
                       "message_truncated": len(clean) > 2048,
                       "provenance": "apple_process_metadata" if structured_only else "user_supplied_file",
                       "target_device": "unconfirmed"})
    return events, {"parse_errors": malformed, "matched": len(events), "discarded": discarded,
                    "format": "text_or_ndjson" if text_format else "json"}


def summarize(events, sources, retained_limit=MAX_EVENTS):
    counts = dict(Counter(e["category"] for e in events))
    severity = dict(Counter(e["severity"] for e in events))
    observed = []
    if counts.get("completion_record"):
        observed.append("복원·복구 완료를 언급하는 기록이 있습니다. 대상 기기별 최종 성공을 확정하지 않습니다.")
    if severity.get("error"):
        observed.append("오류 기록이 있습니다. 오류 코드와 같은 시각의 메시지를 함께 확인하세요.")
    if not events:
        observed.append("선택한 범위에서 관련 기록을 찾지 못했습니다. 복구가 없었다는 의미는 아닙니다.")
    if any(s["status"] != "ok" for s in sources):
        observed.append("수집이 일부 제한됐습니다. 시간 초과·접근 실패·잘림 상태를 확인하세요.")
    kept = events[-retained_limit:]
    complete = all(s["status"] == "ok" and not s.get("parse_errors") for s in sources)
    return {"collection": "complete" if complete else "partial", "sources": sources,
            "matched_events": len(events), "retained_events": len(kept), "events_truncated": len(events) > len(kept),
            "categories": counts, "severities": severity, "observations": observed, "events": kept,
            "note": "현재 USB 목록과 과거 로그의 기기 동일성은 확인하지 않습니다. 로그 순서는 수집 원본 순서이며 여러 파일을 세션으로 합치지 않습니다."}


def collect(last="24h", files=(), archive=None, timeout=45, *, cancel=None):
    events, sources = [], []
    if files:
        for supplied in files:
            path = Path(supplied).expanduser()
            source = {"source": redact(str(path)), "status": "ok", "kind": "user_file"}
            try:
                if not path.is_file():
                    raise OSError("일반 파일이 아닙니다")
                with path.open('rb') as file:
                    data = file.read(MAX_INPUT_BYTES+1)
                if len(data) > MAX_INPUT_BYTES:
                    source.update(status="too_large", detail="8 MiB를 넘는 파일입니다. 필요한 시간 범위를 내보내서 다시 지정하세요.")
                    sources.append(source)
                    continue
                rows, stats = parse_logs(data.decode('utf-8-sig'), str(path))
                events.extend(rows)
                source.update(stats)
                if stats["parse_errors"]:
                    source["status"] = "parse_partial"
            except UnicodeDecodeError:
                source.update(status="unsupported_encoding", detail="UTF-8 텍스트로 내보낸 로그를 지정하세요.")
            except OSError as exc:
                source.update(status="unavailable", detail=redact(exc))
            sources.append(source)
    else:
        args = ["/usr/bin/log", "show", "--last", last, "--style", "ndjson", "--info", "--predicate", PREDICATE]
        if archive:
            path = Path(archive).expanduser()
            if not path.is_dir() or path.suffix != '.logarchive':
                return summarize([], [{"source": redact(path), "status": "unavailable", "detail": ".logarchive 디렉터리가 아닙니다"}])
            args.append(str(path.resolve()))
        got = capture(args, timeout=timeout, max_bytes=MAX_INPUT_BYTES, cancel=cancel)
        # Partial ndjson is retained explicitly; a final incomplete record is counted as a parse error.
        source_name = str(archive) if archive else "macOS unified log"
        rows, stats = parse_logs(got.output.decode('utf-8', 'replace'), source_name, structured_only=True)
        events.extend(rows)
        sources.append({"source": redact(source_name), "kind": "apple_unified_log", "status": got.status,
                        "last": last, "detail": redact(got.error.decode('utf-8', 'replace'))[:800], **stats})
    return summarize(events, sources)


def discover():
    home = Path.home()
    roots = [home/'Library/Logs/Apple Configurator',
             home/'Library/Group Containers/K36BKF7T3D.group.com.apple.configurator/Library/Logs',
             home/'Library/Logs/MobileDevice', Path('/Library/Logs/Apple Configurator')]
    result = []
    for root in roots:
        row = {"path": redact(root), "exists": root.exists(), "files": []}
        try:
            if root.is_dir():
                row["files"] = [redact(str(p.relative_to(root))) for p in sorted(root.iterdir())[:200] if p.is_file()]
        except OSError as exc:
            row["error"] = redact(exc)
        result.append(row)
    return {"known_locations": result, "note": "현재 macOS는 unified log에만 기록할 수도 있습니다. logs 명령은 기본으로 unified log를 읽습니다."}
