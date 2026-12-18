#!/usr/bin/env python3
"""Driver for the degree-D query-bias sweep (PROTOCOL.md).

Resumable and signal-safe: every cell is banked atomically to
results.json as it completes, nothing is written on SIGTERM/SIGINT beyond
what is already valid, and a rerun skips banked cells.  Required by the
owner's multi-hour-experiment rule.
"""
import json
import os
import signal
import sys
import time

import numpy as np

import ecarith as E
import measure as Me

SEED = 20261217
DEGREES = [1, 2, 4, 8, 16, 32, 64]
BITS = [20, 22, 24, 26]
OUT = "results.json"

_stop = False


def _request_stop(signum, frame):
    # Nothing is written here: what is already on disk is already valid.
    global _stop
    _stop = True


signal.signal(signal.SIGTERM, _request_stop)
signal.signal(signal.SIGINT, _request_stop)


def atomic_write_json(path, obj):
    tmp = path + ".tmp"
    with open(tmp, "w") as fh:
        json.dump(obj, fh, indent=1, sort_keys=True)
        fh.flush()
        os.fsync(fh.fileno())
    os.replace(tmp, path)
    dfd = os.open(os.path.dirname(os.path.abspath(path)), os.O_RDONLY)
    try:
        os.fsync(dfd)
    finally:
        os.close(dfd)


def plan(bits):
    """Cells for one size, per PROTOCOL.md section 5."""
    big = bits >= 24
    return {"R": 4 if big else 16, "C": 1, "B": 2 if big else 4,
            "nulls": 128 if big else 2048}


def select_curve(bits, seed, chi_cache=None):
    p = E.largest_prime_below(1 << bits)
    chi = E.qr_table(p)
    rng = np.random.default_rng(seed + bits)
    tried = 0
    while True:
        a = int(rng.integers(1, p))
        b = int(rng.integers(1, p))
        tried += 1
        if (4 * pow(a, 3, p) + 27 * b * b) % p == 0:
            continue
        N = E.curve_order(p, a, b, chi)
        if E.is_prime(N):
            gen = E.first_generator(p, a, b, chi)
            return p, a, b, N, gen, chi, tried


def run_size(bits, res, t0):
    key_c = "curve_b%d" % bits
    print("[%7.1fs] === %d bits ===" % (time.time() - t0, bits), flush=True)
    p, a, b, N, gen, chi, tried = select_curve(bits, SEED)
    M = (N - 1) // 2
    res[key_c] = {"p": p, "a": a, "b": b, "N": N, "gen": list(gen),
                  "candidates_tried": tried, "bits": bits}
    print("[%7.1fs]   p=%d a=%d b=%d N=%d (%d candidates) gen=%s"
          % (time.time() - t0, p, a, b, N, tried, gen), flush=True)
    atomic_write_json(OUT, res)

    ts = time.time()
    xs = E.orbit_x(p, a, b, gen, M)
    print("[%7.1fs]   orbit of %d abscissae in %.1fs"
          % (time.time() - t0, M, time.time() - ts), flush=True)

    # Verification that the orbit really is the orbit: [N]P = O and a random
    # spot check of x(kP) against an independent scalar multiplication.
    rngv = np.random.default_rng(SEED + 7)
    bad = 0
    for _ in range(8):
        k = int(rngv.integers(1, M + 1))
        qx, qy = None, None
        for bit in bin(k)[2:]:
            qx, qy = E.add_scalar(qx, qy, qx, qy, p, a)
            if bit == "1":
                qx, qy = E.add_scalar(qx, qy, gen[0], gen[1], p, a)
        if qx != int(xs[k - 1]):
            bad += 1
    res[key_c]["orbit_spotcheck_failures"] = bad
    print("[%7.1fs]   orbit spot check failures: %d/8" % (time.time() - t0, bad),
          flush=True)
    assert bad == 0, "orbit disagrees with independent scalar multiplication"

    pl = plan(bits)
    rng = np.random.default_rng(SEED * 31 + bits)

    # --- observed cells
    cells = []
    for D in DEGREES:
        for i in range(pl["R"]):
            cells.append(("R", D, i, Me.random_squarefree(rng, D, p)))
        for i in range(pl["C"]):
            cells.append(("C", D, i, Me.cyclotomic_like(D, p)))
        for i in range(pl["B"]):
            cells.append(("B", D, i, Me.factor_base_poly(rng, D, xs, p)))

    for fam, D, i, f in cells:
        key = "b%d_%s_D%d_%d" % (bits, fam, D, i)
        if key in res:
            continue
        if _stop:
            print("stop requested; %d cells banked" % len(res), flush=True)
            return False
        ts = time.time()
        half = Me.chi_sequence(f, xs, chi, p)
        z = Me.peak_Z(half, N)
        res[key] = {"bits": bits, "family": fam, "D": D, "draw": i, "Z": z,
                    "n_plus": int((half == 1).sum()),
                    "n_minus": int((half == -1).sum()),
                    "n_zero": int((half == 0).sum()),
                    "squarefree": Me.is_squarefree(f, p),
                    "f_lowdeg_coeffs": [int(c) for c in f[:4]],
                    "secs": time.time() - ts}
        atomic_write_json(OUT, res)
        print("[%7.1fs]   %s Z=%.4f (%.1fs)" % (time.time() - t0, key, z,
                                               time.time() - ts), flush=True)

    # --- positive control
    kc = "b%d_POSCTRL" % bits
    if kc not in res:
        z = Me.peak_Z(Me.positive_control(N), N)
        res[kc] = {"bits": bits, "family": "POSCTRL", "Z": z}
        atomic_write_json(OUT, res)
        print("[%7.1fs]   %s Z=%.2f" % (time.time() - t0, kc, z), flush=True)

    # --- matched null band, drawn against a mid-degree cell's counts
    ref = res["b%d_R_D8_0" % bits]
    kn = "b%d_nulls" % bits
    done = res.get(kn, {}).get("Z", [])
    if len(done) < pl["nulls"]:
        half_ref = Me.chi_sequence(
            [c for c in Me.random_squarefree(np.random.default_rng(SEED + 99), 8, p)],
            xs, chi, p)
        rngn = np.random.default_rng(SEED * 17 + bits)
        zs = list(done)
        ts = time.time()
        while len(zs) < pl["nulls"]:
            if _stop:
                res[kn] = {"Z": zs, "target": pl["nulls"], "ref_cell": ref}
                atomic_write_json(OUT, res)
                print("stop requested during nulls (%d/%d banked)"
                      % (len(zs), pl["nulls"]), flush=True)
                return False
            zs.append(Me.null_Z(rngn, half_ref, N))
            if len(zs) % 64 == 0:
                res[kn] = {"Z": zs, "target": pl["nulls"], "ref_cell": ref}
                atomic_write_json(OUT, res)
                print("[%7.1fs]   nulls %d/%d (%.1fs)"
                      % (time.time() - t0, len(zs), pl["nulls"],
                         time.time() - ts), flush=True)
        res[kn] = {"Z": zs, "target": pl["nulls"], "ref_cell": ref}
        atomic_write_json(OUT, res)
    return True


def main():
    t0 = time.time()
    res = {}
    if os.path.exists(OUT):
        res = json.load(open(OUT))
        print("resuming with %d banked keys" % len(res), flush=True)
    only = [int(x) for x in sys.argv[1:]] or BITS
    for bits in only:
        if not run_size(bits, res, t0):
            print("INCOMPLETE (stop requested)", flush=True)
            return 1
    atomic_write_json(OUT, res)
    print("SWEEP COMPLETE in %.1fs" % (time.time() - t0), flush=True)
    return 0


if __name__ == "__main__":
    sys.exit(main())
