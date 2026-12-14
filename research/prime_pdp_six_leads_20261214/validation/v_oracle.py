import itertools, random
from v_census import *
# brute-force oracle: literal triple loop over a literal point list (no incremental trick)
def brute(p,a,b,B):
    pts=[(x,y) for x in range(p) for y in range(p) if (y*y-(x**3+a*x+b))%p==0]
    fb=[q for q in pts if q[0]<B]
    cov=set()
    for P1 in fb:
        for P2 in fb:
            if P2[0]<=P1[0]: continue
            for P3 in fb:
                if P3[0]<=P2[0]: continue
                s=add(p,a,add(p,a,P1,P2),P3)
                if s is not None: cov.add(s)
    return len(pts), len(fb), len(pts)-len(cov)
random.seed(1)
bad=0; n=0
for p in (101,211,307,509):
    for _ in range(3):
        while True:
            a=random.randrange(p); b=random.randrange(p)
            if nonsingular(p,a,b): break
        npts,rows=scan(p,a,b,40)
        for B in (3,7,12,19,26,33,40):
            r=[r for r in rows if r[0]==B][0]
            o=brute(p,a,b,B)
            n+=1
            if (npts,r[1],r[2])!=o: bad+=1; print("MISMATCH",p,a,b,B,(npts,)+r[1:],o)
print("oracle comparisons",n,"mismatches",bad)
# group law sanity: associativity and order on random points
p=4093;a=3493;b=1541
sq=squares(p); byx=curve_points_by_x(p,a,b,sq,p)
pts=[(x,y) for x,ys in byx for y in ys]
print("fixture affine points",len(pts))
import random
for _ in range(2000):
    P,Q,R=[random.choice(pts) for _ in range(3)]
    assert add(p,a,add(p,a,P,Q),R)==add(p,a,P,add(p,a,Q,R))
print("associativity ok on 2000 random triples")
npts,rows=scan(p,a,b,70)
for r in rows:
    if r[0] in (20,56,57,58,59): print(r)
