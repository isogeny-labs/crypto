import sys, json, subprocess, os, re, time, math
sys.path.insert(0,'/tmp/claude-0/s/445972754893/scratchpad/validator_six')
from v_census import *
T='/tmp/claude-0/s/445972754893/scratchpad/validator_six/src_head/research/prime_pdp_six_leads_20261214/tool/target/release/pdp-six-leads'
S="/tmp/claude-0/s/445972754893/scratchpad/cadbuild/src/build/cadical"; D="/tmp/claude-0/s/445972754893/scratchpad/bin/drat-trim"
W='/tmp/claude-0/s/445972754893/scratchpad/validator_six/cnf/'
def covered(p,a,b,B):
    sq=squares(p); byx=curve_points_by_x(p,a,b,sq,B)
    cp=set(); ce=set(); Sx=[]; prev=[]
    for Bc in range(1,B+1):
        x=Bc-1; new=[(x,y) for y in byx[x][1]]
        for R in new:
            for s in Sx:
                t=add(p,a,s,R)
                if t is not None:
                    cp.add(t)
                    if t[0]!=R[0]: ce.add(t)
        for R in new:
            for P in prev: Sx.append(add(p,a,P,R))
        prev.extend(new)
    return cp,ce
res=[]
for p in (1021,4093,16381,65521):
    cp,ce=covered(p,1,1,20)
    q=(0,1)
    info=dict(p=p,census_plain='SAT' if q in cp else 'UNSAT',encoder_predicate='SAT' if q in ce else 'UNSAT',wrongly_refuted=len(cp-ce))
    tag=f'm_{p}'
    d=json.loads(subprocess.run([T,'emit',str(p),'1','1','20','0','1','cs','foldc',W+tag+'.cnf'],capture_output=True,text=True,check=True).stdout)
    info['clauses']=d['clauses']
    for seed in (0,1,2):
        drat=W+f'{tag}_{seed}.drat'
        t0=time.time()
        r=subprocess.run(['nice',S,'--binary=false','-q']+([f'--seed={seed}'] if seed else [])+['-t','600',W+tag+'.cnf',drat],capture_output=True,text=True)
        ts=time.time()-t0
        v=[l for l in r.stdout.splitlines() if l.startswith('s ')]
        if not v or 'UNSAT' not in v[0]: info[f'seed{seed}']=dict(verdict=v,solve_s=round(ts,1)); continue
        dd=subprocess.run([D,W+tag+'.cnf',drat],capture_output=True); txt=dd.stdout.decode('latin1').replace('\r','\n')
        l=re.search(r'c (\d+) of (\d+) lemmas in core using (\d+) resolution steps',txt)
        info[f'seed{seed}']=dict(solve_s=round(ts,1),verified='s VERIFIED' in txt,core_lemmas=int(l.group(1)),steps=int(l.group(3)))
        os.remove(drat)
    res.append(info); print(json.dumps(info),flush=True)
def slope(xs,ys):
    mx=sum(xs)/len(xs); my=sum(ys)/len(ys); return sum((x-mx)*(y-my) for x,y in zip(xs,ys))/sum((x-mx)**2 for x in xs)
for seed in (0,1,2):
    ok=[r for r in res if f'seed{seed}' in r and 'steps' in r[f'seed{seed}']]
    ps=[r['p'] for r in ok]
    st=[r[f'seed{seed}']['steps'] for r in ok]
    print('seed',seed,'primes',ps,'steps',st,'LS exponent steps~p^e (3 primes 1021,4093,16381):',round(slope([math.log(p) for p in ps[:3]],[math.log(s) for s in st[:3]]),3),'(4 primes):',round(slope([math.log(p) for p in ps],[math.log(s) for s in st]),3) if len(ps)==4 else None,flush=True)
json.dump(res,open('/tmp/claude-0/s/445972754893/scratchpad/validator_six/matched_prime_arm.json','w'),indent=1)
