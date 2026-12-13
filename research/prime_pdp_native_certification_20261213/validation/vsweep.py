import json, random, sys
sys.path.insert(0, '.')
from vcensus import *
# group law sanity: closure, associativity, commutativity on random samples; order via a generator
random.seed(1)
S = set(pts)
for _ in range(20000):
    P, Q, R = random.choice(pts), random.choice(pts), random.choice(pts)
    A = add(P, Q); assert A is None or A in S
    assert add(P, Q) == add(Q, P)
    assert add(add(P, Q), R) == add(P, add(Q, R))
# order of the group annihilates a point: N*P = O
N = len(pts) + 1
def mul(k, P):
    R = None; Q = P
    while k:
        if k & 1: R = add(R, Q)
        Q = add(Q, Q); k >>= 1
    return R
assert all(mul(N, random.choice(pts)) is None for _ in range(50))
print("group law sanity ok; N =", N)
rows = {}
for B in range(1, 71):
    reps = census(B)
    nd = [q for q in pts if q not in reps]
    nx = len({q[0] for q in fb(B)})
    rows[B] = dict(B=B, fb=len(fb(B)), fb_x=nx, census_sums=len(reps), nd=len(nd), nd_pts=nd if len(nd) <= 12 else None)
    print(B, rows[B]['fb'], nx, len(reps), len(nd), nd if len(nd) <= 12 else "")
json.dump(rows, open("sweep_B1_70.json", "w"))
