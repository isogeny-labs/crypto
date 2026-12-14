import sys, json, os, random, subprocess, time
from concurrent.futures import ThreadPoolExecutor
sys.path.insert(0, '.')
from vlib import *
C = Curve(4093, 3493, 1541); B = 20
cen = C.census(B); FB = C.fb(B)
random.seed(77)
work = "worktriple"; os.makedirs(work, exist_ok=True)
def bits(v, w): return [(v >> i) & 1 for i in range(w)]
def solve_with_units(cnf, vj, triple):
    v = json.load(open(vj)); lines = open(cnf).read().split("\n")
    hdr = lines[0].split(); nv, nc = int(hdr[2]), int(hdr[3])
    units = []
    for i, (x, y) in enumerate(triple):
        for word, val in ((v["x"][i], x), (v["y"][i], y)):
            for k, l in enumerate(word):
                units.append(l if (val >> k) & 1 else -l)
    body = "\n".join(lines[1:]).rstrip("\n")
    tmp = cnf + ".u.cnf"
    open(tmp, "w").write(f"p cnf {nv} {nc + len(units)}\n" + body + "\n" + "".join(f"{u} 0\n" for u in units))
    rc, verdict, model = solve(tmp)
    os.remove(tmp)
    return verdict
def job(Q):
    tag = f"{work}/t_{Q[0]}_{Q[1]}"
    emit(C, B, Q, "cs", "foldc", tag + ".cnf")
    vj = tag + ".cnf.vars.json"
    rng = random.Random(hash(Q) & 0xffff)
    out = {"Q": Q, "valid": [], "swapped": [], "wrong": []}
    for rep in cen[Q]:
        out["valid"].append(solve_with_units(tag + ".cnf", vj, rep))
        out["swapped"].append(solve_with_units(tag + ".cnf", vj, (rep[1], rep[0], rep[2])))
    # a random ordered wrong triple
    while True:
        t = sorted(rng.sample(FB, 3))
        if t[0][0] < t[1][0] < t[2][0] and tuple(t) not in cen[Q]:
            s = C.add(C.add(t[0], t[1]), t[2])
            if s != Q: break
    out["wrong"].append(solve_with_units(tag + ".cnf", vj, tuple(t)))
    # a random out-of-factor-base triple (x >= B)
    off = [q for q in C.pts if q[0] >= B]
    out["wrong"].append(solve_with_units(tag + ".cnf", vj, (rng.choice(FB), rng.choice(off), rng.choice(off))))
    os.remove(tag + ".cnf"); os.remove(vj)
    return out
t0 = time.time()
Qs = sorted(cen)
with ThreadPoolExecutor(3) as ex: res = list(ex.map(job, Qs))
v_ok = sum(1 for r in res for s in r["valid"] if s == "SATISFIABLE"); v_all = sum(len(r["valid"]) for r in res)
s_ok = sum(1 for r in res for s in r["swapped"] if s == "UNSATISFIABLE"); s_all = sum(len(r["swapped"]) for r in res)
w_ok = sum(1 for r in res for s in r["wrong"] if s == "UNSATISFIABLE"); w_all = sum(len(r["wrong"]) for r in res)
print(f"targets {len(Qs)} (all census-decomposable at p=4093 B=20): valid triple accepted {v_ok}/{v_all}; same triple with the first two swapped (order violated) rejected {s_ok}/{s_all}; wrong triples rejected {w_ok}/{w_all}; {time.time()-t0:.0f}s")
bad = [r for r in res if any(s != "SATISFIABLE" for s in r["valid"]) or any(s != "UNSATISFIABLE" for s in r["swapped"] + r["wrong"])]
print("failures:", bad[:5])
