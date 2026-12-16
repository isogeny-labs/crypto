// Rational branch cover. All square roots are bounded by integer arithmetic.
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
Q root(Q a){
    assert(a>=0);
    const long scale=10000000;
    mpz_class n=a.get_num()*scale*scale/a.get_den();
    mpz_sqrt(n.get_mpz_t(),n.get_mpz_t());
    Q v=Q(n+1)/scale;
    assert(sq(v)>a);
    return v;
}
Q circle(Q x,Q z,Q f){
    Q den=1-(sq(x)+sq(z)+sq(f)/5)/8;
    if(den<=0)return 3;
    return x/den;
}
const Q U(9,25000),u(19,1000),K(2031,1000);
long leaves=0;
bool discard(Q b,Q B,Q r,Q R){
    const Q a=1-B-U,A=1-b,S=1-2*b*r,T=B*R+U;
    if(S<=0)return true;
    Q x=sq(pos(1-(B*R+U)/a))/S;
    Q y=sq(pos(1-R-std::min(Q(1,50),Q(U/b))))/S;
    Q z=sq(r)/((r+U/(2*b))*A);
    if(x+z>2||y+z>2)return true;
    Q D=a*x+b*y+(1-U)*z;
    Q err=7,f=0,g=0;
    for(int i=0;i<6;i++){
        Q C=2-circle(x,z,f)-circle(y,z,g);
        if(C<0)return true;
        Q H=root(2*(S*C+2*T*(2-z)));
        if(D>H+u*err)return true;
        Q h=pos(D-u*err),P=pos(2-H-u*err);
        if(h>2)return true;
        Q W=pos(sq(h)/2-pos(S-T)*C)/T;
        Q rem=8-W-P/A;
        if(rem<0)return true;
        Q next=2*root(2-h)+root(K*rem);
        if(next<err)err=next;
        if(D>H+u*err)return true;
        f=pos(P-B*(2-y-z))/A;
        g=pos(P-A*(2-x-z))/B;
        if(f+x+z>2||g+y+z>2)return true;
    }
    return false;
}
void cover(Q b,Q B,Q r,Q R,int depth){
    if(discard(b,B,r,R)){++leaves;return;}
    if(depth>=48){std::cerr<<"unresolved "<<b.get_d()<<" "<<r.get_d()<<std::endl;std::exit(1);}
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
    assert(sq(u)>=U && 2*U+Q(203,100)<K);
    assert(sq(Q(3,100))>2*U*Q(103,100));
    assert(Q(13,10000)-U>Q(9,10000));
    assert(sq(Q(1,50))*Q(9,10000)>2*sq(U));
    assert(sq(Q(29,10))>=8 && sq(Q(41,10))>=K*8);
    cover(Q(9,10000),Q(1,2),0,1,0);
    std::cout<<leaves<<" exact pair boxes passed\n";
}
