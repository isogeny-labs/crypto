#include <gmpxx.h>
#include <cassert>
#include <iostream>
#include <algorithm>
#ifdef NDEBUG
#error assertions required
#endif
using Q=mpq_class;
Q ten(int n){
    Q x=1;
    while(n>0){x*=10;--n;}
    while(n<0){x/=10;++n;}
    return x;
}
Q sq(Q a){return a*a;}
Q power(Q a,int n){
    Q p=1;
    while(n-->0)p*=a;
    return p;
}
int main(){
    const Q M=1998055962*ten(-9), H=1998056*ten(-6);
    const Q delta=24*ten(-5), f=1+1/delta, mu=ten(-40);
    assert(mu*power(f,6)<1);
    assert(M<2*sq(1-2*delta));
    for(int k=1;k<=4;k++){
        Q R=power(f,6-k), U=R*mu;
        if(k==1){
            Q r=4*sq(f), e=ten(-4);
            assert(49*8*r*U<sq(e));
            assert(sq(1-2*U)+sq(3*(1-e)-(2-sq(1-2*U)))/3>2);
        }else{
            Q eta=5*ten(-10)/R;
            assert(U<=eta && 49*8*R*eta<sq(2*delta));
            if(k==4){
                Q b=eta/sq(f)-U, d=4*ten(-9);
                assert(2*U<d*b && 49*8*R*U<sq(d));
                assert(M<H*sq(1-d));
                assert(d/(1-d)<ten(-8) && 102*U<1);
            }
        }
        std::cout<<"k="<<k<<" exact inequalities passed\n";
    }
}
