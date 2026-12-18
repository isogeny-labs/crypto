#!/usr/bin/env python3
"""Apply PROTOCOL.md section 7's preregistered decision rule to results.json."""
import json
import math
import sys

import numpy as np

ALPHA_CELLS = 84
ALPHA = 0.05 / ALPHA_CELLS


def gumbel_fit(z):
    """Method-of-moments Gumbel: scale = sd*sqrt(6)/pi, loc = mean - gamma*scale."""
    z = np.asarray(z, dtype=float)
    scale = z.std(ddof=1) * math.sqrt(6.0) / math.pi
    loc = z.mean() - 0.5772156649 * scale
    return loc, scale


def gumbel_sf(x, loc, scale):
    return -math.expm1(-math.exp(-(x - loc) / scale))


def main(path="results.json"):
    res = json.load(open(path))
    sizes = sorted({v["bits"] for k, v in res.items()
                    if isinstance(v, dict) and "bits" in v and k.startswith("b")})
    out = {"alpha": ALPHA, "cells_planned": ALPHA_CELLS, "sizes": {}}
    rows = []
    for bits in sizes:
        nulls = res.get("b%d_nulls" % bits, {}).get("Z", [])
        if not nulls:
            continue
        nz = np.array(nulls, dtype=float)
        loc, scale = gumbel_fit(nz)
        empirical = bits <= 22
        cells = [(k, v) for k, v in res.items()
                 if isinstance(v, dict) and v.get("bits") == bits
                 and v.get("family") in ("R", "C", "B")]
        per = []
        for k, v in sorted(cells):
            z = v["Z"]
            if empirical:
                p = (1 + int((nz >= z).sum())) / (1 + nz.size)
            else:
                p = gumbel_sf(z, loc, scale)
            per.append({"key": k, "D": v["D"], "family": v["family"],
                        "Z": z, "p": p,
                        "extrapolated": (not empirical) and p < 1.0 / (nz.size + 1)})
        worst = min(per, key=lambda r: r["p"]) if per else None
        p95 = float(np.percentile(nz, 95))
        p05 = float(np.percentile(nz, 5))
        above = [r["key"] for r in per if r["Z"] > p95]
        below = [r["key"] for r in per if r["Z"] < p05]
        by_D = {}
        for r in per:
            by_D.setdefault(r["D"], []).append(r["Z"])
        by_D = {str(k): {"mean_Z": float(np.mean(v)), "n": len(v)}
                for k, v in sorted(by_D.items())}
        ctrl = res.get("b%d_POSCTRL" % bits, {}).get("Z")
        out["sizes"][str(bits)] = {
            "curve": res.get("curve_b%d" % bits),
            "nulls": int(nz.size), "null_mean": float(nz.mean()),
            "null_p95": float(np.percentile(nz, 95)),
            "null_max": float(nz.max()),
            "gumbel_loc": loc, "gumbel_scale": scale,
            "p_value_mode": "empirical" if empirical else "gumbel-fit",
            "cells": per, "worst": worst, "positive_control_Z": ctrl,
            "cells_above_null_p95": above, "n_above_null_p95": len(above),
            "cells_below_null_p05": below, "n_below_null_p05": len(below),
            "mean_Z_by_degree": by_D,
            "control_exceeds_null_max": bool(ctrl is not None and ctrl > float(nz.max())),
        }
        rows += [(bits, r["D"], r["family"], r["Z"]) for r in per]
        print("%d bits: %d cells, nulls mean %.3f p95 %.3f max %.3f | worst p=%.3g (%s Z=%.3f)"
              % (bits, len(per), nz.mean(), np.percentile(nz, 95), nz.max(),
                 worst["p"], worst["key"], worst["Z"]))
        print("          positive control Z=%s, exceeds every null: %s"
              % (ctrl, out["sizes"][str(bits)]["control_exceeds_null_max"]))
        print("          cells above null p95: %d/%d | below null p05: %d/%d"
              % (len(above), len(per), len(below), len(per)))
        print("          mean Z by degree: %s"
              % ", ".join("D%s=%.2f" % (k, v["mean_Z"]) for k, v in by_D.items()))

    # pooled slope of Z against log2(D), z-scored within size so sizes compose
    if rows:
        xs, ys = [], []
        for bits in sizes:
            s = out["sizes"].get(str(bits))
            if not s:
                continue
            zz = np.array([r["Z"] for r in s["cells"]])
            dd = np.array([r["D"] for r in s["cells"]], dtype=float)
            mu, sd = zz.mean(), zz.std(ddof=1)
            if sd > 0:
                xs.append(np.log2(dd))
                ys.append((zz - mu) / sd)
        x = np.concatenate(xs)
        y = np.concatenate(ys)
        n = x.size
        sx = x - x.mean()
        slope = float((sx * y).sum() / (sx * sx).sum())
        resid = y - slope * sx - y.mean()
        se = float(math.sqrt((resid ** 2).sum() / (n - 2) / (sx * sx).sum()))
        out["pooled_slope_Z_vs_log2D"] = {"slope_sd_units_per_doubling": slope,
                                          "stderr": se, "n": n,
                                          "sigma": slope / se if se else None}
        print("\npooled slope of z-scored Z against log2(D): %.4f +- %.4f  (%.2f sigma, n=%d)"
              % (slope, se, slope / se if se else float('nan'), n))

    # verdict
    flagged = [r for b in out["sizes"].values() for r in b["cells"] if r["p"] <= ALPHA]
    sl = out.get("pooled_slope_Z_vs_log2D", {})
    out["flagged_cells"] = flagged
    if flagged:
        out["verdict"] = "CELLS BELOW ALPHA - reproduction on seed 20261218 required"
    elif sl and abs(sl["sigma"]) <= 2.0:
        out["verdict"] = "CLOSED AT THE RANDOM LEVEL"
    else:
        out["verdict"] = "INCONCLUSIVE"
    print("\nalpha = %.4g, cells below alpha: %d" % (ALPHA, len(flagged)))
    print("VERDICT: %s" % out["verdict"])
    json.dump(out, open("summary.json", "w"), indent=1, sort_keys=True)


if __name__ == "__main__":
    main(*sys.argv[1:])
