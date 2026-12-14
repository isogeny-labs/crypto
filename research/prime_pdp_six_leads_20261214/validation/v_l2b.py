import sys, json
sys.path.insert(0,'/tmp/claude-0/s/445972754893/scratchpad/validator_six')
from v_l2 import *
CELLS='/tmp/claude-0/s/445972754893/scratchpad/validator_six/src_head/research/prime_pdp_six_leads_20261214/cells/'
# (a) per-row counts vs producer's rows
fx=json.load(open(CELLS+'symmetry_p4093_fixture.json'))
panel_rows=[json.loads(l) for l in open(CELLS+'symmetry_p4093_panel.jsonl')]
def mine_rows(p,a,b,hi):
    out=[]
    for B,nd,cov in nd_sets(p,a,b,hi):
        out.append((B,len(nd),sum(1 for q in nd if q[1]==0)))
    return out
cmp=[]
for rec in [fx]+panel_rows:
    m=mine_rows(rec['p'],rec['a'],rec['b'],60)
    theirs=[(r['B'],r['non_decomposable'],r['self_negative_non_decomposable']) for r in rec['rows']]
    cmp.append((rec['a'],rec['b'],m==theirs,len(theirs)))
print('per-row nd/self-negative counts equal to producer rows:',cmp)
# producer's closure fields: all zero & parity true?
allr=[r for rec in [fx]+panel_rows for r in rec['rows']]
print('producer rows',len(allr),'viol',sum(r['negation_closure_violations'] for r in allr),'cviol',sum(r['census_closure_violations'] for r in allr),'parity_all_true',all(r['parity_even'] for r in allr))
# (b) the 2-torsion explanation at B=10 on the fixture
p,a,b=4093,3493,1541
roots=[x for x in range(p) if (x**3+a*x+b)%p==0]
print('fixture 2-torsion abscissae',roots,'(count',len(roots),')')
