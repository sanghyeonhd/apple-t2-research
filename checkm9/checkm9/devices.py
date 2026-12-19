"""USB snapshots, with host-internal T2 devices kept separate from DFU candidates."""
import json
import plistlib
from concurrent.futures import ThreadPoolExecutor
from datetime import datetime, timezone

from .privacy import redact
from .runner import capture


def number(value):
    if isinstance(value, bool):
        return int(value)
    if isinstance(value, int):
        return value
    if isinstance(value, str):
        if value == "apple_vendor_id":
            return 0x05ac
        try:
            return int(value.strip().split()[0], 0)
        except (ValueError, IndexError):
            return None
    return None


def hex_id(value, width=4):
    parsed = number(value)
    return None if parsed is None else f"0x{parsed & ((1 << (width*4))-1):0{width}x}"


def is_true(value):
    if isinstance(value, bytes):
        return any(value)
    return value is True or value == 1 or str(value).lower() in ("yes", "true")


def new_device(name, vendor, product, location, internal, source, bus):
    return {"name": redact(name), "vendor_id": hex_id(vendor), "product_id": hex_id(product),
            "location_id": hex_id(location, 8), "attachment": "host_internal" if internal else "external_or_unknown",
            "bus": redact(bus), "sources": [source]}


def profiler_devices(document):
    result = []
    def visit(node, parents=(), internal=False):
        if isinstance(node, list):
            for item in node:
                visit(item, parents, internal)
            return
        if not isinstance(node, dict):
            return
        name = str(node.get("_name", "USB device"))
        controller = str(node.get("host_controller", ""))
        local = internal or name == "T2Bus" or "AppleUSBVHCIBCE" in controller
        if "product_id" in node and "vendor_id" in node:
            result.append(new_device(name, node["vendor_id"], node["product_id"], node.get("location_id"),
                                     local, "system_profiler", " / ".join(parents)))
        visit(node.get("_items", []), parents+(name,), local)
    visit(document.get("SPUSBDataType", []))
    return result


def ioreg_devices(document):
    result = []
    def visit(node, parents=(), internal=False):
        if isinstance(node, list):
            for item in node:
                visit(item, parents, internal)
            return
        if not isinstance(node, dict):
            return
        name = str(node.get("USB Product Name", node.get("IORegistryEntryName", "USB device")))
        local = internal or "AppleUSBVHCIBCE" in name or is_true(node.get("Built-In", False))
        if "idVendor" in node and "idProduct" in node and "Root Hub Simulation" not in name:
            device = new_device(name, node["idVendor"], node["idProduct"], node.get("locationID"),
                                local, "ioreg", " / ".join(parents))
            result.append(device)
        # Traverse registry children only: never copy session/account data from the registry root.
        visit(node.get("IORegistryEntryChildren", []), parents+(name,), local)
    visit(document)
    return result


def classify(device):
    evidence = []
    mode = "usb"
    if device["attachment"] == "host_internal":
        mode = "host_internal"
        evidence.append("호스트 내부 버스 또는 Built-In 속성")
    elif device["vendor_id"] == "0x05ac" and device["product_id"] == "0x1227":
        mode = "apple_dfu"
        evidence.append("USB ID 05ac:1227 — Apple DFU 식별값")
    elif "dfu" in device["name"].lower():
        mode = "dfu_reported"
        evidence.append("운영체제가 보고한 장치 이름에 DFU 포함")
    elif "recovery" in device["name"].lower():
        mode = "recovery_reported"
        evidence.append("운영체제가 보고한 장치 이름에 Recovery 포함")
    device.update(mode=mode, evidence=evidence, target_model="unconfirmed")
    return device


def merge_devices(groups):
    merged = {}
    for source, devices in groups:
        for index, device in enumerate(devices):
            key = (device["vendor_id"], device["product_id"], device["location_id"])
            if not device["location_id"]:
                key += (source, index)
            if key not in merged:
                merged[key] = device
            else:
                previous = merged[key]
                previous["sources"] = sorted(set(previous["sources"] + device["sources"]))
                if device["attachment"] == "host_internal":
                    previous["attachment"] = "host_internal"
    return sorted((classify(d) for d in merged.values()), key=lambda d: (d["attachment"], d["name"], d["location_id"] or ""))


def scan(timeout=20, *, cancel=None):
    commands = {
        "system_profiler": ["/usr/sbin/system_profiler", "SPUSBDataType", "-json", "-detailLevel", "mini"],
        "ioreg": ["/usr/sbin/ioreg", "-a", "-p", "IOUSB", "-l", "-w", "0"],
    }
    groups, statuses = [], []
    with ThreadPoolExecutor(max_workers=2) as pool:
        options = {"cancel": cancel} if cancel is not None else {}
        jobs = {name: pool.submit(capture, args, timeout, **options) for name, args in commands.items()}
        for name, job in jobs.items():
            got = job.result()
            status = got.status
            error = redact(got.error.decode("utf-8", "replace"))[:500]
            if status == "ok":
                try:
                    data = json.loads(got.output) if name == "system_profiler" else plistlib.loads(got.output)
                    devices = profiler_devices(data) if name == "system_profiler" else ioreg_devices(data)
                    groups.append((name, devices))
                except (ValueError, TypeError, KeyError, plistlib.InvalidFileException) as exc:
                    status, error = "parse_error", redact(exc)
            statuses.append({"source": name, "status": status, "detail": error})
    devices = merge_devices(groups)
    usable = sum(s["status"] == "ok" for s in statuses)
    state = "complete" if usable == 2 else "partial" if usable else "unavailable"
    candidates = sum(d["mode"] in ("apple_dfu", "dfu_reported") for d in devices)
    return {"captured_at": datetime.now(timezone.utc).isoformat(), "collection": state, "sources": statuses,
            "devices": devices, "dfu_candidates": candidates,
            "host_internal_devices": sum(d["attachment"] == "host_internal" for d in devices),
            "note": "USB의 DFU 표시는 모델 A2141, Finder 인식 또는 복구 성공을 확정하지 않습니다. 수집 중 연결 상태가 바뀔 수 있습니다."}
