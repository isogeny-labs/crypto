#include <array>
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
Q cube(Q a){return a*a*a;}
using Z=mpz_class;
struct Cell{int i,j;const char* digits;};
// #8280, check.txt, coordinates 0 through 19, floors at 10^25.
Cell cells[]={
{0,0,"933639631098235465723829"},
{0,1,"835126178775361590858879"},
{0,2,"771901601971499459637950"},
{0,4,"951656204780665043668038"},
{1,1,"839010323506927632464020"},
{1,2,"18923865510096717778053"},
{1,3,"824403757773658813020922"},
{1,4,"334559591593408808971768"},
{1,5,"431552722822013178998526"},
{2,2,"780742414698925385120986"},
{2,3,"826231272410884807052843"},
{2,6,"862878249237645914775774"},
{3,3,"893434277812908739993863"},
{3,6,"482330787452631609592912"},
{4,4,"1092864844706623031759338"},
{4,5,"910154249199596622349517"},
{4,6,"1416792083295626442685279"},
{5,5,"174089478427439341734934"},
{5,6,"70038899655634573228073"},
{6,6,"876097656677857793972964"},
};
void chart(){
    Z unit("10000000000000000000000000");
    Z lo[7]{},hi[7]{};
    // X rows count only X. Light rows count reverse cross cells and Z.
    for(auto c:cells)for(int i=0;i<7;i++){
        if(c.i!=i&&c.j!=i)continue;
        if(i<4&&c.j>=4)continue;
        lo[i]+=Z(c.digits);
        hi[i]+=Z(c.digits)+1;
    }
    const long ref[]={25440693,25174641,23977992,25406674,47060270,37081377,15858354};
    for(int i=0;i<7;i++){
        int v=i<4?(i^3):i;
        int j=(v&4)|((v&1)<<1)|((v&2)>>1);
        Q r=Q(ref[i])/100000000;
        assert(r*98001/100000-Q(1)/20000000>Q(98)*hi[j]/(100*unit));
        assert(r*101999/100000+Q(1)/20000000<Q(102)*lo[j]/(100*unit));
    }
    std::cout<<"seven expanded reference margins verified\n";
}

Q f(long a,long b=1){return Q(a)/b;}
int main(){
    chart();
    Q H=1998056*ten(-6),M=1998055962*ten(-9);
    Q u=ten(-7),v=32*ten(-9),eps=ten(-6);
    assert(H/M-1>19*ten(-9)&&H/M-1<2*ten(-8));
    assert(u/(1-u)<100001*ten(-12));
    Q m=f(212,1000),r=f(275,1000),L=f(548,1000),g=f(253,1000);

    for(Q p:{f(31,64),f(33,64)})for(Q t:{f(31,32),f(1)})
        for(Q w:{f(15,16),f(1)}){
            std::array<Q,4> n{p,p*t*t,1-p,(1-p)*sq(t*w)};
            Q S=0;
            for(auto z:n)S+=z;
            Q norm=0;
            for(auto z:n){
                assert((1-v)*z>m*S && z<r*S);
                norm+=sq(z);
            }
            assert(norm<g*sq(S));
        }
    std::cout<<"heavy mass bounds verified\n";
    // Enumerate the vertices in units of 1/32 using x6=32-x4-x5.
    struct Line{int a,b,c;};
    Line edges[]={{-1,0,-12},{1,0,14},{0,1,13},{1,1,26},{-1,-2,-32}};
    Q lower[]={f(38,100),f(21,100),f(95,1000)};
    int count=0;
    for(auto u:edges)for(auto v:edges){
        int d=u.a*v.b-v.a*u.b;
        if(d<=0)continue;
        Q a=f(u.c*v.b-v.c*u.b,d),b=f(u.a*v.c-v.a*u.c,d);
        bool ok=true;
        for(auto e:edges)if(e.a*a+e.b*b>e.c)ok=false;
        if(!ok)continue;
        Q x[]={a,b,32-a-b};
        Q sum=sq(a)+sq(b)+sq(x[2]);
        for(int j=0;j<3;j++)assert(sq(x[j])>lower[j]*sum);
        count++;
    }
    assert(count>=3);
    std::cout<<"light polygon bounds verified\n";
    assert(sq(f(7,16))<L*(sq(f(7,16))+sq(f(9,16))/2));
    const Q ell=f(438,1000),low=f(95,1000);
    Q x[]={low,1-L-low,L};
    assert(sq(x[0])+sq(x[1])+sq(x[2])<ell);
    const Q target=f(1594,1000);
    do{
        Q p=x[0],q=std::max(x[1],x[2]);
        assert(target>p+q);
        assert(sq(target-p-q)>sq(p-q)+sq(x[1])+sq(x[2]));
    }while(std::next_permutation(x,x+3));
    Q k=f(623,10000),h=f(1269,1000),t=f(84,100);
    assert(k>r*(1-low)/4 && h*(1-m)<1);
    assert(12*v<eps && v/m<eps);
    assert(g-sq(f(196,100)-eps)/224<f(236,1000));
    // Dominate the two quadratic forms by the ellipse constraint.
    Q coef=L-k*h-r*t;
    assert(coef>0);
    for(bool near:{false,true}){
        Q G=near?f(236,1000):g;
        Q offset=near?eps:f(-1,25);
        Q K=(2*k+r*t+r*sq(t)/2+coef*offset)/m;
        Q A=1-k/m,D=sq(t)+(coef-r*sq(t)/2)/m;
        Q E=t*(1-r/(2*m));
        Q price=(sq(target+t*(1-eps))/2-K)/(2+eps/G);
        assert(price>0 && price/ell-A>0);
        assert((price/ell-A)*(price/G-D)>sq(E));
    }
    assert((target-1)*v/(1-v)<1-M/H);
    assert(v/(1-2*v)+ten(-12)<5*ten(-8));
    std::cout<<"price gap, light losses and both quadratic bounds verified\n";
}
