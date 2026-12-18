#!/usr/bin/env python3
"""EXP-ENET-ICDERIVE toy: the index-wise (Mode B) relation oracle of ICDERIVE_DEFINITION.md on a
generic factor base, exact over F_p, using the rank-one reduction.

Setting.  E/F_p, P of odd order r, factor base F = ([c_1]P, ..., [c_m]P) with c_i random in [1, r).
The relation lattice is Lambda_F = { v in Z^m : sum v_i c_i = 0 mod r }.  By the change of
variables (4.6) of the preprint the net weight on F at index v equals Omega(sum v_i c_i) times
nonzero units, so the Mode-B batch test on a sphere S(C, J) = { C + x : x in Z^m, |x|^2 = J } is
    T(C, J) = sum_{x : |x|^2 = J} Omega(sum_i (C_i + x_i) c_i)      (in F_p),
nonzero only if S(C, J) meets Lambda_F (Prop. 3.2).  Measured per instance and m:
  * candidates per query  |S(C,J)|,
  * spheres with a relation, and among them the isolation failures (T = 0 although a relation is
    present, i.e. two or more relations on one sphere cancelling in F_p),
  * false positives (T != 0 with no relation) -- must be 0 by Prop. 3.2,
  * queries per relation found, against the rho-like baseline of one group operation per candidate.
The sphere sums are brute-forced: this tests the search layer (Section 4) with a generic base,
not the evaluation machinery (Sections 5-10).
"""
import itertools, random, sys

def make_net(p, a4, a6, x0, y0):
    assert (y0 * y0 - (x0 ** 3 + a4 * x0 + a6)) % p == 0
    inv = lambda a: pow(a % p, p - 2, p)
    W = {0: 0, 1: 1, 2: (2 * y0) % p,
         3: (3 * x0 ** 4 + 6 * a4 * x0 ** 2 + 12 * a6 * x0 - a4 * a4) % p,
         4: (4 * y0 * (x0 ** 6 + 5 * a4 * x0 ** 4 + 20 * a6 * x0 ** 3 - 5 * a4 ** 2 * x0 ** 2 - 4 * a4 * a6 * x0 - 8 * a6 ** 2 - a4 ** 3)) % p}
    def w(n):
        if n < 0: return (-w(-n)) % p
        if n in W: return W[n]
        k = n // 2
        if n % 2: W[n] = (w(k + 2) * w(k) ** 3 - w(k - 1) * w(k + 1) ** 3) % p
        else: W[n] = (w(k) * (w(k + 2) * w(k - 1) ** 2 - w(k - 2) * w(k + 1) ** 2) * inv(W[2])) % p
        return W[n]
    r = next(n for n in range(1, 10 ** 4) if w(n) == 0)
    # division polynomials for the regularised quotient
    def polmul(A, B):
        C = [0] * (len(A) + len(B) - 1)
        for i, a in enumerate(A):
            for j, b in enumerate(B): C[i + j] = (C[i + j] + a * b) % p
        return C
    def poladd(A, B, s=1):
        n = max(len(A), len(B)); A = A + [0] * (n - len(A)); B = B + [0] * (n - len(B))
        return [(a + s * b) % p for a, b in zip(A, B)]
    F = [(4 * a6) % p, (4 * a4) % p, 0, 4]
    P = {0: [0], 1: [1], 2: [1], 3: [(-a4 * a4) % p, (12 * a6) % p, (6 * a4) % p, 0, 3],
         4: [(2 * c) % p for c in (-8 * a6 ** 2 - a4 ** 3, -4 * a4 * a6, -5 * a4 ** 2, 20 * a6, 5 * a4, 0, 1)]}
    def Ppol(k):
        if k in P: return P[k]
        m = k // 2
        if k % 2:
            e = 1 if m % 2 == 0 else 0
            A = polmul(polmul(Ppol(m + 2), polmul(Ppol(m), polmul(Ppol(m), Ppol(m)))), polmul(F, F) if e else [1])
            B = polmul(polmul(Ppol(m - 1), polmul(Ppol(m + 1), polmul(Ppol(m + 1), Ppol(m + 1)))), [1] if e else polmul(F, F))
            P[k] = poladd(A, B, -1)
        else:
            P[k] = polmul(Ppol(m), poladd(polmul(Ppol(m + 2), polmul(Ppol(m - 1), Ppol(m - 1))), polmul(Ppol(m - 2), polmul(Ppol(m + 1), Ppol(m + 1))), -1))
        return P[k]
    def C_reg(b, i):
        lb = (b * b - 1) // 2; c = Ppol(b); X = (x0 * w(i) ** 2 - w(i + 1) * w(i - 1)) % p; W2 = w(i) ** 2 % p
        return sum(c[j] * pow(X, j, p) * pow(W2, lb - j, p) for j in range(lb + 1)) % p
    # chain of squares 0 < 1 < 4 < ... < r (odd differences); r must be a square here (9, 49)
    t = int(round(r ** 0.5)); assert t * t == r
    A = [k * k for k in range(t + 1)]; bs = [A[j + 1] - A[j] for j in range(t)]
    cache = {}
    def Omega(i):
        if i in cache: return cache[i]
        tot = 0
        for j in range(t):
            term = C_reg(bs[j], i) * w((A[j + 1] + A[j]) * i + 2)
            for h in range(t + 1):
                if h not in (j, j + 1): term = term * w(A[h] * i + 1) ** 2
            tot = (tot + term) % p
        cache[i] = tot; return tot
    return w, Omega, r

def sphere_points(m, J, R):
    pts = []
    for x in itertools.product(range(-R, R + 1), repeat=m):
        if sum(t * t for t in x) == J: pts.append(x)
    return pts

def run(name, p, a4, a6, x0, y0, ms, Jmax, Cbox, seed=1):
    w, Omega, r = make_net(p, a4, a6, x0, y0)
    assert all((Omega(i) != 0) == (i % r == 0) for i in range(0, 3 * r)), "Prop. 3.2 fails at toy scale"
    print(f"== {name}: p={p}, r={r}; Prop. 3.2 support check on 0..{3*r-1}: OK")
    rnd = random.Random(seed)
    for m in ms:
        c = [rnd.randrange(1, r) for _ in range(m)]
        R = int(Jmax ** 0.5) + 1
        spheres = {J: sphere_points(m, J, R) for J in range(0, Jmax + 1)}
        n_q = n_rel_spheres = n_isol_fail = n_false_pos = n_rel = n_cand = 0
        found = set()
        for C in itertools.product(range(-Cbox, Cbox + 1), repeat=m):
            for J, pts in spheres.items():
                if not pts: continue
                n_q += 1; n_cand += len(pts)
                rels = [x for x in pts if sum((C[i] + x[i]) * c[i] for i in range(m)) % r == 0]
                T = 0
                for x in pts: T = (T + Omega(sum((C[i] + x[i]) * c[i] for i in range(m)))) % p
                if rels: n_rel_spheres += 1; n_rel += len(rels)
                if rels and T == 0: n_isol_fail += 1
                if not rels and T != 0: n_false_pos += 1
                if T != 0:
                    for x in rels: found.add(tuple(C[i] + x[i] for i in range(m)))
        print(f"  m={m} c={c}: queries {n_q}, candidates/query {n_cand/n_q:.1f}, spheres with a relation {n_rel_spheres} "
              f"({n_rel} relation points), isolation failures {n_isol_fail}, false positives {n_false_pos}, "
              f"distinct relations certified {len(found)}, queries per certified relation {n_q/max(1,len(found)):.2f}, "
              f"rho-like baseline (1 op per candidate) {n_cand}")
        assert n_false_pos == 0

if __name__ == "__main__":
    run("F_13, y^2=x^3+x+1, P=(4,2)", 13, 1, 1, 4, 2, ms=(2, 3), Jmax=8, Cbox=2)
    run("F_47, y^2=x^3+x+8, P=(0,14) (I2 fixture)", 47, 1, 8, 0, 14, ms=(2, 3), Jmax=12, Cbox=3)
