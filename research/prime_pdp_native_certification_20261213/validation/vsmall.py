import sys, json, os, time, itertools
from concurrent.futures import ThreadPoolExecutor
sys.path.insert(0, '.')
from vlib import *
work = "worksmall"; os.makedirs(work, exist_ok=True)
curves = [(61, 1, 1), (61, 3, 7), (29, 1, 1), (509, 2, 5)]
Bs = {61: [4, 6, 8, 10, 12, 16, 20, 25, 30, 40, 50, 61], 29: [3, 4, 6, 8, 10, 14, 20, 29], 509: [20, 40]}
encs = list(itertools.product(["sb", "cs"], ["div", "foldc"]))
tot = dict(cells=0, sat=0, unsat=0, bad=[], badwit=[])
def job(a):
    C, B, q, mul, red, want = a
    tag = f"{work}/{C.p}_{C.a}_{C.b}_{B}_{q[0]}_{q[1]}_{mul}_{red}"
    emit(C, B, q, mul, red, tag + ".cnf")
    rc, verdict, model = solve(tag + ".cnf")
    ok = (verdict == want)
    wc = None
    if verdict == "SATISFIABLE":
        pts = read_witness(tag + ".cnf.vars.json", model)
        wc = check_witness(C, B, q, pts)
    os.remove(tag + ".cnf"); os.remove(tag + ".cnf.vars.json")
    return (C.p, C.a, C.b, B, q, mul, red, want, verdict, ok, wc)
t0 = time.time()
for (p, a, b) in curves:
    C = Curve(p, a, b)
    for B in Bs.get(p, [20]):
        cen = C.census(B)
        encl = encs if p != 509 else [("cs", "foldc")]
        targets = C.pts if p != 509 else __import__("random").Random(5).sample(C.pts, 60)
        jobs = [(C, B, q, m, r, "SATISFIABLE" if q in cen else "UNSATISFIABLE") for q in targets for (m, r) in encl]
        with ThreadPoolExecutor(3) as ex:
            res = list(ex.map(job, jobs))
        nsat = sum(1 for r in res if r[7] == "SATISFIABLE"); nuns = len(res) - nsat
        bad = [r for r in res if not r[9]]
        badw = [r for r in res if r[10] and not all(v for k, v in r[10].items() if k != "sum")]
        tot["cells"] += len(res); tot["sat"] += nsat; tot["unsat"] += nuns; tot["bad"] += bad; tot["badwit"] += badw
        print(f"p={p} a={a} b={b} B={B}: |FB|={len(C.fb(B))} targets={len(targets)} cells={len(res)} (census-SAT {nsat}, census-UNSAT {nuns}) disagreements={len(bad)} bad_witnesses={len(badw)}  [{time.time()-t0:.0f}s]", flush=True)
        for r in bad[:5]: print("   DISAGREE", r, flush=True)
print("TOTAL cells", tot["cells"], "SAT", tot["sat"], "UNSAT", tot["unsat"], "disagreements", len(tot["bad"]), "bad witnesses", len(tot["badwit"]))
