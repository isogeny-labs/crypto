#!/usr/bin/env python3
"""Check a current sweep CLI replay against a frozen result and its receipt.

The producer source manifest changes with the executable. Every scientific
result field must still match, and both complete result values must retain
valid verification receipts.
"""

import hashlib
import json
import sys
from pathlib import Path


VERIFY_SCHEMA = "curve-transfer-sweep-verification/v1"
MANIFEST_SCHEMA = "curve-transfer-sweep-source-manifest/v1"


def digest(value):
    compact = json.dumps(value, sort_keys=True, separators=(",", ":"), ensure_ascii=False)
    return hashlib.sha256(compact.encode("utf-8")).hexdigest()


def check_receipt(result, receipt, label):
    expected = {
        "schema_version": VERIFY_SCHEMA,
        "status": "verified",
        "result_sha256": digest(result),
        "result_sha256_preimage": (
            "compact sorted-key UTF-8 JSON of the complete result value; no trailing newline"
        ),
        "candidate_count": result["summary"]["verified_candidates"],
        "claim_boundary": result["claim_boundary"],
    }
    if receipt != expected:
        raise ValueError(f"{label} verification receipt does not bind its complete result")


def manifest_paths(manifest, label):
    if manifest["schema_version"] != MANIFEST_SCHEMA:
        raise ValueError(f"{label} has an unsupported source manifest")
    paths = [entry["path"] for entry in manifest["entries"]]
    if paths != sorted(set(paths)):
        raise ValueError(f"{label} source manifest paths are not unique and sorted")
    return paths


def check_current_manifest(manifest):
    framed = bytearray()
    repo_root = Path.cwd().resolve()
    for entry in manifest["entries"]:
        path_bytes = entry["path"].encode("utf-8")
        source_path = Path(entry["path"])
        if source_path.is_absolute() or ".." in source_path.parts:
            raise ValueError(f"source manifest path escapes repository: {entry['path']}")
        resolved = (repo_root / source_path).resolve(strict=True)
        if not resolved.is_relative_to(repo_root):
            raise ValueError(f"source manifest path escapes repository: {entry['path']}")
        source = resolved.read_bytes()
        if entry["bytes"] != len(source) or entry["sha256"] != hashlib.sha256(source).hexdigest():
            raise ValueError(f"current source manifest does not match {entry['path']}")
        framed.extend(len(path_bytes).to_bytes(8, "big"))
        framed.extend(path_bytes)
        framed.extend(len(source).to_bytes(8, "big"))
        framed.extend(source)
    if manifest["aggregate_sha256"] != hashlib.sha256(framed).hexdigest():
        raise ValueError("current source manifest aggregate digest does not match its entries")


def first_difference(left, right, path="result"):
    if type(left) is not type(right):
        return path
    if isinstance(left, dict):
        if left.keys() != right.keys():
            return path + "/keys"
        for key in sorted(left):
            found = first_difference(left[key], right[key], f"{path}/{key}")
            if found:
                return found
    elif isinstance(left, list):
        if len(left) != len(right):
            return path + "/length"
        for index, (a, b) in enumerate(zip(left, right)):
            found = first_difference(a, b, f"{path}/{index}")
            if found:
                return found
    elif left != right:
        return path
    return None


def main(paths):
    if len(paths) != 4:
        raise ValueError(
            "usage: verify_frozen_transfer_sweep.py CURRENT_RESULT CURRENT_RECEIPT "
            "FROZEN_RESULT FROZEN_RECEIPT"
        )
    current, current_receipt, frozen, frozen_receipt = [
        json.loads(Path(path).read_text(encoding="utf-8")) for path in paths
    ]
    check_receipt(current, current_receipt, "current")
    check_receipt(frozen, frozen_receipt, "frozen")
    current_manifests = []
    frozen_manifests = []
    for result, manifests in ((current, current_manifests), (frozen, frozen_manifests)):
        for candidate in result["candidates"]:
            manifests.append(candidate["implementation"].pop("source_manifest"))
    if len(current_manifests) != len(frozen_manifests):
        raise ValueError("candidate source manifest counts differ")
    for index, (actual, saved) in enumerate(zip(current_manifests, frozen_manifests)):
        actual_paths = manifest_paths(actual, f"current candidate {index}")
        saved_paths = manifest_paths(saved, f"frozen candidate {index}")
        if actual_paths != saved_paths:
            raise ValueError(f"candidate {index} source manifest paths differ")
        check_current_manifest(actual)
    difference = first_difference(current, frozen)
    if difference:
        raise ValueError(f"scientific replay differs from frozen result at {difference}")
    print(f"verified scientific replay and both complete-result receipts ({len(current_manifests)} candidates)")


if __name__ == "__main__":
    try:
        main(sys.argv[1:])
    except (KeyError, OSError, ValueError, TypeError) as error:
        raise SystemExit(f"transfer fixture replay: {error}") from error
