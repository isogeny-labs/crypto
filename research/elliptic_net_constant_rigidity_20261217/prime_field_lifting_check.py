#!/usr/bin/env python3
"""Prime-field check of the Section-7 lifting layer: factor the common denominators of the
Lemma 6.1 weights (the paper's deterministic choice: a nonsingular pivot minor of the final
system, other unknowns zero, common denominator = |det| of that minor) at the smallest
solvable truncation H, for the (A, h) instances of the lab's Stage B.  If every prime factor is
tiny, then for a prime field F_p with p larger than them, p^e || D_w has e = 0, M_0 = p, R = F_p,
and the p-adic lifting of Section 7 is void: the algorithm runs over F_p itself.
"""
import sys
from fractions import Fraction
from math import gcd

def rank1_table(A, B, H):
    tab = {z: [0] * (H + 1) for z in range(B)}
    r = int(H ** 0.5) + 1
    for v in range(-r, r + 1):
        for w in range(-r, r + 1):
            j = v * v + w * w
            if j <= H: tab[(v + A * w) % B][j] += 1
    return tab

def rank_h_rows(A, B, H, h):
    t1 = rank1_table(A, B, H)
    tabs = {(z,): t1[z] for z in range(B)}
    for _ in range(h - 1):
        new = {}
        for z, row in tabs.items():
            for z1 in range(B):
                conv = [0] * (H + 1)
                for i, x in enumerate(row):
                    if x == 0: continue
                    for j, y in enumerate(t1[z1]):
                        if i + j <= H and y: conv[i + j] += x * y
                new[z + (z1,)] = conv
        tabs = new
    seen = {}
    for z, row in tabs.items(): seen.setdefault(tuple(row), z)
    return [list(r) for r in seen]

def solve_basic(rows, ncols):
    """Gaussian elimination over Q on [M | 1]; returns (consistent, pivot columns, basic solution dict)."""
    M = [[Fraction(x) for x in r] + [Fraction(1)] for r in rows]
    piv = []; rk = 0
    for col in range(ncols):
        p = next((i for i in range(rk, len(M)) if M[i][col] != 0), None)
        if p is None: continue
        M[rk], M[p] = M[p], M[rk]; pv = M[rk][col]; M[rk] = [x / pv for x in M[rk]]
        for i in range(len(M)):
            if i != rk and M[i][col] != 0:
                f = M[i][col]; M[i] = [x - f * y for x, y in zip(M[i], M[rk])]
        piv.append(col); rk += 1
    if any(all(x == 0 for x in r[:-1]) and r[-1] != 0 for r in M[rk:]): return False, piv, {}
    sol = {piv[i]: M[i][-1] for i in range(rk)}
    return True, piv, sol

def det_int(rows):
    """exact integer determinant by fraction-free Bareiss."""
    M = [list(r) for r in rows]; n = len(M); prev = 1; sign = 1
    for k in range(n - 1):
        if M[k][k] == 0:
            sw = next((i for i in range(k + 1, n) if M[i][k] != 0), None)
            if sw is None: return 0
            M[k], M[sw] = M[sw], M[k]; sign = -sign
        for i in range(k + 1, n):
            for j in range(k + 1, n):
                M[i][j] = (M[i][j] * M[k][k] - M[i][k] * M[k][j]) // prev
        prev = M[k][k]
    return sign * M[n - 1][n - 1]

def factor(n):
    n = abs(n); f = {}; d = 2
    while d * d <= n:
        while n % d == 0: f[d] = f.get(d, 0) + 1; n //= d
        d += 1 if d == 2 else 2
    if n > 1: f[n] = f.get(n, 0) + 1
    return f

def lcm_den(sol):
    L = 1
    for v in sol.values(): L = L * v.denominator // gcd(L, v.denominator)
    return L

if __name__ == "__main__":
    print("instance: A h B | H_min | #rows x #cols | common denominator (lcm of basic solution) and its factorisation | pivot-minor |det| factorisation")
    maxprime = 1
    for A, h, Hmax in ((2, 1, 40), (2, 2, 70), (2, 3, 110), (4, 1, 60), (4, 2, 120), (6, 1, 120), (6, 2, 260), (4, 3, 300), (8, 1, 300), (10, 1, 500)):
        B = A * A + 1
        found = None
        for H in range(0, Hmax + 1):
            rows = rank_h_rows(A, B, H, h)
            ok, piv, sol = solve_basic(rows, H + 1)
            if ok: found = (H, rows, piv, sol); break
        if not found:
            print(f"A={A} h={h} B={B}: not solvable up to H={Hmax}"); continue
        H, rows, piv, sol = found
        L = lcm_den(sol)
        # pivot minor: rows = first len(piv) independent rows (recompute by selecting rows greedily), columns = piv
        sub = []
        for r in rows:
            cand = sub + [[r[c] for c in piv]]
            if len(cand) <= len(piv) and det_int([row[:len(cand)] for row in cand]) != 0 if len(cand) == len(piv) else True:
                sub = cand
            if len(sub) == len(piv): break
        D = det_int(sub) if len(sub) == len(piv) and len(piv) > 0 else 1
        fL, fD = factor(L), factor(D)
        maxprime = max([maxprime] + list(fL) + list(fD))
        print(f"A={A:2d} h={h} B={B:3d} | H_min={H:3d} | {len(rows):4d} x {H+1:3d} | lcm den = {L} = {fL} | |det minor| = {abs(D)} = {fD}")
    print(f"largest prime dividing any denominator or pivot minor above: {maxprime}")
    print("For a prime field F_p with p > that prime, e = 0 in D_w = p^e D', M_0 = p and R = F_p: the Section 7 lifting is void.")
