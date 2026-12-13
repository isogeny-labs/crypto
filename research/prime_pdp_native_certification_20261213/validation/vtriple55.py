import sys, json, os, random, time
from concurrent.futures import ThreadPoolExecutor
sys.path.insert(0, '.')
from vlib import *
from vtriple_lib import solve_with_units
C = Curve(4093, 3493, 1541); B = 55
FB = C.fb(B)
rng = random.Random(55)
work = "worktriple55"; os.makedirs(work, exist_ok=True)
def rand_triple(force_high=False):
    while True:
        t = sorted(rng.sample(FB, 3))
        if not (t[0][0] < t[1][0] < t[2][0]): continue
        if force_high and t[2][0] < 50: continue
        return tuple(t)
jobs = []
for i in range(450): jobs.append((rand_triple(False), "ok"))
for i in range(150): jobs.append((rand_triple(True), "ok"))
for i in range(300): jobs.append((rand_triple(i % 2 == 0), "wrongtarget"))
def job(a):
    t, kind = a
    S = C.add(C.add(t[0], t[1]), t[2])
    assert S is not None
    Q = S
    if kind == "wrongtarget":
        Q = rng.choice([q for q in C.pts if q != S])
    tag = f"{work}/t_{abs(hash((t, kind))) % 10**9}"
    emit(C, B, Q, "cs", "foldc", tag + ".cnf")
    v = solve_with_units(tag + ".cnf", tag + ".cnf.vars.json", t)
    os.remove(tag + ".cnf"); os.remove(tag + ".cnf.vars.json")
    want = "SATISFIABLE" if kind == "ok" else "UNSATISFIABLE"
    return (kind, v == want, t, Q)
t0 = time.time()
with ThreadPoolExecutor(3) as ex: res = list(ex.map(job, jobs))
for kind in ("ok", "wrongtarget"):
    r = [x for x in res if x[0] == kind]
    print(f"B=55 {kind}: {sum(1 for x in r if x[1])}/{len(r)} as expected")
print("failures", [x for x in res if not x[1]][:5], f"{time.time()-t0:.0f}s")
