"""Scan function-entry boundaries for explicitly whitelisted library signatures."""
from pathlib import Path
from collections import Counter
import hashlib
import json

ROOT = Path(__file__).resolve().parent
AUDIT = ROOT.parent
TARGET_IDS = {"D11", "D12", "D13", "D14", "D15", "D18"}


def main():
    metadata = json.loads((ROOT / "macho-metadata.json").read_text())
    signatures = []
    for p in sorted((ROOT / "signatures").glob("*-signatures.json")):
        bid = p.name.split("-")[0]
        if bid.startswith("D"):
            continue
        for s in json.loads(p.read_text()):
            if not s["contiguous_instructions"] or s["byte_length"] < 16 or s["instruction_count"] < 5:
                continue
            signatures.append((bid, s, bytes.fromhex(s["code_hex"]), bytes.fromhex(s["mask_hex"])))
    matches = []
    for target_id in sorted(TARGET_IDS):
        data = (AUDIT / "inputs" / target_id).read_bytes()
        target = metadata[target_id]
        names = {s["address"]: s["name"] for s in target["symbols"]}
        for index, function in enumerate(target["functions"]):
            for reference_id, s, code, mask in signatures:
                length = len(code)
                span = function["end_exclusive"] - function["start"]
                if length > span:
                    continue
                offset = function["file_offset"]
                candidate = data[offset:offset + length]
                exact = candidate == code
                masked = not exact and length >= 32 and s["fixed_bits"] >= 160 and all((a & m) == (b & m) for a, b, m in zip(candidate, code, mask))
                if not (exact or masked):
                    continue
                matches.append({
                    "target_id": target_id, "target_function_index": index, "target_entry": function["start"],
                    "target_generic_symbol": names.get(function["start"]), "target_metadata_span": span,
                    "reference_id": reference_id, "reference_function": s["name"],
                    "matched_bytes": length, "instruction_count": s["instruction_count"],
                    "fixed_bits": s["fixed_bits"], "match_type": "exact_bytes" if exact else "masked_candidate",
                    "target_matched_bytes_sha256": hashlib.sha256(candidate).hexdigest(),
                    "reference_signature_sha256": s["raw_sha256"],
                    "short_routine": length < 32,
                })
    summary = {
        "reference_signatures_used": len(signatures),
        "target_function_entry_counts": {bid: len(metadata[bid]["functions"]) for bid in sorted(TARGET_IDS)},
        "match_pairs_by_target_and_type": dict(Counter(f"{m['target_id']}:{m['match_type']}" for m in matches)),
        "unique_target_functions_by_type": {kind: len({(m["target_id"], m["target_entry"]) for m in matches if m["match_type"] == kind}) for kind in ("exact_bytes", "masked_candidate")},
    }
    output = {"summary": summary, "matches": matches, "limitations": [
        "Target names are never used as a match condition",
        "Only compiler-provided function entries are tested; missing entries or different compiler layouts can hide matches",
        "Exact equality covers the specified function instruction bytes, not referenced data or callees",
        "Masked matches are candidates only and require separate validation",
        "Short routine matches alone provide weak provenance evidence",
        "No device-control, security-patch or authentication routine signatures are used",
    ]}
    (ROOT / "stripped-candidates.json").write_text(json.dumps(output, indent=2) + "\n")
    print(json.dumps(summary, indent=2))
    for m in matches:
        if m["target_id"] == "D15":
            print(m["target_id"], m["target_function_index"], m["reference_id"], m["reference_function"], m["match_type"], m["matched_bytes"])


if __name__ == "__main__":
    main()
