#!/usr/bin/env python3
"""Summarise the best-auxiliary-curve study data into markdown tables."""
from __future__ import annotations

import json
import pathlib
import statistics as st

HERE = pathlib.Path(__file__).resolve().parent
DATA = HERE / "data"


def jl(path: pathlib.Path):
    if not path.exists():
        return []
    out = []
    for line in path.read_text().splitlines():
        line = line.strip()
        if line:
            try:
                out.append(json.loads(line))
            except Exception:
                out.append({"raw": line})
    return out


def num(rows, key):
    return [r[key] for r in rows if isinstance(r.get(key), (int, float))]


def main() -> int:
    primes = [769, 12289, 786433, 3221225473]

    print("## 1. 2^t tower draws (t=7, 16 seeds)\n")
    print("| p | family | n | mean tried | median | min | max | mean search_gae | mean wall_ms |")
    print("|---:|---|---:|---:|---:|---:|---:|---:|---:|")
    for p in primes:
        for fam in ("any", "z2xz8"):
            rows = jl(DATA / f"panel_{p}_{fam}.jsonl")
            ct = num(rows, "curves_tried")
            sg = num(rows, "search_gae")
            wm = num(rows, "wall_ms")
            if not ct:
                print(f"| {p} | {fam} | 0 | - | - | - | - | - | - |")
                continue
            print(f"| {p} | {fam} | {len(ct)} | {st.mean(ct):.1f} | {st.median(ct):.0f} | {min(ct)} | {max(ct)} | "
                  f"{st.mean(sg):.0f} | {st.mean(wm):.0f} |")
    print("\nFamily ratio (mean tried z2xz8 / any):\n")
    for p in primes:
        a = num(jl(DATA / f"panel_{p}_any.jsonl"), "curves_tried")
        z = num(jl(DATA / f"panel_{p}_z2xz8.jsonl"), "curves_tried")
        if a and z:
            print(f"- p={p}: {st.mean(z)/st.mean(a):.3f}  (any {st.mean(a):.1f}, z2xz8 {st.mean(z):.1f})")

    print("\n## 2. Smooth Method-1 search (bound 13, S0=128, seeds 1..16)\n")
    print("| p | n | mean tried | median | min | max | min S | max S | best curve (a,b,order) |")
    print("|---:|---:|---:|---:|---:|---:|---:|---:|---|")
    for p in primes:
        rows = jl(DATA / f"smooth_{p}.jsonl")
        ok = [r for r in rows if "error" not in r]
        errs = [r for r in rows if "error" in r]
        ct = num(ok, "curves_tried")
        S = num(ok, "S")
        if not ct:
            print(f"| {p} | 0 | - | - | - | - | - | - | errors={len(errs)} |")
            continue
        best = max(ok, key=lambda r: (r.get("S", 0), -r.get("curves_tried", 0)))
        aux = best.get("aux", {})
        print(f"| {p} | {len(ok)} | {st.mean(ct):.1f} | {st.median(ct):.0f} | {min(ct)} | {max(ct)} | "
              f"{min(S)} | {max(S)} | ({aux.get('a')},{aux.get('b')},{aux.get('order')}) S={best.get('S')} "
              f"degrees={best.get('degrees')} tried={best.get('curves_tried')} |")
        if errs:
            print(f"  errors: {len(errs)}")

    print("\n## 3. Method 2 CM curves (class-number-1, bound 13)\n")
    print("| p | #curves | best smooth_part | best D | best order | best curve (a,b) | tower built? |")
    print("|---:|---:|---:|---:|---:|---|---|")
    for p in primes:
        obj = {}
        f = DATA / f"cm_{p}.json"
        if f.exists():
            obj = json.loads(f.read_text())
        if not obj or "curves" not in obj:
            print(f"| {p} | - | - | - | - | - | error={obj.get('error','missing')[:60] if obj else 'missing'} |")
            continue
        cs = obj["curves"]
        best = max(cs, key=lambda c: c.get("smooth_part", 0)) if cs else None
        tower = "yes" if "tower" in obj else ("no: " + str(obj.get("error", ""))[:60])
        if best:
            print(f"| {p} | {len(cs)} | {best.get('smooth_part')} | {best.get('D')} | {best.get('order')} | "
                  f"({best.get('a')},{best.get('b')}) | {tower} |")
        else:
            print(f"| {p} | 0 | - | - | - | - | {tower} |")

    print("\n## 4. Supersingular control prime p=14680063\n")
    f = DATA / "ss_control.json"
    if f.exists():
        print(f.read_text())
    else:
        print("(missing)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())