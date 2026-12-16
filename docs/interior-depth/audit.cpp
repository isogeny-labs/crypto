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
        assert(r*98001/100000-Q(1)/50000000>Q(98)*hi[j]/(100*unit));
        assert(r*101999/100000+Q(1)/50000000<Q(102)*lo[j]/(100*unit));
    }
    std::cout<<"seven expanded reference margins verified\n";
}

int main(){
    chart();
    const Q M=1998055962*ten(-9),H=1998056*ten(-6);
    const Q r=ten(-9),t=4*ten(-5),d=3*ten(-4);
    assert(M<2*cube(1-d));
    assert(7*t+7*r<d && 7*r<d*t);
    assert(7*ten(-108)<ten(-54));
    for(int k=1;k<=6;k++){
        Q R=ten(9*(6-k)),U=R*ten(-108);
        Q eta=ten(-18)/R,S=ten(-11)/R;
        assert(U<=eta && eta*ten(-9*(k-1))==ten(-63));
        assert(7*eta<d*S);
        assert(2*R*S<sq(t) && 14*R*eta<sq(t));
        assert(49*2*eta*R<sq(d)*t);
        if(k!=4)continue;
        Q a=ten(-10),loss=ten(-9),small=ten(-22)/R;
        Q floor=std::min(Q(a*ten(-63)),small);
        assert(7*a+7*U/ten(-63)<loss);
        assert(7*U<loss*floor);
        assert(2*R*small<sq(a) && 14*R*U<sq(a));
        assert(49*2*U*R<sq(loss)*a);
        assert(M<H*cube(1-loss));
        assert(7*U<(1-14*U)/100);
        assert(loss/(1-loss)<ten(-8));
    }
    std::cout<<"all scale, deletion and reduction inequalities verified\n";
    Q b=3*ten(-9);
    assert((2*M+2*b)*2<3*M*M);
    assert((M+4*b)<H*(1-3*b)*sq(1-b/4));
    assert(b/16<(1-2*b/16)/100);
    assert(2*b/16<(1-2*b/16)*ten(-8));
    std::cout<<"coordinate fold and circle bounds verified\n";
}
