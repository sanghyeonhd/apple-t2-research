"""Read Mach-O metadata; never execute an input or disassemble program flows."""
from pathlib import Path
import bisect
import hashlib
import json
import struct

ROOT = Path(__file__).resolve().parent
AUDIT = ROOT.parent
WORKSPACE = AUDIT.parent


def read_macho(path):
    data = path.read_bytes()
    if data[:4] != bytes.fromhex("cffaedfe"):
        raise ValueError("Only thin little-endian 64-bit inputs are selected")
    ncmds = struct.unpack_from("<I", data, 16)[0]
    pos = 32
    sections = []
    segments = []
    symtab = None
    function_starts = None
    for _ in range(ncmds):
        cmd, size = struct.unpack_from("<II", data, pos)
        if size < 8 or pos + size > len(data):
            raise ValueError("Invalid load command")
        if cmd == 0x19:
            name = data[pos + 8:pos + 24].split(b"\0")[0].decode()
            vmaddr, vmsize, fileoff, filesize = struct.unpack_from("<QQQQ", data, pos + 24)
            segments.append({"name": name, "vmaddr": vmaddr, "vmsize": vmsize, "fileoff": fileoff, "filesize": filesize})
            for i in range(struct.unpack_from("<I", data, pos + 64)[0]):
                off = pos + 72 + i * 80
                sect = data[off:off + 16].split(b"\0")[0].decode()
                addr, length, foff = struct.unpack_from("<QQI", data, off + 32)
                flags = struct.unpack_from("<I", data, off + 64)[0]
                sections.append({"name": sect, "segment": name, "address": addr, "size": length, "offset": foff, "flags": flags})
        elif cmd == 2:
            symtab = struct.unpack_from("<IIII", data, pos + 8)
        elif cmd == 0x26:
            function_starts = struct.unpack_from("<II", data, pos + 8)
        pos += size
    text = next(s for s in sections if s["name"] == "__text")
    starts = []
    if function_starts:
        offset, size = function_starts
        current = next(s["vmaddr"] for s in segments if s["name"] == "__TEXT")
        cursor = offset
        while cursor < offset + size:
            delta = 0
            shift = 0
            while True:
                byte = data[cursor]
                cursor += 1
                delta |= (byte & 127) << shift
                if not byte & 128:
                    break
                shift += 7
            if not delta:
                break
            current += delta
            if text["address"] <= current < text["address"] + text["size"]:
                starts.append(current)
    symbols = []
    if symtab:
        symoff, count, stroff, strsize = symtab
        for i in range(count):
            strx, typ, sect, desc, value = struct.unpack_from("<IBBHQ", data, symoff + i * 16)
            if typ & 0xe0 or not (typ & 0xe) == 0xe or not sect:
                continue
            section = sections[sect - 1]
            if section["name"] != "__text":
                continue
            end = data.find(b"\0", stroff + strx, stroff + strsize)
            name = data[stroff + strx:end].decode("utf-8", "replace")
            symbols.append({"name": name.lstrip("_"), "address": value})
    bounds = []
    for i, addr in enumerate(starts):
        end = starts[i + 1] if i + 1 < len(starts) else text["address"] + text["size"]
        bounds.append({"start": addr, "end_exclusive": end, "file_offset": text["offset"] + addr - text["address"]})
    return {"sha256": hashlib.sha256(data).hexdigest(), "sections": sections, "functions": bounds, "symbols": symbols}


def standard_name(name):
    hashes = {f"{family}_{op}" for family in ("MD5", "SHA1", "SHA256") for op in ("Init", "Update", "Final", "Transform")}
    return name in hashes or name.startswith(("plist_", "node_", "hashtable_")) or name in {
        "irecv_strerror", "irecv_get_mode", "irecv_get_device_info", "irecv_devices_get_all", "irecv_set_debug_level",
        "adler32", "crc32", "zlibVersion", "zError", "inflate", "inflateEnd", "inflateInit_", "inflateInit2_", "inflateReset",
        "deflate", "deflateEnd", "deflateInit_", "deflateInit2_", "deflateReset", "compress", "compress2", "uncompress",
    }


def main():
    entries = {bid: AUDIT / "inputs" / bid for bid in ("D11", "D12", "D13", "D14", "D15", "D18")}
    manifest = json.loads((WORKSPACE / "ghidra-audit/manifest.json").read_text())
    entries.update({row["id"]: WORKSPACE / row["analysis_copy"] for row in manifest["files"]})
    output = {}
    for bid, path in entries.items():
        m = read_macho(path)
        # Keep only general-purpose public symbol names. Function starts are metadata only.
        m["defined_text_symbol_count"] = len(m["symbols"])
        m["symbols"] = [s for s in m["symbols"] if standard_name(s["name"])]
        output[bid] = m
        print(bid, "function_starts", len(m["functions"]), "defined_text_symbols", m["defined_text_symbol_count"], "generic_symbols", len(m["symbols"]))
    (ROOT / "macho-metadata.json").write_text(json.dumps(output, indent=2) + "\n")
    d = output["D13"]
    for name in ["plist_copy", "plist_free", "plist_new_dict", "SHA1_Transform", "SHA256_Transform"]:
        s = next(s for s in d["symbols"] if s["name"] == name)
        f = next((f for f in d["functions"] if f["start"] == s["address"]), None)
        print(name, "metadata_span", f["end_exclusive"] - f["start"] if f else None)


if __name__ == "__main__":
    main()
