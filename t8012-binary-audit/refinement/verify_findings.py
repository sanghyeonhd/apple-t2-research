"""Verify reported matches against source files and preserve conservative totals."""
from pathlib import Path
import hashlib
import json
import re
import struct
import subprocess

ROOT = Path(__file__).resolve().parent
AUDIT = ROOT.parent
WORKSPACE = AUDIT.parent


def read(path):
    return json.loads(path.read_text())


def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def named_bytes(path, name, length):
    data = path.read_bytes()
    position = 32
    segments = []
    for _ in range(struct.unpack_from("<I", data, 16)[0]):
        command, size = struct.unpack_from("<II", data, position)
        if command == 0x19:
            segments.append(struct.unpack_from("<QQQQ", data, position + 24))
        position += size
    # Include local library symbols as well as exported symbols.
    symbols = subprocess.check_output(["/usr/bin/nm", str(path)], text=True)
    pattern = re.compile(r"\s*([0-9a-fA-F]+)\s+\w\s+_+" + re.escape(name) + r"$")
    addresses = [int(m.group(1), 16) for line in symbols.splitlines() if (m := pattern.match(line))]
    if len(addresses) != 1:
        raise ValueError(f"Expected one named library symbol: {name}")
    for vmaddr, vmsize, offset, size in segments:
        delta = addresses[0] - vmaddr
        if 0 <= delta and delta + length <= size:
            return data[offset + delta:offset + delta + length]
    raise ValueError("Function outside file-backed segments")


def main():
    app = Path('/Applications/Checkm8.info [iCloud Bypass MacOS T2].app')
    manifest = {x["id"]: x for x in read(WORKSPACE / "ghidra-audit/manifest.json")["files"]}
    source = WORKSPACE / "checkm8-real/t8012-DTS/resources/bin/img4tool"
    candidates = read(ROOT / "stripped-candidates.json")
    corroborated = []
    for row in candidates["matches"]:
        if row["match_type"] != "exact_bytes" or row["target_generic_symbol"] != row["reference_function"]:
            continue
        assert row["target_id"] == "D13"
        installed = app / manifest[row["reference_id"]]["bundle_path"]
        left = named_bytes(source, row["reference_function"], row["matched_bytes"])
        right = named_bytes(installed, row["reference_function"], row["matched_bytes"])
        verified = left == right and hashlib.sha256(left).hexdigest() == row["target_matched_bytes_sha256"]
        corroborated.append({**row, "original_and_installed_file_bytes_verified": verified})
    before = read(ROOT / "warnings-before.json")
    after = read(ROOT / "warnings-final.json")
    expanded_source = {x["name"]: x for x in read(ROOT / "results/D13-expanded.json")}
    expanded_target = {x["name"]: x for x in read(ROOT / "results/U07-expanded.json")}
    expanded = [{"function": name,
                 "both_completed": x["completed"] and expanded_target[name]["completed"],
                 "normalized_body_equal": x["normalized_body_sha256"] == expanded_target[name]["normalized_body_sha256"],
                 "source_warning_comments": x["warning_comments"],
                 "installed_warning_comments": expanded_target[name]["warning_comments"],
                 "bad_instruction_marker": x["bad_instruction_marker"] or expanded_target[name]["bad_instruction_marker"]}
                for name, x in expanded_source.items()]
    integrity = []
    for row in read(AUDIT / "inventory.json"):
        original = WORKSPACE / "checkm8-real/t8012-DTS" / row["source"]
        copy = AUDIT / "inputs" / row["id"]
        integrity.append({"id": row["id"], "original_and_copy_match_recorded": sha(original) == sha(copy) == row["sha256"]})
    for bid, row in manifest.items():
        integrity.append({"id": bid, "original_and_copy_match_recorded": sha(app / row["bundle_path"]) == sha(WORKSPACE / row["analysis_copy"]) == row["sha256"]})
    previous = set(read(AUDIT / "comparison.json")["summary"]["unique_exact_functions"])
    names = {x["reference_function"] for x in corroborated}
    summary = {
        "original_warning_functions": sum(bool(x["warning_comments"]) for x in before),
        "remaining_original_warning_functions": sum(bool(x["warning_comments"]) for x in after),
        "corroborated_exact_function_count": len(names),
        "corroborated_exact_pairs": len(corroborated),
        "additional_exact_functions_since_previous_report": len(names - previous),
        "all_original_five_matches_retained": previous <= names,
        "all_exact_pairs_independently_verified": all(x["original_and_installed_file_bytes_verified"] for x in corroborated),
        "expanded_decompiled_function_pairs": len(expanded),
        "expanded_normalized_body_equal_pairs": sum(x["normalized_body_equal"] for x in expanded),
        "expanded_bad_instruction_pairs": sum(x["bad_instruction_marker"] for x in expanded),
        "stripped_D15_function_entries_checked": candidates["summary"]["target_function_entry_counts"]["D15"],
        "stripped_D15_matching_candidates": sum(x["target_id"] == "D15" for x in candidates["matches"]),
        "reference_signatures_used": candidates["summary"]["reference_signatures_used"],
        "raw_exact_pairs_not_attributed_to_library": sum(x["match_type"] == "exact_bytes" for x in candidates["matches"]) - len(corroborated),
        "masked_candidate_pairs_not_counted_as_proven": sum(x["match_type"] == "masked_candidate" for x in candidates["matches"]),
        "all_inputs_unchanged": all(x["original_and_copy_match_recorded"] for x in integrity),
    }
    output = {"summary": summary, "verified_function_pairs": corroborated, "expanded_decompilation": expanded, "input_integrity": integrity,
              "limitations": ["No full program equivalence or copy direction is inferred", "Same function instruction bytes do not prove identical referenced data or callees", "No matches in D15 does not establish no shared code", "The broader helper analysis retains legitimate non-return/unreachable-code notices instead of suppressing them"]}
    (ROOT / "verified-findings.json").write_text(json.dumps(output, indent=2) + "\n")
    print(json.dumps(summary, indent=2))
    assert summary["all_exact_pairs_independently_verified"] and summary["all_inputs_unchanged"]


if __name__ == "__main__":
    main()
