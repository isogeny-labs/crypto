#!/usr/bin/env python3
"""Run the best-auxiliary-curve study (research/pkm_aux_best_20261219).

Reads the pre-registered protocol parameters and writes row-level JSONL to
data/. Resumable: existing non-empty data files are skipped. Every binary
failure is recorded as an {"error": ...} row, never silently dropped.

Usage:
  CARGO_TARGET_DIR=/path/to/target python3 run.py [--only-p P] [--only-arm ARM]
"""
from __future__ import annotations

import argparse
import json
import os
import pathlib
import subprocess
import sys

HERE = pathlib.Path(__file__).resolve().parent
DATA = HERE / "data"
TARGET = pathlib.Path(os.environ.get("CARGO_TARGET_DIR", HERE / "../../target"))
PANEL = TARGET / "release/examples/pkm_aux_seed_panel"
SMOOTH = TARGET / "release/pkm-smooth-tower"

PRIMES = [769, 12289, 786433, 3221225473]
T = 7
BOUND = 13
MIN_SIZE = 128
SEEDS = range(0, 16)
M1_SEEDS = range(1, 17)


def sh(argv: list[str], timeout: int = 3600) -> tuple[int, str, str]:
    try:
        p = subprocess.run(argv, capture_output=True, text=True, timeout=timeout)
        return p.returncode, p.stdout, p.stderr
    except subprocess.TimeoutExpired:
        return 124, "", f"timeout after {timeout}s"


def run_panel(p: int, family: str) -> None:
    out = DATA / f"panel_{p}_{family}.jsonl"
    if out.exists() and out.stat().st_size > 0:
        print(f"skip {out.name}")
        return
    tmp = out.with_suffix(".part")
    rc, so, se = sh([str(PANEL), "--p", str(p), "--t", str(T), "--seeds", str(len(SEEDS)),
                     "--family", family, "--out", str(tmp)], timeout=7200)
    if rc != 0:
        tmp.write_text(json.dumps({"p": p, "family": family, "error": se.strip()[:500]}) + "\n")
    tmp.replace(out)
    print(f"wrote {out.name}: rc={rc}")


def run_smooth(p: int) -> None:
    out = DATA / f"smooth_{p}.jsonl"
    if out.exists() and out.stat().st_size > 0:
        print(f"skip {out.name}")
        return
    rows = []
    for seed in M1_SEEDS:
        rc, so, se = sh([str(SMOOTH), "search", "--p", str(p), "--bound", str(BOUND),
                         "--min-size", str(MIN_SIZE), "--seed", str(seed), "--max-curves", "100000"],
                        timeout=7200)
        if rc == 0:
            try:
                row = json.loads(so)
                row["seed"] = seed
                row["p"] = p
                rows.append(row)
            except Exception as exc:  # noqa: BLE001
                rows.append({"p": p, "seed": seed, "error": f"unparseable: {exc}", "stdout": so[:200]})
        else:
            rows.append({"p": p, "seed": seed, "error": se.strip()[:300] or f"rc={rc}"})
        print(f"smooth p={p} seed={seed}: rows={len(rows)}")
    out.write_text("".join(json.dumps(r) + "\n" for r in rows))
    print(f"wrote {out.name} ({len(rows)} rows)")


def run_cm(p: int) -> None:
    for name, extra in (("cm_list", []), ("cm", ["--min-size", str(MIN_SIZE)])):
        out = DATA / f"{name}_{p}.json"
        if out.exists() and out.stat().st_size > 0:
            print(f"skip {out.name}")
            continue
        rc, so, se = sh([str(SMOOTH), "cm", "--p", str(p), "--bound", str(BOUND), *extra], timeout=7200)
        if rc == 0:
            try:
                obj = json.loads(so)
            except Exception as exc:  # noqa: BLE001
                obj = {"p": p, "error": f"unparseable: {exc}", "stdout": so[:200]}
        else:
            obj = {"p": p, "error": se.strip()[:500] or f"rc={rc}"}
        out.write_text(json.dumps(obj, indent=1) + "\n")
        print(f"wrote {out.name}: rc={rc}")


def run_ss_control() -> None:
    """Supersingular control prime p = 14680063 = 7*2^21 - 1 (== 3 mod 4):
    y^2 = x^3 + x has #E = p+1; find the first x whose [7]P has 2-power
    order >= 2^T (a point of order exactly 2^T). Exact integer arithmetic."""
    out = DATA / "ss_control.json"
    if out.exists() and out.stat().st_size > 0:
        print(f"skip {out.name}")
        return
    p = 14680063
    assert p % 4 == 3 and p + 1 == 7 * (1 << 21)

    def inv(a):
        return pow(a, p - 2, p)

    def add(P, Q):
        if P is None:
            return Q
        if Q is None:
            return P
        x1, y1 = P
        x2, y2 = Q
        if x1 == x2 and (y1 + y2) % p == 0:
            return None
        if P == Q:
            lam = (3 * x1 * x1 + 1) * inv(2 * y1) % p
        else:
            lam = (y2 - y1) * inv(x2 - x1) % p
        x3 = (lam * lam - x1 - x2) % p
        return (x3, (lam * (x1 - x3) - y1) % p)

    def mul(k, P):
        R = None
        while k:
            if k & 1:
                R = add(R, P)
            P = add(P, P)
            k >>= 1
        return R

    def sqrtp(a):
        if pow(a, (p - 1) // 2, p) != 1:
            return None
        return pow(a, (p + 1) // 4, p)

    draws = 0
    found = None
    for x in range(1, 1000):
        y = sqrtp((x * x % p * x + x) % p)
        if y is None:
            continue
        draws += 1
        tt = mul(7, (x, y))
        b = 0
        cur = tt
        while cur is not None:
            cur = add(cur, cur)
            b += 1
        if b >= T:
            q = mul(1 << (b - T), tt)
            found = {"x": x, "b": b, "order_exactly_2T": mul(1 << (T - 1), q) is not None and mul(1 << T, q) is None,
                     "qx": q[0], "qy": q[1]}
            break
    obj = {"p": p, "curve": "y^2 = x^3 + x", "p_mod_4": 3, "p_plus_1": p + 1,
           "v2_p_plus_1": 21, "t": T, "points_tried": draws, "found": found,
           "note": "supersingular j=1728: #E = p+1, cyclic, first qualifying point within %d draws" % draws}
    out.write_text(json.dumps(obj, indent=1) + "\n")
    print(f"wrote {out.name}")


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--only-p", type=int, default=None)
    ap.add_argument("--only-arm", choices=["panel", "smooth", "cm", "ss"], default=None)
    args = ap.parse_args()
    DATA.mkdir(parents=True, exist_ok=True)
    primes = [args.only_p] if args.only_p else PRIMES
    for p in primes:
        if args.only_arm in (None, "panel"):
            for fam in ("any", "z2xz8"):
                run_panel(p, fam)
        if args.only_arm in (None, "smooth"):
            run_smooth(p)
        if args.only_arm in (None, "cm"):
            run_cm(p)
    if args.only_arm in (None, "ss") and args.only_p is None:
        run_ss_control()
    return 0


if __name__ == "__main__":
    sys.exit(main())