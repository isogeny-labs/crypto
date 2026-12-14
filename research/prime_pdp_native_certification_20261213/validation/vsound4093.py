import sys, json, random, os, time
from concurrent.futures import ThreadPoolExecutor
sys.path.insert(0, '.')
from vlib import *
C = Curve(4093, 3493, 1541)
assert len(C.pts) == 4123
random.seed(20261213)
work = "work4093"; os.makedirs(work, exist_ok=True)
plans = {}
cen = {B: C.census(B) for B in (20, 45, 50, 52, 53, 57)}
def nd(B): return [q for q in C.pts if q not in cen[B]]
def sat(B): return sorted(cen[B])
# ---- B = 20
B = 20
sat_sample = random.sample([q for q in sat(B) if q[0] >= B], 6) + random.sample([q for q in sat(B) if q[0] < B], 4)
one_rep = [q for q in sat(B) if len(cen[B][q]) == 1]
sat_sample += random.sample(one_rep, 4)
nd_sample = random.sample([q for q in nd(B) if q[0] >= B], 10) + random.sample([q for q in nd(B) if q[0] < B], 4) + [(2415, 3424)]
plans[20] = [(q, "SATISFIABLE") for q in sat_sample] + [(q, "UNSATISFIABLE") for q in nd_sample]
# ---- B = 50: all 12 nd; SAT: decomposable at 50 but nd at 45 (needs x in 45..49), fewest reps first
B = 50
hard = sorted([q for q in sat(B) if q not in cen[45]], key=lambda q: (len(cen[B][q]), q))
plans[50] = [(q, "UNSATISFIABLE") for q in nd(50)] + [(q, "SATISFIABLE") for q in hard[:6] + random.sample(hard[6:], 6)]
# ---- B = 57 (true census boundary): the 2 nd cells; SAT: the 10 targets nd at 52 but decomposable at 53+
B = 57
newly = [q for q in nd(52) if q in cen[57]]
plans[57] = [(q, "UNSATISFIABLE") for q in nd(57)] + [(q, "SATISFIABLE") for q in newly]
print({B: (sum(1 for _, v in pl if v == "SATISFIABLE"), sum(1 for _, v in pl if v == "UNSATISFIABLE")) for B, pl in plans.items()}, flush=True)

def job(args):
    B, q, want = args
    tag = f"{work}/B{B}_{q[0]}_{q[1]}"
    info = emit(C, B, q, "cs", "foldc", tag + ".cnf")
    t0 = time.time()
    rc, verdict, model = solve(tag + ".cnf")
    dt = time.time() - t0
    rec = dict(B=B, target=q, census=want, solver=verdict, rc=rc, agree=(verdict == want), solve_s=round(dt, 1), reps=len(cen[B].get(q, [])))
    if verdict == "SATISFIABLE":
        pts = read_witness(tag + ".cnf.vars.json", model)
        rec["witness"] = pts; rec["witness_check"] = check_witness(C, B, q, pts)
    os.remove(tag + ".cnf")
    return rec
jobs = [(B, q, want) for B in plans for (q, want) in plans[B]]
out = []
with ThreadPoolExecutor(4) as ex:
    for r in ex.map(job, jobs):
        out.append(r)
        print(json.dumps(r), flush=True)
json.dump(out, open("soundness_p4093.json", "w"), indent=1)
bad = [r for r in out if not r["agree"]]
badw = [r for r in out if r.get("witness_check") and not all(v for k, v in r["witness_check"].items() if k != "sum")]
print("TOTAL", len(out), "disagreements", len(bad), "bad witnesses", len(badw))
