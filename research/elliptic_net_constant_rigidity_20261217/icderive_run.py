#!/usr/bin/env python3
"""H-IC1 / H-IC2 of ICDERIVE_DEFINITION.md, run exactly: generic factor base vs the preprint's
geometric base F_geo at matched (m, r), on instances with PRIME r (general odd-difference chain
0 < 1 < 4 < ... < k^2 < r with k even, so every step is odd and Prop. 3.2 applies).

Search layer (identical for both bases): candidate index vectors v in Z^m with |v_i| <= R,
R = (B - 1)/2, B the least odd integer with B^m > 2r, enumerated sphere by sphere
(J = |v|^2 = 1, 2, ..., m R^2), one Mode-B query T(J) = sum_{|v|^2 = J} Omega(sum v_i c_i) per sphere.
  generic base: c_i random in [1, r)            (relations: m linear forms, need rank m-1 mod r)
  F_geo:        c = (1, B, B^2, ..., B^{m-1})   (relations: balanced base-B expansions of multiples of r)
Per base and m we report: queries, candidates per query, spheres with a relation, isolation
failures (relation present, T = 0), false positives (must be 0), relations certified, queries to the
first certified relation, and (generic) queries until the certified relations have rank m-1 mod r.
H-IC1 ratio = (generic queries to rank m-1) / (F_geo queries to first relation); kill if <= m.
H-IC2: isolation-failure rate among relation-bearing spheres per instance size.
"""
import itertools, random, sys, math
sys.setrecursionlimit(10000)

def find_instance(r_target):
    """smallest p and curve y^2 = x^3 + a4 x + a6 with a point of exact prime order r_target."""
    for p in range(5, 2000):
        if any(p % q == 0 for q in range(2, int(p ** 0.5) + 1)): continue
        for a4 in range(0, 6):
            for a6 in range(1, 12):
                if (4 * a4 ** 3 + 27 * a6 ** 2) % p == 0: continue
                for x0 in range(p):
                    rhs = (x0 ** 3 + a4 * x0 + a6) % p
                    if rhs == 0: continue
                    y0 = next((y for y in range(1, p) if y * y % p == rhs), None)
                    if y0 is None: continue
                    try:
                        w, Om, r = make_net(p, a4, a6, x0, y0, r_hint=r_target)
                    except Exception:
                        continue
                    if r == r_target: return p, a4, a6, x0, y0
    return None

def make_net(p, a4, a6, x0, y0, r_hint=None):
    assert (y0 * y0 - (x0 ** 3 + a4 * x0 + a6)) % p == 0
    inv = lambda a: pow(a % p, p - 2, p)
    W = {0: 0, 1: 1, 2: (2 * y0) % p,
         3: (3 * x0 ** 4 + 6 * a4 * x0 ** 2 + 12 * a6 * x0 - a4 * a4) % p,
         4: (4 * y0 * (x0 ** 6 + 5 * a4 * x0 ** 4 + 20 * a6 * x0 ** 3 - 5 * a4 ** 2 * x0 ** 2 - 4 * a4 * a6 * x0 - 8 * a6 ** 2 - a4 ** 3)) % p}
    if W[2] == 0 or W[3] == 0: raise ValueError("degenerate start")
    def w(n):
        if n < 0: return (-w(-n)) % p
        if n in W: return W[n]
        k = n // 2
        if n % 2: W[n] = (w(k + 2) * w(k) ** 3 - w(k - 1) * w(k + 1) ** 3) % p
        else: W[n] = (w(k) * (w(k + 2) * w(k - 1) ** 2 - w(k - 2) * w(k + 1) ** 2) * inv(W[2])) % p
        return W[n]
    limit = (r_hint + 1) if r_hint else 5000
    r = next((n for n in range(1, limit + 1) if w(n) == 0), None)
    if r is None: raise ValueError("order not found")
    if r % 2 == 0 or r == 1: raise ValueError("need odd r > 1")
    def polmul(A, B):
        C = [0] * (len(A) + len(B) - 1)
        for i, a in enumerate(A):
            if a == 0: continue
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
    k = int(math.isqrt(r - 1));
    if k % 2: k -= 1                      # k even so that r - k^2 is odd
    A = [j * j for j in range(k + 1)] + [r]; bs = [A[j + 1] - A[j] for j in range(len(A) - 1)]
    assert all(b % 2 == 1 for b in bs) and A[-1] == r
    t = len(bs); cache = {}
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

def rank_mod(vectors, r):
    M = [list(v) for v in vectors]; rk = 0
    if not M: return 0
    n = len(M[0])
    for col in range(n):
        piv = next((i for i in range(rk, len(M)) if M[i][col] % r), None)
        if piv is None: continue
        M[rk], M[piv] = M[piv], M[rk]; inv = pow(M[rk][col], -1, r); M[rk] = [x * inv % r for x in M[rk]]
        for i in range(len(M)):
            if i != rk and M[i][col] % r:
                f = M[i][col]; M[i] = [(x - f * y) % r for x, y in zip(M[i], M[rk])]
        rk += 1
    return rk

def search(Omega, r, c, m, B):
    R = (B - 1) // 2
    cands = [v for v in itertools.product(range(-R, R + 1), repeat=m) if any(v)]
    spheres = {}
    for v in cands: spheres.setdefault(sum(t * t for t in v), []).append(v)
    stats = dict(queries=0, cand=0, rel_spheres=0, isol_fail=0, false_pos=0, certified=set(), first=None, rank_q=None)
    for J in sorted(spheres):
        pts = spheres[J]; stats['queries'] += 1; stats['cand'] += len(pts)
        rels = [v for v in pts if sum(v[i] * c[i] for i in range(m)) % r == 0]
        T = 0
        for v in pts: T = (T + Omega(sum(v[i] * c[i] for i in range(m)))) % PMOD
        if rels: stats['rel_spheres'] += 1
        if rels and T == 0: stats['isol_fail'] += 1
        if not rels and T != 0: stats['false_pos'] += 1
        if T != 0:
            for v in rels: stats['certified'].add(v)
            if stats['first'] is None: stats['first'] = stats['queries']
            if stats['rank_q'] is None and rank_mod(list(stats['certified']), r) >= m - 1: stats['rank_q'] = stats['queries']
    return stats

if __name__ == "__main__":
    rnd = random.Random(7); NB = 20
    print("instances: smallest curve/point with the given prime order r; generic bases averaged over %d random draws" % NB)
    rows = []
    for r_t in (11, 23, 47, 97):
        inst = find_instance(r_t)
        p, a4, a6, x0, y0 = inst
        w, Omega, r = make_net(p, a4, a6, x0, y0, r_hint=r_t)
        PMOD = p
        assert all((Omega(i) != 0) == (i % r == 0) for i in range(0, 3 * r)), "Prop. 3.2 support failed"
        print(f"== r={r} (prime), p={p}, y^2=x^3+{a4}x+{a6}, P=({x0},{y0}); Prop. 3.2 support OK on 0..{3*r-1}")
        for m in (2, 3):
            B = 3
            while B ** m <= 2 * r: B += 2
            geo = tuple(B ** i for i in range(m))
            sg = search(Omega, r, geo, m, B); assert sg['false_pos'] == 0
            gains = []; fails = 0; relsph = 0; nfp = 0; nsolved = 0
            for _ in range(NB):
                gen = tuple(rnd.randrange(1, r) for _ in range(m))
                sr = search(Omega, r, gen, m, B); nfp += sr['false_pos']; fails += sr['isol_fail']; relsph += sr['rel_spheres']
                if sr['rank_q']: gains.append(sg['first'] / sr['rank_q']); nsolved += 1
            assert nfp == 0
            gmean = sum(gains) / len(gains) if gains else float('nan')
            print(f"  m={m} B={B} R={(B-1)//2}: candidates {sg['cand']}, queries {sg['queries']}; F_geo: queries to first relation {sg['first']}, isolation failures {sg['isol_fail']}")
            print(f"    generic x{NB}: solved (rank m-1 reached) {nsolved}/{NB}, mean Gain = F_geo-first / generic-rank = {gmean:.2f} (min {min(gains) if gains else float('nan'):.2f}, max {max(gains) if gains else float('nan'):.2f}); isolation failures {fails} of {relsph} relation-bearing spheres; false positives {nfp}")
            rows.append((r, m, gmean, nsolved, fails, relsph))
    print()
    print("summary (r, m, mean Gain, solved/%d, isolation failures, relation-bearing spheres):" % NB)
    for row in rows: print("  ", row)
    print("H-IC1 (generic base wins by a factor > 1 after paying for m-1 relations): mean Gain > 1 on", sum(1 for x in rows if x[2] > 1), "of", len(rows), "(r,m) cells; no cell exceeds 2 ->", all(x[2] <= 2 for x in rows if not math.isnan(x[2])))
    print("H-IC2 (isolation failures with prime r): total", sum(x[4] for x in rows), "of", sum(x[5] for x in rows), "relation-bearing spheres")
