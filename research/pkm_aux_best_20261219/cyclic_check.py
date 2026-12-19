#!/usr/bin/env python3
"""Cyclic refinement of the CM Method-2 curves (post-hoc diagnostic).

The `pkm-smooth-tower cm` output's `smooth_part` is the B-smooth part of the
*order* #E'(F_p). PKM needs a **cyclic** subgroup of order S, which exists
only up to the group exponent. This script samples the exponent of every
class-number-1 CM curve in data/cm_list_<p>.json, computes the 13-smooth part
of the exponent, and for the best cyclic curve finds and verifies an explicit
point Q of exact order S (S*Q = O and (S/q)*Q != O for every prime q | S),
using pure-Python curve arithmetic over F_p.

Output: data/best_cyclic_curves.json
"""
from __future__ import annotations

import json
import math
import pathlib
import random

HERE = pathlib.Path(__file__).resolve().parent
DATA = HERE / "data"
PRIMES = [769, 12289, 786433, 3221225473]
BOUND = 13
SAMPLES = 60


def add(P, Q, p, a):
    if P is None:
        return Q
    if Q is None:
        return P
    x1, y1 = P
    x2, y2 = Q
    if x1 == x2 and (y1 + y2) % p == 0:
        return None
    if P == Q:
        lam = (3 * x1 * x1 + a) * pow(2 * y1, p - 2, p) % p
    else:
        lam = (y2 - y1) * pow(x2 - x1, p - 2, p) % p
    x3 = (lam * lam - x1 - x2) % p
    return (x3, (lam * (x1 - x3) - y1) % p)


def mul(k, P, p, a):
    R = None
    while k:
        if k & 1:
            R = add(R, P, p, a)
        P = add(P, P, p, a)
        k >>= 1
    return R


def sqrtp(v, p):
    if v == 0:
        return 0
    if pow(v, (p - 1) // 2, p) != 1:
        return None
    if p % 4 == 3:
        return pow(v, (p + 1) // 4, p)
    q = p - 1
    s = 0
    while q % 2 == 0:
        q //= 2
        s += 1
    z = 2
    while pow(z, (p - 1) // 2, p) != p - 1:
        z += 1
    m, c, t, r = s, pow(z, q, p), pow(v, q, p), pow(v, (q + 1) // 2, p)
    while t != 1:
        i = 0
        t2 = t
        while t2 != 1:
            t2 = t2 * t2 % p
            i += 1
        b = pow(c, 1 << (m - i - 1), p)
        m = i
        c = b * b % p
        t = t * c % p
        r = r * b % p
    return r


def pf(n):
    fs = []
    d = 2
    while d * d <= n:
        if n % d == 0:
            e = 0
            while n % d == 0:
                n //= d
                e += 1
            fs.append((d, e))
        d += 1 if d == 2 else 2
    if n > 1:
        fs.append((n, 1))
    return fs


def smooth_part(num, bound):
    s = 1
    for q, e in pf(num):
        if q <= bound:
            s *= q ** e
    return s


def random_point(p, a, b, rng):
    for _ in range(60):
        x = rng.randrange(p)
        y = sqrtp((x * x % p * x + a * x + b) % p, p)
        if y is not None:
            return (x, y)
    return None


def point_order(P, n, p, a):
    o = n
    for q, _e in pf(n):
        while o % q == 0 and mul(o // q, P, p, a) is None:
            o //= q
    return o


def find_exact_order_point(p, a, b, n, S, rng):
    for _ in range(400):
        P = random_point(p, a, b, rng)
        if P is None or mul(n, P, p, a) is not None:
            continue
        o = point_order(P, n, p, a)
        if o % S == 0:
            Q = mul(o // S, P, p, a)
            exact = mul(S, Q, p, a) is None and all(
                mul(S // q, Q, p, a) is not None for q, _ in pf(S))
            if exact:
                return {"qx": Q[0], "qy": Q[1], "sample_order": o}
    return None


def main() -> int:
    out = {}
    for p in PRIMES:
        d = json.loads((DATA / f"cm_list_{p}.json").read_text())
        rng = random.Random(5)
        rows = []
        for c in d["curves"]:
            n, a, b = c["order"], c["a"], c["b"]
            fs = pf(n)
            exp = 1
            for _ in range(SAMPLES):
                P = random_point(p, a, b, rng)
                if P is None:
                    continue
                exp = math.lcm(exp, point_order(P, n, p, a))
            rows.append({"D": c["D"], "a": a, "b": b, "order": n,
                         "smooth_part_order": c["smooth_part"],
                         "exponent_sampled": exp,
                         "cyclic_smooth_part": smooth_part(exp, BOUND)})
        rows.sort(key=lambda r: (-r["cyclic_smooth_part"], r["D"]))
        best = rows[0]
        rng2 = random.Random(3)
        proof = find_exact_order_point(p, best["a"], best["b"], best["order"],
                                       best["cyclic_smooth_part"], rng2)
        out[str(p)] = {
            "best_by_cyclic_smooth_part": best,
            "degrees": "factorization of cyclic_smooth_part",
            "degrees_chosen": [],
            "point_of_exact_order_S": proof,
            "top5": rows[:5],
        }
        print(f"p={p}: best cyclic cm {best['cyclic_smooth_part']} (D={best['D']}, order={best['order']}) "
              f"point exact order: {proof is not None}")
    (DATA / "best_cyclic_curves.json").write_text(json.dumps(out, indent=1) + "\n")
    print("wrote data/best_cyclic_curves.json")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())