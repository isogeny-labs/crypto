import sys, json, random
sys.path.insert(0,'/tmp/claude-0/s/445972754893/scratchpad/validator_six')
from v_census import *

def nd_sets(p,a,b,hi,mode="chord_and_double",fbmode="both"):
    """Yield (B, nd_set, covered_set) for B=1..hi. fbmode='both' is the protocol's factor base
    (both roots per abscissa); 'smaller_only' is a MUTANT that keeps one root only (not negation closed)."""
    sq=squares(p)
    byx=curve_points_by_x(p,a,b,sq,p)
    allpts=[(x,y) for x,ys in byx for y in ys]
    covered=set(); S=[]; prev=[]
    for B in range(1,hi+1):
        x=B-1; ys=byx[x][1] if x<p else []
        if fbmode=="smaller_only" and ys:
            ys=[min(ys)] if min(ys)!=0 else [0]
        new=[(x,y) for y in ys]
        for R in new:
            for s in S:
                if mode=="chord_only" and s==R: continue
                t=add(p,a,s,R)
                if t is not None: covered.add(t)
        for R in new:
            for P in prev: S.append(add(p,a,P,R))
        prev.extend(new)
        yield B, set(allpts)-covered, covered

def check(p,a,b,hi,**kw):
    viol=0; cviol=0; odd=0; rows=0; minrow=None
    for B,nd,cov in nd_sets(p,a,b,hi,**kw):
        rows+=1
        v=sum(1 for (x,y) in nd if (x,(-y)%p) not in nd)
        c=sum(1 for (x,y) in cov if (x,(-y)%p) not in cov)
        selfneg=sum(1 for (x,y) in nd if y==0)
        if (len(nd)-selfneg)%2: odd+=1
        viol+=v; cviol+=c
        if B==10: minrow=(len(nd),selfneg)
    return dict(p=p,a=a,b=b,hi=hi,rows=rows,closure_violations=viol,census_violations=cviol,odd_rows=odd,at_B10=minrow)

if __name__=="__main__":
    out=[]
    # 1) fixture and all 8 panel curves at 4093, widths 1..60 (the protocol's P2a/P2c)
    cur=[(3493,1541)]+panel(4093,8)
    for (a,b) in cur:
        r=check(4093,a,b,60); out.append(r); print('p4093',a,b,r,flush=True)
    json.dump(out,open('l2_mine_main.json','w'),indent=1)
