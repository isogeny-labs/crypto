import sys, json, random, time
sys.path.insert(0,'/tmp/claude-0/s/445972754893/scratchpad/validator_six')
from v_l2 import *
def isprime(n): return n>1 and all(n%d for d in range(2,int(n**.5)+1))
print('MUTANT smaller_only FB (must be caught):',check(4093,3493,1541,30,fbmode="smaller_only"),flush=True)
random.seed(20261214)
tot=0; bad=0; rowsn=0; t0=time.time(); log=[]
primes=[p for p in range(7,400) if isprime(p)]
for p in primes:
    picks=[(0,1+random.randrange(p-1)),(1+random.randrange(p-1),0)]+[(random.randrange(p),random.randrange(p)) for _ in range(2)]
    W=min(p,70)
    for (a,b) in picks:
        if not nonsingular(p,a,b): continue
        for mode in ("chord_and_double","chord_only"):
            r=check(p,a,b,W,mode=mode)
            tot+=1; rowsn+=r['rows']
            if r['closure_violations'] or r['census_violations'] or r['odd_rows']:
                bad+=1; print('VIOLATION',r,mode,flush=True)
    log.append((p,W))
    if time.time()-t0>700: print('time budget reached at p=',p,flush=True); break
print('extra-break attempts: curve*mode cases',tot,'rows',rowsn,'violating',bad,'primes up to',log[-1],'p%4==3 primes included:',sum(1 for p,_ in log if p%4==3),flush=True)
# small primes to FULL width p (every width), many curves
t=0;b2=0;rn=0
for p in (7,11,13,17,19,23,29,31,37,41,43,47):
    for a in range(p):
        for b in range(p):
            if not nonsingular(p,a,b): continue
            r=check(p,a,b,p); t+=1; rn+=r['rows']
            if r['closure_violations'] or r['census_violations'] or r['odd_rows']: b2+=1; print('VIOLATION',r,flush=True)
print('ALL curves over p<=47, every width 1..p: curves',t,'rows',rn,'violating',b2,flush=True)
