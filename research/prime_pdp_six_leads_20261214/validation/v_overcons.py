import sys, json
sys.path.insert(0,'/tmp/claude-0/s/445972754893/scratchpad/validator_six')
from v_census import *
def covsets(p,a,b,Bmax):
    """for each B in 1..Bmax return (plain covered, encoder-predicate covered) as sets, incremental"""
    sq=squares(p); byx=curve_points_by_x(p,a,b,sq,p)
    cp=set(); ce=set(); S=[]; prev=[]; out={}
    for Bc in range(1,Bmax+1):
        x=Bc-1; new=[(x,y) for y in byx[x][1]]
        for R in new:
            for s in S:
                t=add(p,a,s,R)
                if t is not None:
                    cp.add(t)
                    if t[0]!=R[0]: ce.add(t)
        for R in new:
            for P in prev: S.append(add(p,a,P,R))
        prev.extend(new)
        out[Bc]=(set(cp),set(ce))
    pts=[(x,y) for x,ys in byx for y in ys]
    return pts,out
res={}
# 1. fixture, all B 1..70: wrongly refuted targets (plain-decomposable but encoder-UNSAT)
pts,o=covsets(4093,3493,1541,70)
wr={B:sorted(set(c[0])-set(c[1])) for B,c in o.items() if set(c[0])-set(c[1])}
res['fixture_wrongly_refuted_by_B_1_70']=wr
print('fixture B=1..70: B values with wrongly-refuted targets:',list(wr.keys()), '(Item C comment says empty set)')
# also x(Q) coincides with a FB abscissa: how many ND targets have x<B at B=20 (the exposed region)?
cp20=o[20][0]; nd20=[q for q in pts if q not in cp20]
print('fixture B=20: plain-ND',len(nd20),'of which x<20:',sum(1 for q in nd20 if q[0]<20))
# 2. targets used by the wave
chk=[('L3 first ladder',[(10,(2,1758)),(20,(5,1985)),(30,(5,1985)),(40,(24,1911)),(50,(708,185)),(57,(2775,1337))]),
     ('L3 controlled',[(B,(2775,1337)) for B in (10,20,30,40,50,57)]),
     ('L4',[(20,(2415,3424))]),
     ('L4 soundness cells',[(20,(2,1758)),(20,(4,1603)),(20,(5,1985)),(20,(6,1512))]),
     ('L5',[(20,q) for q in ((5,1985),(5,2108),(6,1512),(6,2581),(11,1084),(11,3009))])]
pl=set(pts)
for name,cells in chk:
    rows=[]
    for B,q in cells:
        cpB,ceB=o[B]
        fbx={x for x in range(B) if any(True for _ in [0])}  # placeholder
        # FB abscissae present: those x<B with at least one point
        rows.append(dict(B=B,target=q,on_curve=q in pl,x_below_B=q[0]<B,plain=('SAT' if q in cpB else 'UNSAT'),encoder_predicate=('SAT' if q in ceB else 'UNSAT')))
    res[name]=rows
    print(name,[(r['B'],r['target'],'x<B' if r['x_below_B'] else 'x>=B',r['plain'],r['encoder_predicate']) for r in rows])
# 3. prime arm curves (1,1) at B=20
for p in (1021,16381):
    pts_p,op=covsets(p,1,1,20)
    cpB,ceB=op[20]
    wr=sorted(cpB-ceB)
    q=(0,1)
    print('prime arm p=%d curve (1,1) B=20: target (0,1) on curve %s, plain %s, encoder %s; plain-decomposable but encoder-UNSAT targets (all): %d %s'%(p,q in set(pts_p),'SAT' if q in cpB else 'UNSAT','SAT' if q in ceB else 'UNSAT',len(wr),wr[:6]))
    res['prime_arm_%d'%p]=dict(plain='SAT' if q in cpB else 'UNSAT',encoder='SAT' if q in ceB else 'UNSAT',wrongly_refuted=wr)
# 4. p=61 B=12 curve (1,1): Item C documented (11,1),(11,60)
pts61,o61=covsets(61,1,1,12)
print('p=61 (1,1) B=12 wrongly refuted:',sorted(o61[12][0]-o61[12][1]))
json.dump(res,open('/tmp/claude-0/s/445972754893/scratchpad/validator_six/overcons.json','w'),indent=1)
