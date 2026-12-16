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
int main(){
    const Q M=1998055962*ten(-9),H=1998056*ten(-6);
    const Q delta=24*ten(-5),f=1+1/delta;
    const Q b=4998*ten(-11),u=12*ten(-12),v=47*ten(-17);
    const Q eps=2*u/b,eta=v/b;
    assert(5*ten(-8)-u>b);
    assert(eps<1 && M<2*sq(1-eps));
    assert(16*u<sq(eps));
    assert(eta<1 && M<H*sq(1-eta) && 2*v<eta);
    assert(u<3*ten(-9)*sq(Q(1,10)));
    assert((1-8*u)*Q(13,100)>Q(1,10));
    const Q share=79*ten(-4),goal=69*ten(-20);
    assert(Q(1,125)*(1-share)>share+2*u);
    assert(u>goal*sq(f) && share*v>goal);
    std::cout<<"exact transfer, fold and tail bounds passed\n";
}
