"""Independent rational verification using breadth-first subdivision."""
from fractions import Fraction as F
from math import isqrt

U = F(36,100000)
u = F(19,1000)
def up(x):
    # Different precision and rounding from the GMP checker.
    return F(isqrt(x.numerator * 10**18 // x.denominator)+1,10**9)

def reject(box):
    l,h,v,w=box
    m=1-U-h
    s=1-2*l*v
    if s<=0:
        return True
    t=h*w+U
    x=max(0,m-t)**2/(m*m*s)
    y=max(0,1-w-max(0,min(F(1,50),U/l)))**2/s
    z=2*l*v*v/((1-l)*(2*l*v+U))
    d=m*x+l*y+(1-U)*z
    f=g=0
    charge=7*u
    for _ in range(8):
        if f+x+z>2 or g+y+z>2:
            return True
        c=2-40*x/(40-5*x*x-5*z*z-f*f)-40*y/(40-5*y*y-5*z*z-g*g)
        if c<0:
            return True
        hi=min(2,up(2*c*s+4*t*(2-z)))
        lo=max(F(0),d-charge)
        if hi<lo:
            return True
        needed=max(0,2-hi-charge)
        f=max(f,(needed-h*(2-y-z))/(1-l))
        g=max(g,(needed-(1-l)*(2-x-z))/h)
        used=max(0,(lo*lo/2-max(0,s-t)*c)/t)
        left=8-needed/(1-l)-used
        if left<0:
            return True
        charge=min(charge,u*(up(8-4*lo)+up(F(2031,1000)*left)))
    return d>hi+charge

# Use thirds at the root, then alternate axes rather than comparing widths.
cuts=[F(9,10000),F(1,6),F(1,3),F(1,2)]
todo=[(a,b,F(0),F(1)) for a,b in zip(cuts,cuts[1:])]
count=0
for depth in range(50):
    nxt=[]
    for box in todo:
        if reject(box):
            count+=1
            continue
        a,b,c,d=box
        if depth%2:
            k=(a+b)/2
            nxt.extend([(a,k,c,d),(k,b,c,d)])
        else:
            k=(c+d)/2
            nxt.extend([(a,b,c,k),(a,b,k,d)])
    todo=nxt
    if not todo:
        break
if todo:
    raise RuntimeError(todo[0])
print(count,"independent Fraction boxes passed")
