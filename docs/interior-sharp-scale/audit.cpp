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

Q f(long a,long b=1){return Q(a)/b;}
const Q v=194*ten(-10),tiny=ten(-6),m=f(1769,10000);
long leaves=0;
struct Range{Q l,h;};
void cover(Range t,Range d,Range b,bool near,int depth){
    const Q g=near?f(241,1000):f(258,1000);
    Q cap=sq(t.h)+(near?tiny:f(-1,25));
    if(cap<0||sq(t.l)-tiny>g*(2-sq(b.l)/f(46,100))){leaves++;return;}
    Q rest=1-d.h*t.h-tiny;
    if(rest<0)rest=0;
    Q n=2*m*sq(rest)/(f(301,1000)*(1-sq(t.l)));
    Q R=2-sq(d.l);
    if(n>R){leaves++;return;}
    Q gap=f(198,100)-d.h*b.h;
    for(int k=0;k<=7;k++){
        Q a=f(k,10),B=f(695,10000)/(1-a);
        Q W=B*(2-sq(b.l))+(f(58,100)-B)*cap;
        if(gap>0 && m*sq(gap)>(R-a*n)*W){leaves++;return;}
    }
    assert(depth<60);
    Range *x=&t;
    if(d.h-d.l>x->h-x->l)x=&d;
    if(b.h-b.l>x->h-x->l)x=&b;
    Q mid=(x->l+x->h)/2,old=x->h;
    x->h=mid;cover(t,d,b,near,depth+1);
    x->l=mid;x->h=old;cover(t,d,b,near,depth+1);
}
int main(){
    chart();
    for(Q p:{f(15,32),f(17,32)})for(Q t:{f(15,16),f(1)})
        for(Q w:{f(7,8),f(1)}){
            Q n[]={p,p*t*t,1-p,(1-p)*sq(t*w)};
            Q S=0,h=0;
            for(auto z:n){S+=z;h+=sq(z);}
            for(auto z:n)assert(z>f(17695,100000)*S&&z<f(301,1000)*S);
            assert(h<f(258,1000)*sq(S));
        }
    assert((1-v)*f(17695,100000)>m);
    // Light polygon in units of 1/64.
    struct Line{int a,b,c;};
    Line edges[]={{-1,0,-23},{1,0,29},{0,1,27},{1,1,53},{-1,-2,-64}};
    Q lower[]={f(36,100),f(21,100),f(78,1000)};
    int count=0;
    for(auto u:edges)for(auto w:edges){
        int det=u.a*w.b-u.b*w.a;
        if(det<=0)continue;
        Q a=f(u.c*w.b-w.c*u.b,det),b=f(u.a*w.c-w.a*u.c,det);
        bool ok=true;
        for(auto e:edges)if(e.a*a+e.b*b>e.c)ok=false;
        if(!ok)continue;
        Q x[]={a,b,64-a-b};
        for(int j=0;j<3;j++)assert(sq(x[j])>lower[j]*(sq(a)+sq(b)+sq(x[2])));
        count++;
    }
    assert(count==5);
    assert(sq(f(29,64))<f(58,100)*(sq(f(29,64))+sq(f(35,64))/2));
    assert(sq(f(58,100))+sq(f(342,1000))+sq(f(78,1000))<f(46,100));
    assert(f(301,1000)*f(922,1000)/4<f(695,10000));
    assert(12*v<tiny && v/m<tiny);
    assert(f(258,1000)-sq(f(196,100)-tiny)/224<f(241,1000));
    assert(2*f(258,1000)+tiny<sq(f(72,100)));
    Q M=1998055962*ten(-9),H=1998056*ten(-6);
    assert(f(98,100)*v/(1-v)<1-M/H);
    assert(v/(1-2*v)+ten(-12)<2*ten(-8));
    std::cout<<"mass and transfer bounds verified\n";
    for(bool near:{false,true})
        cover({0,f(72,100)},{0,f(3,2)},{0,1},near,0);
    std::cout<<leaves<<" exact loss boxes verified\n";
}
