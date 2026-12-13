# Independent census for the p=4093 PDP fixture. Written by the validator; shares no code with the study.
import sys, json, itertools
p, a, b = 4093, 3493, 1541
# affine points, by exhaustive scan using a sqrt table (independent of the study's double loop)
sq = {}
for y in range(p):
    sq.setdefault(y*y % p, []).append(y)
pts = []
for x in range(p):
    r = (x**3 + a*x + b) % p
    for y in sq.get(r, []):
        pts.append((x, y))
assert all((y*y - (x**3 + a*x + b)) % p == 0 for x, y in pts)

def add(P, Q):
    """complete affine group law; None is infinity"""
    if P is None: return Q
    if Q is None: return P
    x1, y1 = P; x2, y2 = Q
    if x1 == x2 and (y1 + y2) % p == 0: return None
    if x1 == x2:  # doubling (y1==y2 != 0)
        lam = (3*x1*x1 + a) * pow(2*y1, -1, p) % p
    else:
        lam = (y2 - y1) * pow(x2 - x1, -1, p) % p
    x3 = (lam*lam - x1 - x2) % p
    y3 = (lam*(x1 - x3) - y1) % p
    return (x3, y3)

def neg(P): return None if P is None else (P[0], (-P[1]) % p)

def fb(B): return [q for q in pts if q[0] < B]

def census(B, variant="true"):
    F = fb(B)
    byx = {}
    for q in F: byx.setdefault(q[0], []).append(q)
    xs = sorted(byx)
    reps = {}   # target -> list of triples
    for i, x1 in enumerate(xs):
        for j in range(i+1, len(xs)):
            x2 = xs[j]
            for k in range(j+1, len(xs)):
                x3 = xs[k]
                for P1 in byx[x1]:
                    for P2 in byx[x2]:
                        S = add(P1, P2)   # distinct x => affine, never infinity
                        assert S is not None
                        for P3 in byx[x3]:
                            T = add(S, P3)
                            if T is None: continue
                            if variant == "enc" and T[0] == P3[0] and False: pass
                            reps.setdefault(T, []).append((P1, P2, P3))
    return reps

if __name__ == "__main__":
    print("affine points", len(pts), "group order incl. infinity", len(pts)+1)
