import subprocess, json, os, re, time
S="/tmp/claude-0/s/445972754893/scratchpad/cadbuild/src/build/cadical"; D="/tmp/claude-0/s/445972754893/scratchpad/bin/drat-trim"
W="/tmp/claude-0/s/445972754893/scratchpad/validator_six/cnf/"
out=[]
for seed in (1,2):
    for tag in ("c_10","c_20","c_30","c_40"):
        cnf=W+tag+".cnf"; drat=W+f"sl_{tag}_{seed}.drat"
        r=subprocess.run(["nice",S,"--binary=false","-q",f"--seed={seed}",cnf,drat],capture_output=True,text=True)
        d=subprocess.run([D,cnf,drat],capture_output=True); txt=d.stdout.decode("latin1").replace("\r","\n")
        l=re.search(r"c (\d+) of (\d+) lemmas in core using (\d+) resolution steps",txt)
        rec=dict(tag=tag,seed=seed,verified=("s VERIFIED" in txt),core_lemmas=int(l.group(1)),steps=int(l.group(3)))
        os.remove(drat); out.append(rec); print(json.dumps(rec),flush=True)
json.dump(out,open("/tmp/claude-0/s/445972754893/scratchpad/validator_six/seed_ladder.json","w"),indent=1)
