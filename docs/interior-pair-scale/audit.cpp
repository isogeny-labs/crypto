// Exact rational enclosure. The only square root is removed by squaring.
#include <gmpxx.h>
#include <cassert>
#include <iostream>
#include <algorithm>
#include <cstdlib>
#ifdef NDEBUG
#error assertions required
#endif
using Q=mpq_class;
Q sq(Q a){return a*a;}
Q pos(Q a){return a>0?a:Q(0);}
Q circle(Q x,Q z){
    Q den=1-(sq(x)+sq(z))/8;
    if(den<=0)return 3;
    return x/den;
}
const Q U(9,62500);
long leaves=0;
void cover(Q b,Q B,Q r,Q R,int depth){
    Q a=1-B-U,A=1-b,S=1-2*b*r;
    if(S<=0){++leaves;return;}
    Q x=sq(pos(1-(B*R+U)/a))/S;
    Q y=sq(pos(1-R-U/b))/S;
    Q z=pos(r-U/b)/A;
    Q c=circle(x,z)+circle(y,z);
    Q gap=a*x+b*y+(1-U)*z-Q(913,100)*Q(3,250);
    Q rad=2*(S*(2-c)+2*(B*R+U)*(2-z));
    if(x+z>2||y+z>2||c>2||(gap>0&&sq(gap)>sq(1-Q(19,10)*Q(3,250))*rad)){
        ++leaves;
        return;
    }
    if(depth>=45){std::cerr<<"unresolved "<<b.get_d()<<" "<<r.get_d()<<std::endl;std::exit(1);}
    if(2*(B-b)>R-r){
        Q mid=(b+B)/2;
        cover(b,mid,r,R,depth+1);
        cover(mid,B,r,R,depth+1);
    }else{
        Q mid=(r+R)/2;
        cover(b,B,r,mid,depth+1);
        cover(b,B,mid,R,depth+1);
    }
}
int main(){
    Q u(13,10000), x=sq(1-2*u);
    assert(sq(Q(361,1000))>=100*u);
    assert(sq(1+x-Q(361,1000))>3*(2-circle(x,0)));
    assert(u-U>Q(1,900));
    assert(sq(Q(3,50))>2*u*Q(53,50));
    assert(sq(Q(1,50))>2*U*Q(51,50));
    assert(sq(Q(71,50))>2 && sq(Q(203,100))>2*Q(103,50));
    assert(4*Q(71,50)+2*Q(203,100)<10);
    const Q K(57,40);
    assert(sq(K)>Q(101,50));
    assert(4+2+Q(4,25)+2*K+Q(4,25)/K<Q(913,100));
    assert(Q(19,10)*Q(3,250)<1);
    assert(sq(Q(3,250))>=U);
    cover(Q(1,900),Q(1,2),0,1,0);
    std::cout<<"singleton passed, "<<leaves<<" rational pair boxes passed\n";
}
