import subprocess, json, os, re, sys, time
S="/tmp/claude-0/s/445972754893/scratchpad/cadbuild/src/build/cadical"
D="/tmp/claude-0/s/445972754893/scratchpad/bin/drat-trim"
W="/tmp/claude-0/s/445972754893/scratchpad/validator_six/cnf/"
out=[]
for tag in ("c_50","c_57"):
    for seed in (1,2,3):
        cnf=W+tag+".cnf"; drat=W+f"seed_{tag}_{seed}.drat"
        t0=time.time()
        r=subprocess.run(["nice",S,"--binary=false","-q",f"--seed={seed}",cnf,drat],capture_output=True,text=True)
        ts=time.time()-t0
        v=[l for l in r.stdout.splitlines() if l.startswith("s ")]
        d=subprocess.run([D,cnf,drat],capture_output=True)
        txt=d.stdout.decode("latin1").replace("\r","\n")
        m=re.search(r"c (\d+) of (\d+) clauses in core",txt); l=re.search(r"c (\d+) of (\d+) lemmas in core using (\d+) resolution steps",txt)
        rec=dict(tag=tag,seed=seed,verdict=v,solve_s=round(ts,1),verified=("s VERIFIED" in txt),core_clauses=int(m.group(1)),core_lemmas=int(l.group(1)),resolution_steps=int(l.group(3)))
        os.remove(drat); out.append(rec); print(json.dumps(rec),flush=True)
json.dump(out,open("/tmp/claude-0/s/445972754893/scratchpad/validator_six/seed_noise.json","w"),indent=1)
