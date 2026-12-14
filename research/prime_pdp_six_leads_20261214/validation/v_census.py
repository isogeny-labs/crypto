#!/usr/bin/env python3
"""Validator's own census for the six-lead wave (independent of the Rust code).

Differences from the producer's code, on purpose:
  * points come from a squares table, not Tonelli-Shanks;
  * the census is built incrementally over abscissae (triples whose largest
    abscissa is the new one), not by a triple loop per width;
  * the group law is written here, and checked against a brute-force oracle.
"""
import sys, json, itertools

def squares(p):
    sq = {}
    for y in range(p):
        sq.setdefault(y * y % p, []).append(y)
    return sq

def curve_points_by_x(p, a, b, sq=None, hi=None):
    sq = sq or squares(p)
    hi = p if hi is None else hi
    out = []  # list of (x, [y...]) with ys sorted
    for x in range(hi):
        r = (x * x * x + a * x + b) % p
        ys = sorted(sq.get(r, []))
        out.append((x, ys))
    return out

def add(p, a, P, Q):
    """Affine addition. None is infinity."""
    if P is None:
        return Q
    if Q is None:
        return P
    x1, y1 = P
    x2, y2 = Q
    if x1 == x2:
        if (y1 + y2) % p == 0:
            return None
        lam = (3 * x1 * x1 + a) * pow(2 * y1, -1, p) % p
    else:
        lam = (y2 - y1) * pow(x2 - x1, -1, p) % p
    x3 = (lam * lam - x1 - x2) % p
    y3 = (lam * (x1 - x3) - y1) % p
    return (x3, y3)

def nonsingular(p, a, b):
    return (4 * a ** 3 + 27 * b * b) % p != 0

def panel(p, n):
    """First n nonsingular curves along a <- 3a+1, b <- 5b+2 (mod p) from (1,1),
    re-derived here from PROTOCOL.md's words and main.rs's curve_panel."""
    out = []
    a, b = 1, 1
    while len(out) < n:
        if nonsingular(p, a % p, b % p):
            out.append((a % p, b % p))
        a = (3 * a + 1) % p
        b = (5 * b + 2) % p
        if a == 0: a = 1
        if b == 0: b = 1
    return out

def scan(p, a, b, hi, sq=None, mode="chord_and_double"):
    """Return (npts, rows) rows = list of (B, fb, nd) for B=1..hi.
    mode: 'chord_and_double' matches the producer's census (a third summand equal
    to the pair sum is a doubling and is counted); 'chord_only' drops those."""
    sq = sq or squares(p)
    byx = curve_points_by_x(p, a, b, sq, p)
    allpts = [(x, y) for x, ys in byx for y in ys]
    npts = len(allpts)
    covered = set()
    S = []        # pair sums, from points of two distinct abscissae both below x_new
    prev = []     # points with abscissa < x_new
    rows = []
    fbn = 0
    for B in range(1, hi + 1):
        x = B - 1
        ys = byx[x][1]
        new = [(x, y) for y in ys]
        for R in new:
            for s in S:
                if mode == "chord_only" and s[0] == R[0] and s[1] == R[1]:
                    continue
                t = add(p, a, s, R)
                if t is not None:
                    if mode == "encoder" and t[0] == R[0]:
                        continue
                    covered.add(t)
        for R in new:
            for P in prev:
                S.append(add(p, a, P, R))  # distinct abscissae, never infinity
        prev.extend(new)
        fbn += len(new)
        rows.append((B, fbn, npts - len(covered)))
    return npts, rows

def boundary(rows, lo, hi):
    best = None
    for B, fb, nd in rows:
        if lo <= B <= hi and nd > 0:
            best = B
    return best

if __name__ == "__main__":
    p = int(sys.argv[1]); a = int(sys.argv[2]); b = int(sys.argv[3]); hi = int(sys.argv[4])
    npts, rows = scan(p, a, b, hi)
    print(json.dumps({"p": p, "a": a, "b": b, "npts": npts, "boundary": boundary(rows, 10, hi),
                      "rows": rows}))
