import subprocess, sys, time, resource, os, json, re
S="/tmp/claude-0/s/445972754893/scratchpad/cadbuild/src/build/cadical"
D="/tmp/claude-0/s/445972754893/scratchpad/bin/drat-trim"
W="/tmp/claude-0/s/445972754893/scratchpad/validator_six/cnf/"
def run(cmd,outf):
    r0=resource.getrusage(resource.RUSAGE_CHILDREN); t0=time.perf_counter()
    with open(outf,"wb") as fo: rc=subprocess.run(cmd,stdout=fo,stderr=subprocess.STDOUT).returncode
    t1=time.perf_counter(); r1=resource.getrusage(resource.RUSAGE_CHILDREN)
    return rc,t1-t0,(r1.ru_utime-r0.ru_utime)+(r1.ru_stime-r0.ru_stime)
def stat(txt,key):
    m=re.search(r"c "+key+r":\s+(\d+)",txt); return int(m.group(1)) if m else None
def cell(tag,check=True,core=False,cap=1800):
    cnf=W+tag+".cnf"; drat=W+tag+".drat"
    rc,wall,cpu=run(["nice",S,"--binary=false","-t",str(cap),cnf,drat],W+tag+".solver.out")
    out=open(W+tag+".solver.out").read()
    res=dict(tag=tag,solver_rc=rc,wall_s=round(wall,2),cpu_s=round(cpu,2),verdict=[l for l in out.splitlines() if l.startswith("s ")],
             conflicts=stat(out,"conflicts"),decisions=stat(out,"decisions"),propagations=stat(out,"propagations"),
             drat_bytes=os.path.getsize(drat) if os.path.exists(drat) else None)
    if res["conflicts"]: res["props_per_conflict"]=round(res["propagations"]/res["conflicts"],1)
    if rc==20 and check:
        cmd=[D,cnf,drat]+(["-c",W+tag+".core"] if core else [])
        rc2,wall2,cpu2=run(cmd,W+tag+".dt.out")
        txt=open(W+tag+".dt.out","rb").read().decode("latin1").replace("\r","\n")
        res["checker_rc"]=rc2; res["checker_s"]=round(wall2,2)
        res["checker_lines"]=[l for l in txt.splitlines() if (l.startswith("s ") or "of" in l and "core" in l or "verification time" in l or "RAT" in l)  and "WARNING" not in l]
    if os.path.exists(drat): os.remove(drat)
    print(json.dumps(res),flush=True)
if __name__=="__main__":
    order=sys.argv[1:]
    for t in order:
        core = t.startswith("l5_")
        cell(t,core=core)
