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
for p in (1021,4093,16381):
    cp,ce=covered(p,1,1,20)
    sq=squares(p); pts=[(x,y) for x,ys in curve_points_by_x(p,1,1,sq,p) for y in ys]
    nd=[q for q in pts if q not in cp and q[0]>=20][:3]
    for q in nd:
        tag=f'mm_{p}_{q[0]}_{q[1]}'
        d=json.loads(subprocess.run([T,'emit',str(p),'1','1','20',str(q[0]),str(q[1]),'cs','foldc',W+tag+'.cnf'],capture_output=True,text=True,check=True).stdout)
        drat=W+tag+'.drat'
        r=subprocess.run(['nice',S,'--binary=false','-q','-t','600',W+tag+'.cnf',drat],capture_output=True,text=True)
        v=[l for l in r.stdout.splitlines() if l.startswith('s ')]
        dd=subprocess.run([D,W+tag+'.cnf',drat],capture_output=True); txt=dd.stdout.decode('latin1').replace('\r','\n')
        l=re.search(r'c (\d+) of (\d+) lemmas in core using (\d+) resolution steps',txt)
        rec=dict(p=p,target=q,clauses=d['clauses'],verdict=v,verified='s VERIFIED' in txt,core_lemmas=int(l.group(1)),steps=int(l.group(3)),enc_pred_agrees=(q not in ce))
        os.remove(drat); res.append(rec); print(json.dumps(rec),flush=True)
json.dump(res,open('/tmp/claude-0/s/445972754893/scratchpad/validator_six/matched2.json','w'),indent=1)
