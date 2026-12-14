import json, sys, statistics, time
sys.path.insert(0,'/tmp/claude-0/s/445972754893/scratchpad/validator_six')
from v_census import *
CELLS='/tmp/claude-0/s/445972754893/scratchpad/validator_six/src_head/research/prime_pdp_six_leads_20261214/cells/'
cens=json.load(open(CELLS+'l1_boundary_censoring.json'))
allrows=[json.loads(l) for l in open(CELLS+'boundary_rows_all.jsonl')]
scal=json.load(open(CELLS+'l1_boundary_scaling.json'))
windows={1021:(10,120),4093:(10,120),16381:(40,160)}
res={}
mism=[]
t0=time.time()
for p in (1021,4093,16381):
    lo,hi=windows[p]
    pan=panel(p,8)
    # recurrence check against producer's listed (a,b)
    prod=[(r['a'],r['b']) for r in scal['primes'][str(p)]['rows']]
    assert pan==prod, (p,pan,prod)
    sq=squares(p)
    bs=[]; per=[]
    for (a,b) in pan:
        npts,rows=scan(p,a,b,hi,sq)
        bd=boundary(rows,lo,hi)
        # compare with producer's retained rows (censoring file) for this curve
        c=[c for c in cens['curves'] if (c['p'],c['a'],c['b'])==(p,a,b)]
        assert len(c)==1
        c=c[0]
        mine={B:(fb,nd) for B,fb,nd in rows if lo<=B<=hi}
        theirs={r['B']:(r['fb'],r['non_decomposable']) for r in c['rows']}
        diffs=[B for B in mine if mine[B]!=theirs.get(B)]
        zero_in_window=any(nd==0 for B,(fb,nd) in mine.items())
        first_zero=min([B for B,(fb,nd) in mine.items() if nd==0],default=None)
        # monotone?
        nds=[nd for B,fb,nd in rows]
        mono=all(nds[i]>=nds[i+1] for i in range(len(nds)-1))
        per.append(dict(a=a,b=b,npts=npts,mine=bd,theirs=c['boundary_B'],rows_compared=len(mine),row_diffs=len(diffs),first_zero=first_zero,monotone_nonincreasing=mono,producer_affine_points=c.get('affine_points')))
        bs.append(bd)
        if bd!=c['boundary_B'] or diffs: mism.append((p,a,b))
        print(p,a,b,npts,'mine',bd,'theirs',c['boundary_B'],'rowdiffs',len(diffs),'first_zero',first_zero,'mono',mono,flush=True)
    med=statistics.median(bs); spread=(max(bs)-min(bs))/2/med
    res[p]=dict(boundaries=bs,median=med,spread=spread,curves=per)
    print('PRIME',p,sorted(bs),'median',med,'spread',round(spread,4),'t=%.0fs'%(time.time()-t0),flush=True)
json.dump(res,open('/tmp/claude-0/s/445972754893/scratchpad/validator_six/l1_mine.json','w'),indent=1)
print('MISMATCHES',mism)
