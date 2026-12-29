"""Compare bounded library fingerprints and independently verify exact bytes."""
from pathlib import Path
import hashlib
import json
import re
import struct
import subprocess

ROOT = Path(__file__).resolve().parent
WORKSPACE = ROOT.parent


def sha(data):
    return hashlib.sha256(data).hexdigest()


def read_json(path):
    return json.loads(path.read_text())


def function_file_bytes(path, name, length):
    """Map nm's named symbol through Mach-O segments, independent of Ghidra."""
    data = path.read_bytes()
    if data[:4] != bytes.fromhex("cffaedfe"):
        raise ValueError("Expected little-endian 64-bit Mach-O")
    ncmds = struct.unpack_from("<I", data, 16)[0]
    position = 32
    segments = []
    for _ in range(ncmds):
        command, size = struct.unpack_from("<II", data, position)
        if size < 8 or position + size > len(data):
            raise ValueError("Invalid load-command boundary")
        if command == 0x19:
            vmaddr, vmsize, fileoff, filesize = struct.unpack_from("<QQQQ", data, position + 24)
            segments.append((vmaddr, vmsize, fileoff, filesize))
        position += size
    symbols = subprocess.check_output(["/usr/bin/nm", "-g", str(path)], text=True)
    pattern = re.compile(r"\s*([0-9a-fA-F]+)\s+\w\s+_" + re.escape(name) + r"$")
    addresses = [int(m.group(1), 16) for line in symbols.splitlines() if (m := pattern.match(line))]
    if len(addresses) != 1:
        raise ValueError("Expected one symbol")
    for vmaddr, vmsize, fileoff, filesize in segments:
        delta = addresses[0] - vmaddr
        if 0 <= delta and delta + length <= filesize:
            offset = fileoff + delta
            return data[offset:offset + length]
    raise ValueError("Symbol outside file-backed segments")


def main():
    inputs = {"D13": ROOT / "inputs/D13"}
    installed = read_json(WORKSPACE / "ghidra-audit/manifest.json")["files"]
    inputs.update({row["id"]: WORKSPACE / row["analysis_copy"] for row in installed})
    results = {p.stem: read_json(p) for p in sorted((ROOT / "results").glob("*.json"))}
    base = {row["name"]: row for row in results["D13"]["functions"] if row.get("eligible")}
    pairs = []
    for program, result in results.items():
        if program == "D13":
            continue
        for other in result["functions"]:
            name = other["name"]
            if name not in base or not other.get("eligible"):
                continue
            first = base[name]
            pair = {"repository_id": "D13", "installed_id": program, "function": name,
                    "instruction_counts": [first["instruction_count"], other["instruction_count"]],
                    "instruction_byte_lengths": [first["instruction_bytes"], other["instruction_bytes"]],
                    "exact_instruction_bytes": first["instruction_bytes_sha256"] == other["instruction_bytes_sha256"],
                    "normalized_decompiled_body_equal": bool(first.get("normalized_body_sha256")) and first.get("normalized_body_sha256") == other.get("normalized_body_sha256"),
                    "mnemonic_sequence_equal": first["mnemonic_sequence_sha256"] == other["mnemonic_sequence_sha256"],
                    "repository_decompiler_warnings": first.get("warning_markers", [])}
            if pair["exact_instruction_bytes"]:
                left = function_file_bytes(inputs["D13"], name, first["instruction_bytes"])
                right = function_file_bytes(inputs[program], name, other["instruction_bytes"])
                pair["independent_file_bytes_verified"] = left == right and sha(left) == first["instruction_bytes_sha256"]
                pair["matched_instruction_bytes_sha256"] = sha(left)
            pairs.append(pair)
    exact = [p for p in pairs if p["exact_instruction_bytes"]]
    summary = {
        "repository_files_inventoried": len(read_json(ROOT / "inventory.json")),
        "whole_file_matches_to_installed_macho_files": sum(bool(x["installed_identical_ids"]) for x in read_json(ROOT / "inventory.json")),
        "ghidra_program_count": len(results),
        "selected_functions": sum(len(x["functions"]) for x in results.values()),
        "decompiler_returned_c": sum(f.get("decompiled", False) for x in results.values() for f in x["functions"]),
        "repository_selected_functions": len(results["D13"]["functions"]),
        "same_named_pairs": len(pairs),
        "exact_instruction_pairs": len(exact),
        "unique_exact_functions": sorted({p["function"] for p in exact}),
        "all_exact_pairs_independently_verified": bool(exact) and all(p["independent_file_bytes_verified"] for p in exact),
        "normalized_body_equal_pairs": sum(p["normalized_decompiled_body_equal"] for p in pairs),
        "repository_decompiler_warning_functions": [f["name"] for f in results["D13"]["functions"] if f.get("warning_markers")],
    }
    output = {"summary": summary, "pairs": pairs, "limitations": [
        "Limited to explicitly selected general-purpose library routines; not a full decompilation of 19 files",
        "Exact bytes refer to selected function instructions; referenced data and called functions are not proven identical",
        "Short routines provide limited provenance evidence; no direct-copy direction, upstream release, or product-wide reuse is inferred",
        "Normalized C and mnemonic equality are corroborative, not semantic equivalence proofs",
        "Decompiler returning C does not mean warning-free or correct reconstruction",
    ]}
    (ROOT / "comparison.json").write_text(json.dumps(output, indent=2) + "\n")
    print(json.dumps(summary, indent=2))
    for pair in exact:
        print(pair["installed_id"], pair["function"], pair["instruction_byte_lengths"], pair["independent_file_bytes_verified"])
    if not summary["all_exact_pairs_independently_verified"]:
        raise SystemExit(1)


if __name__ == "__main__":
    main()
