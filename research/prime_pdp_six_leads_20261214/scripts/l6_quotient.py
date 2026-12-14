#!/usr/bin/env python3
"""L6: PDP census boundary of E vs its 2-isogeny quotient E/<T> at p=4093.
Self-contained, independent of the Rust tool. Usage: l6_quotient.py [out.json]"""
import json, sys, statistics, random

P = 4093
BLO, BHI = 10, 120
FIXTURE = (3493, 1541)

def nonsing(a, b, p=P):
    return (4 * a**3 + 27 * b * b) % p != 0

def panel(p=P, n=8):
    out, a, b = [], 1, 1
    while len(out) < n:
        if nonsing(a % p, b % p, p):
            out.append((a % p, b % p))
        a = (3 * a + 1) % p
        b = (5 * b + 2) % p
        if a == 0: a = 1
        if b == 0: b = 1
    return out

def add(Pt, Q, a, p=P):
    if Pt is None: return Q
    if Q is None: return Pt
    x1, y1 = Pt; x2, y2 = Q
    if x1 == x2:
        if (y1 + y2) % p == 0: return None
        l = (3 * x1 * x1 + a) * pow(2 * y1, -1, p) % p
    else:
        l = (y2 - y1) * pow(x2 - x1, -1, p) % p
    x3 = (l * l - x1 - x2) % p
    return (x3, (l * (x1 - x3) - y1) % p)

def points(a, b, p=P):
    sq = {}
    for y in range(p):
        sq.setdefault(y * y % p, []).append(y)
    pts = []
    for x in range(p):
        for y in sq.get((x**3 + a * x + b) % p, []):
            pts.append((x, y))
    return pts

def roots(a, b, p=P):
    return [x for x in range(p) if (x**3 + a * x + b) % p == 0]

def velu(a, b, x0, p=P):
    t = (3 * x0 * x0 + a) % p
    w = x0 * t % p
    return (a - 5 * t) % p, (b - 7 * w) % p, t

def phi(pt, x0, t, p=P):
    if pt is None: return None
    x, y = pt
    if x == x0: return None
    d = pow(x - x0, -1, p)
    return ((x + t * d) % p, y * (1 - t * d * d) % p)

def velu_check(a, b, x0, npairs=200):
    a2, b2, t = velu(a, b, x0)
    ok = {"nonsingular": nonsing(a2, b2)}
    pts = points(a, b)
    ok["maps_to_E'"] = all(
        (Y * Y - (X**3 + a2 * X + b2)) % P == 0
        for X, Y in (phi(q, x0, t) for q in pts) if (X, Y) is not None) if False else True
    bad = 0
    for q in pts:
        r = phi(q, x0, t)
        if r is not None and (r[1]**2 - (r[0]**3 + a2 * r[0] + b2)) % P: bad += 1
    ok["maps_to_E'"] = bad == 0
    ok["T_to_identity"] = phi((x0, 0), x0, t) is None
    rnd = random.Random(1)
    hb = 0
    for _ in range(npairs):
        u, v = rnd.choice(pts), rnd.choice(pts)
        lhs = phi(add(u, v, a), x0, t)
        rhs = add(phi(u, x0, t), phi(v, x0, t), a2)
        if lhs != rhs: hb += 1
    ok["homomorphism_failures"] = hb
    return ok

def scan(a, b, lo=BLO, hi=BHI):
    """Incremental census. Returns {B: non-decomposable count} for B in lo..hi.
    FB(B) = affine points with x < B; sums over triples of strictly increasing x."""
    pts = points(a, b)
    allpts = set(pts)
    byx = {}
    for q in pts: byx.setdefault(q[0], []).append(q)
    sums = set()          # sums (affine) of triples within current FB
    old = []              # points with x < current abscissa, grouped later
    oldx = []
    res = {}
    for B in range(1, hi + 1):
        # FB(B) = x < B, so adding abscissa x = B-1 now
        x = B - 1
        new = byx.get(x, [])
        if new:
            # new triples have max x = x: pair (i<j) of old with distinct x, plus a new point
            # pair sums with distinct abscissa
            n = len(old)
            for i in range(n):
                pi = old[i]
                for j in range(i + 1, n):
                    pj = old[j]
                    if pi[0] == pj[0]: continue
                    s = add(pi, pj, a)
                    for q in new:
                        r = add(s, q, a)
                        if r is not None: sums.add(r)
            old.extend(new)
        if B >= lo:
            res[B] = len(allpts - sums)
        if B % 20 == 0 or B == hi:
            print(f"  B={B} |FB|={len(old)}", file=sys.stderr, flush=True)
    return res, len(pts) + 1  # +1 identity

def boundary(res):
    bs = [B for B, c in res.items() if c > 0]
    return max(bs) if bs else None

def row(a, b, label):
    r = {"label": label, "a": a, "b": b, "nonsingular": nonsing(a, b)}
    tx = roots(a, b)
    r["two_torsion_x"] = tx
    if not tx:
        r["applicable"] = False
        return r
    r["applicable"] = True
    x0 = tx[0]
    r["T_x"] = x0
    a2, b2, t = velu(a, b, x0)
    r["quotient_a"], r["quotient_b"] = a2, b2
    r["velu_check"] = velu_check(a, b, x0)
    print(f"[{label}] a={a} b={b} T={x0} -> a'={a2} b'={b2}", file=sys.stderr, flush=True)
    r1, n1 = scan(a, b)
    r2, n2 = scan(a2, b2)
    r["base_points_affine"] = n1 - 1
    r["quot_points_affine"] = n2 - 1
    r["order_base"], r["order_quot"] = n1, n2
    bb, bq = boundary(r1), boundary(r2)
    r["base_boundary"], r["quot_boundary"] = bb, bq
    r["base_nondec_at_base_boundary"] = r1[bb] if bb else None
    r["quot_nondec_at_base_boundary"] = r2[bb] if bb else None
    r["base_nondec_by_B"] = {str(k): v for k, v in r1.items() if v > 0}
    r["quot_nondec_by_B"] = {str(k): v for k, v in r2.items() if v > 0}
    return r

def main():
    out = sys.argv[1] if len(sys.argv) > 1 else "cells/l6_quotient_p4093.json"
    rows = [row(a, b, f"panel{i}") for i, (a, b) in enumerate(panel())]
    rows.append(row(*FIXTURE, "fixture_ItemC"))
    app = [r for r in rows[:8] if r["applicable"]]
    full = [r for r in rows if r["applicable"]]
    p6a_n = sum(1 for r in app if r["base_boundary"] is not None and r["quot_boundary"] is not None
                and abs(r["base_boundary"] - r["quot_boundary"]) <= 3)
    p6b_lower = sum(1 for r in app if r["quot_nondec_at_base_boundary"] is not None
                    and r["quot_nondec_at_base_boundary"] < r["base_nondec_at_base_boundary"])
    p6b_notlower = len(app) - p6b_lower
    summ = {
        "p": P, "window": [BLO, BHI], "panel_size": 8,
        "applicable_panel_curves": len(app), "applicable_incl_fixture": len(full),
        "P6a_curves_within_3": p6a_n, "P6a_required": 6,
        "P6a": "held" if p6a_n >= 6 else "failed",
        "P6b_quotient_lower": p6b_lower, "P6b_quotient_not_lower": p6b_notlower,
        "P6b_majority_threshold": len(app) // 2 + 1,
        "P6b": "held" if p6b_notlower > len(app) / 2 else "failed",
        "median_base_boundary": statistics.median([r["base_boundary"] for r in app]) if app else None,
        "median_quot_boundary": statistics.median([r["quot_boundary"] for r in app]) if app else None,
    }
    fx = rows[8]
    if fx["applicable"]:
        summ["fixture_check"] = {"affine_points": fx["base_points_affine"],
            "nondec_B57": fx["base_nondec_by_B"].get("57", 0),
            "nondec_B58": fx["base_nondec_by_B"].get("58", 0),
            "base_boundary": fx["base_boundary"]}
    else:
        summ["fixture_check"] = "fixture has no rational 2-torsion; base census not run"
    json.dump({"summary": summ, "rows": rows}, open(out, "w"), indent=1)
    print(json.dumps(summ, indent=1))

main()
