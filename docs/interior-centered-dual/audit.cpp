#include <gmpxx.h>
#include <cassert>
#include <iostream>
#include <array>
#ifdef NDEBUG
#error assertions required
#endif
using Q=mpq_class;
Q f(long a,long b=1){return Q(a)/b;}
Q sq(Q x){return x*x;}
// Compare the weighted raw deficits with the centered bound, then
// evaluate the corner maximum independently with exact fractions.
using Four=std::array<Q,4>;
Four weights(Q p,Q y,Q z){return {p,p*y,1-p,(1-p)*y*z};}
Q bound(Four n,Four price,Q light,Q alpha){
    Q S=0,sum=0,c=0;
    for(int i=0;i<4;i++){
        S+=n[i];sum+=price[i];
        Q ratio=price[i]/n[i];
        if(ratio>c)c=ratio;
    }
    return alpha*S*((1+alpha)*S*c-sum+light);
}
void test(){
    Q u=f(1,2000000),alpha=f(500001,1000000000000L);
    assert(u/(1-u)<alpha);
    for(int k=1;k<=128;k++){
        Q U=u*k/128,a=U/(1-U);
        Q p=f(1,4)+f(k,256),y=f(25,64)+f(39*(k%13),64*13);
        Q z=f(1,4)+f(3*(k%17),4*17);
        Four n=weights(p,y,z),price;
        Q S=0;
        for(int i=0;i<4;i++){
            S+=n[i];
            price[i]=f((k*(i+2))%19,19);
        }
        Q light=f(k%11,11),direct=a*S*light;
        // Put all the admissible loss on one site.
        for(int i=0;i<4;i++){
            Q h=n[i]/S,r=-a*h;
            if(i==k%4)r+=a+a*a;
            direct+=price[i]*S*r/h;
        }
        Q actual=bound(n,price,light,alpha),top=0;
        for(Q P:{f(1,4),f(3,4)})for(Q Y:{f(25,64),f(1)})
            for(Q Z:{f(1,4),f(1)}){
                Q t=bound(weights(P,Y,Z),price,light,alpha);
                if(t>top)top=t;
            }
        assert(direct<=actual&&actual<=top);
    }
    std::cout<<"128 centered penalty checks passed\n";
}
int main(){
    test();
    for(Q p:{f(7,16),f(9,16)})for(Q t:{f(7,8),f(1)})
        for(Q w:{f(13,16),f(1)}){
            std::array<Q,4> n{p,p*t*t,1-p,(1-p)*sq(t*w)};
            Q S=0;
            for(auto z:n)S+=z;
            Q norm=0;
            for(auto z:n)norm+=sq(z);
            assert(norm<f(273,1000)*sq(S));
            for(auto z:n)assert(z>f(133,1000)*S&&z<f(348,1000)*S);
        }
    Q cap=sq(f(1,2))+sq(f(3,8))+sq(f(1,8));
    assert(sq(f(5,16))>f(24,100)*cap);
    assert(sq(f(1,4))>f(15,100)*cap);
    assert(sq(f(1,8))>f(38,1000)*cap);
    Q v=f(102,10000000000L),M=f(1998055962,1000000000),H=f(1998056,1000000);
    Q b=f(13299,100000),d=f(348,1000),g=f(273,1000);
    assert((1-v)*f(133,1000)>b && 2*g>d);
    for(Q z:{f(0),f(2)}){
        Q L=z==0?f(2,3):f(1,3);
        Q numerator=d*(1-sq(L)-sq(1-L)/2)+L*g*(2-z)+12*v;
        assert(2*(z+numerator/b)<sq(f(285,100)));
    }
    assert(f(185,100)*v/(1-v)<1-M/H);
    assert(f(867,1000)*v/(1-2*v)<f(1,100000000));
    std::cout<<"rational mass bounds verified\n";
}
