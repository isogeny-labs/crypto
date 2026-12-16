"""Independent directed fixed-point cover. All values are integers in units of 10^-12."""
from math import isqrt

D=10**12

def up(a,b):
    return -(-a//b)

def root(x):
    return isqrt(D*x)+1

def reject(box,part):
    mode=0 if part==6 else part%4
    l,h,v,w,low,U,i,j=box
    if low>5*h or low+2*l>D or 2*i>U:
        return True
    S=D-2*(l*v//D+i)
    if S<=0:
        return True
    T=up(h*w,D)+j
    a=D-h-U
    A=D-l-low
    L=U-2*i
    k=max(0,D-up(h*w+L*D,a))*D//S
    t=max(0,D-w-up(L*D,l))*D//S
    x=k*k*S//(D*D)
    e=min(root(2*U),root(up(2*U*U,l)),up(L*D,l))
    y=max(0,D-w-e)**2//S
    z=max(0,(v-root(up(w*min(U,up(U*U,2*l)),D)))*D//A,l*v*v//(T*A))
    if y+z>2*D:return True
    F=L
    for _ in range(3):
        R=2*D-y-z
        if R<0:return True
        e=min(e,root(up(R*min(U,up(U*U*D*D,l*(2*D*D-h*R))),D)))
        F=min(F,up(h*e,D))
        y=max(y,max(0,D-w-e)**2//S)
    t=max(0,D-w-up(F*D,l))*D//S
    bonus=0
    p=k*D//a-up(k*k,D)
    q=t*D//l-up(t*t,D)
    if min(p,q)>=0:
        x=k*k*(S+2*L)//D**2
        y=t*t*(S+2*F)//D**2
        k2=k*k//D
        j2=t*t//D
        bonus=2*min(p*L+q*F,j2*L+q*F,p*L+k2*F,p*F+j2*(L-F)+k2*F)//D
    N=(2*D,218*D//100,24*D//10,11*D//4)[mode]
    m=(2*D,20324*D//10000,216*D//100,41*D//16)[mode]
    cap=2*D-z
    if 4*i*i*D**2>cap*T*min(U*U,2*h*U):return True
    d=N-2*D+(a*x+l*y+min(a,l)*bonus+(D-U)*z)//D
    charge=root(U)*12
    f=g=0
    rows=5 if mode else 4
    for _ in range(12):
        if x+f>cap or y+g>cap:
            return True
        def circ(X,F):
            return 8*rows*D*D*X//(rows*(8*D*D-X*X-z*z)-F*F)
        c=2*D-bonus-bonus*(3*min(x,y)**2+z*z)//(8*D*D)-circ(x,f)-circ(y,g)
        if c<0:
            return True
        M=c-c**3//(260*D*D)
        lhs=m*min(S*M+2*T*cap,D*M+2*T*max(0,cap-M))
        norm=m+3*D//10+(m-2*D)//4
        if part<2:
            lhs=min(lhs,norm*(S*M+up(4*T*cap,3)))
        if (mode==0 or part>=4) and 26*T*D>=S*c:
            lhs=min(lhs,(m-cap*cap//(32*D))*(S*c+2*T*cap))
        if part==4 and 17*T*D>=S*c:
            lhs=min(lhs,(m+3*D//8-cap*cap//(32*D))*(S*c+up(4*T*cap,3)))
        hi=min(N,root(up(lhs,D*D)))
        lo=max(0,d-charge)
        if lo>hi:
            return True
        need=max(0,N-hi-charge)
        f=max(f,(D*need-h*(cap-y))//A)
        g=max(g,(D*need-A*(cap-x))//h)
        used=max(0,(lo*lo*D//m-max(S-T,0)*M)//T)
        if part<2:
            used=max(used,(3*lo*lo*D//norm-max(3*S-2*T,0)*M)//(2*T))
        rem=2*rows*D-used-need*D//A-max(0,A-h)*g//A
        if rem<0:
            return True
        room=N-lo-(0,69,44,42,0,54,0)[part]*max(0,d-lo)//100
        V=up((63,588,1121,2036,60,559,54)[part]*room+(79,82,184,312,48,49,42)[part]*D,1000)
        if part==1:
            V=max(V,up(470*(N-lo-54*max(0,d-lo)//100)+105*D,1000))
        charge=min(charge,root(up(U*V*rem,D*D)))
    return d>hi+charge

def verify(mode):
    boxes=[(a,b,0,D,9*D//625,9*D//400,0,9*D//800) for a,b in zip(cuts,cuts[1:])]
    count=0
    while boxes:
        box=boxes.pop()
        if reject(box,mode):
            count+=1
            continue
        widths=[box[i+1]-box[i] for i in range(0,8,2)]
        weights=(20,12,3,9)
        i=2*max(range(4),key=lambda k:widths[k]*weights[k])
        x=(box[i]+box[i+1])//2
        if x==box[i]:
            raise ValueError(box)
        boxes.extend([box[:i]+(x,)+box[i+1:],box[:i+1]+(x,)+box[i+2:]])
    print('case',mode,'passed',count,'fixed-point boxes',flush=True)

cuts=[9*D//3125,D//5,2*D//5,308*D//625]
import sys
for mode in (map(int,sys.argv[1:]) if len(sys.argv)>1 else range(7)):
    verify(mode)
