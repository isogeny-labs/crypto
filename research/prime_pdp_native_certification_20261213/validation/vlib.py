# Validator's own library: curve, group law, census, solver driver, witness check. Independent of the study.
import subprocess, os, json, random, re, tempfile
BIN = "/tmp/claude-0/s/445972754893/scratchpad/validator_pdp/target/release/pdp-native-cert"
SOLVER = "/tmp/claude-0/s/445972754893/scratchpad/cadbuild/src/build/cadical"

class Curve:
    def __init__(s, p, a, b):
        s.p, s.a, s.b = p, a % p, b % p
        sq = {}
        for y in range(p): sq.setdefault(y*y % p, []).append(y)
        s.pts = [(x, y) for x in range(p) for y in sq.get((x**3 + s.a*x + s.b) % p, [])]
        s.ptset = set(s.pts)
    def add(s, P, Q):
        p = s.p
        if P is None: return Q
        if Q is None: return P
        x1, y1 = P; x2, y2 = Q
        if x1 == x2 and (y1 + y2) % p == 0: return None
        if x1 == x2: lam = (3*x1*x1 + s.a) * pow(2*y1, -1, p) % p
        else: lam = (y2 - y1) * pow(x2 - x1, -1, p) % p
        x3 = (lam*lam - x1 - x2) % p
        return (x3, (lam*(x1 - x3) - y1) % p)
    def fb(s, B): return [q for q in s.pts if q[0] < B]
    def census(s, B):
        F = s.fb(B); byx = {}
        for q in F: byx.setdefault(q[0], []).append(q)
        xs = sorted(byx); reps = {}
        for i, x1 in enumerate(xs):
            for j in range(i+1, len(xs)):
                for k in range(j+1, len(xs)):
                    for P1 in byx[x1]:
                        for P2 in byx[xs[j]]:
                            S = s.add(P1, P2)
                            for P3 in byx[xs[k]]:
                                T = s.add(S, P3)
                                if T is not None: reps.setdefault(T, []).append((P1, P2, P3))
        return reps

def emit(curve, B, tgt, mul, red, out):
    r = subprocess.run([BIN, "emit", str(curve.p), str(curve.a), str(curve.b), str(B), str(tgt[0]), str(tgt[1]), mul, red, out], capture_output=True, text=True)
    assert r.returncode == 0, r.stderr
    return json.loads(r.stdout)

def solve(cnf, drat=None, cap=900):
    cmd = [SOLVER, "--binary=false", "-q", "-t", str(cap), cnf] + ([drat] if drat else [])
    r = subprocess.run(["nice"] + cmd, capture_output=True, text=True)
    verdict = None; model = {}
    for line in r.stdout.splitlines():
        if line.startswith("s "): verdict = line[2:].strip()
        elif line.startswith("v "):
            for t in line[2:].split():
                l = int(t)
                if l: model[abs(l)] = l > 0
    return r.returncode, verdict, model

def read_witness(vars_json, model):
    v = json.load(open(vars_json))
    def val(word):
        acc = 0
        for i, l in enumerate(word):
            b = model[abs(l)]
            if l < 0: b = not b
            acc |= int(b) << i
        return acc
    return [(val(v["x"][i]), val(v["y"][i])) for i in range(3)]

def check_witness(curve, B, tgt, pts):
    on = all(q in curve.ptset for q in pts)           # on the curve
    inb = all(q[0] < B for q in pts)                  # in the factor base (affine, x < B)
    inc = pts[0][0] < pts[1][0] < pts[2][0]           # strictly increasing x
    S = curve.add(curve.add(pts[0], pts[1]), pts[2])  # exact group law
    S2 = curve.add(curve.add(pts[2], pts[0]), pts[1]) # another association, abelian sanity
    return dict(on_curve=on, in_fb=inb, strictly_increasing=inc, sum=S, sums_to_target=(S == tuple(tgt) and S2 == S))
