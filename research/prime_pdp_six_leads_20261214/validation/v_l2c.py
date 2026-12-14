import sys, json
sys.path.insert(0,'/tmp/claude-0/s/445972754893/scratchpad/validator_six')
from v_l2 import *
import random
# (c) mutation control: factor base NOT closed under negation must be detected
r=check(4093,3493,1541,30,fbmode="smaller_only"); print('MUTANT smaller_only FB:',r)
# (d) try to break the real claim on many other curves/primes/widths up to the full range
random.seed(20261214)
tot=0; bad=0; rowsn=0
cases=[]
for p in (7,11,13,17,19,23,29,31,37,41,43,47,53,59,61,67,71,73,79,83,89,97,101,103,107,109,113,127,131,137,139,149,151,157,163,167,173,179,181,191,193,197,199,211,223,227,229,233,239,241,251,257,263,269,271,277,281,283,293,307,311,313,317,331,337,347,349,353,359,367,373,379,383,389,397,401,409,419,421,431,433,439,443,449,457,461,463,467,479,487,491,499,503,509,521,523,541):
    # every (a,b) with a few random per prime, plus forced j=0 (a=0) and j=1728 (b=0), up to width p (full range)
    picks=[(0,1+random.randrange(p-1)),(1+random.randrange(p-1),0)]+[(random.randrange(p),random.randrange(p)) for _ in range(3)]
    for (a,b) in picks:
        if not nonsingular(p,a,b): continue
        for mode in ("chord_and_double","chord_only"):
            r=check(p,a,b,p,mode=mode)
            tot+=1; rowsn+=r['rows']
            if r['closure_violations'] or r['census_violations'] or r['odd_rows']:
                bad+=1; print('VIOLATION',r,mode)
print('extra-break attempts: curves*modes',tot,'rows',rowsn,'violating',bad)
