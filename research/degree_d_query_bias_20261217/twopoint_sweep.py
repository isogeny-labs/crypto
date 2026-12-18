#!/usr/bin/env python3
"""t = 2 sweep: zero counts against the Bezout ceiling, and Z against c.

Answers the question the multiplier-invariance lemma localises: with t = 1
provably safe, does a two-point degree-D test with multiplier c do better?
Bezout permits D*c^2 intersections with the correspondence curve; this
measures how many are actually realised by F_p-rational orbit points.
"""
import json
import os
import sys
import time

import numpy as np

import ecarith as E
import measure as Me
import sweep as S
import twopoint as T

OUT = "twopoint_results.json"
DEGREES = [1, 2, 4, 8, 16]
DRAWS = 32


def main():
    bits = int(sys.argv[1]) if len(sys.argv) > 1 else 20
    t0 = time.time()
    p, a, b, N, gen, chi, _ = S.select_curve(bits, S.SEED)
    M = (N - 1) // 2
    xs = E.orbit_x(p, a, b, gen, M)
    isq = int(np.sqrt(N))
    CS = [1, 2, 3, 11, 1021, 1 << 15, isq, (N - 1) // 2]
    print("curve p=%d N=%d  multipliers=%s" % (p, N, CS), flush=True)

    res = {"curve": {"p": p, "a": a, "b": b, "N": N, "bits": bits},
           "degrees": DEGREES, "multipliers": CS, "draws": DRAWS, "cells": {}}
    rng = np.random.default_rng(S.SEED * 7 + bits)
    for D in DEGREES:
        for c in CS:
            for fam, maker in (("R", T.bivariate_random), ("L", T.bivariate_lines)):
                zc = []
                for _ in range(DRAWS):
                    f = maker(rng, D, p)
                    u, v = T.pair_values(xs, c, N)
                    val = T.bivariate_eval(f, u, v, p)
                    zc.append(int((val == 0).sum()))
                key = "D%d_c%d_%s" % (D, c, fam)
                res["cells"][key] = {
                    "D": D, "c": c, "family": fam,
                    "zeros_mean": float(np.mean(zc)),
                    "zeros_max": int(max(zc)),
                    "zeros_total": int(sum(zc)),
                    "bezout_ceiling": D * c * c,
                    "half_range": M,
                }
                print("[%6.1fs] D=%-3d c=%-10d %s zeros mean=%.2f max=%d  bezout=%d"
                      % (time.time() - t0, D, c, fam, np.mean(zc), max(zc),
                         D * c * c), flush=True)
    json.dump(res, open(OUT, "w"), indent=1, sort_keys=True)
    print("TWOPOINT SWEEP COMPLETE in %.1fs" % (time.time() - t0), flush=True)


if __name__ == "__main__":
    main()
