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
// Compare loss and residual by rational contraction of the original table.
int label(int i,int j){
    int w=0;
    for(int k=0;k<3;k++) w=3*w+1+((j>>k)&1)-((i>>k)&1);
    return w;
}
void fixture(int seed){
    Q q[7][7],m[7],s[27],p[27],total=0,U=0;
    for(int i=0;i<7;i++)for(int j=0;j<7;j++){
        int a=((i+1)*(j+1)*17+seed*13)%53;
        if(i==j||a>seed%41)q[i][j]=a+1;
        if(i<4&&j<4)q[i][j]*=ten(12);
        total+=q[i][j];
    }
    for(int i=0;i<7;i++)for(int j=0;j<7;j++){
        q[i][j]/=total;
        int w=label(i,j);
        m[i]+=q[i][j];s[w]+=q[i][j];
        if(i<4&&j<4)p[w]+=q[i][j];
        if(i>=4)U+=q[i][j];
    }
    Q cap=0;
    for(int i=0;i<7;i++){
        Q row=0;
        for(int j=0;j<7;j++)if(q[i][j]!=0)
            row+=sq(q[i][j])/(m[i]*m[j]*s[label(i,j)]);
        cap=std::max(cap,row);
    }
    for(int i=0;i<7;i++){
        Q core=0,extra=0;
        for(int j=0;j<7;j++)if(q[i][j]!=0){
            int w=label(i,j);
            if((i<4)==(j<4)){
                core+=q[i][j]*p[w]/s[w];
                extra+=q[i][j]*(s[w]-p[w])/s[w];
            }else if(i<4)extra+=q[i][j];
            else core+=q[i][j];
        }
        assert(core+extra==m[i]);
        if(i<4)assert(sq(extra)<=sq(U)*m[i]*cap*(cap+1));
        else assert(extra<=U*m[i]*cap);
    }
}
int main(){
    for(int i=0;i<128;i++)fixture(i);
    Q u=85*ten(-11),b=49*ten(-9),h=156*ten(-4);
    Q M=1998055962*ten(-9),H=1998056*ten(-6);
    assert(5*ten(-8)-u>b);
    assert(6*sq(u)<b*ten(-10));
    assert(Q(1,32)-ten(-12)>2*h);
    assert(6*sq(u)<(1-u)*h*sq(1-M/H));
    assert(2*u<1-M/H && M<2*sq(1-u/((1-u)*h)));
    for(Q d:{Q(3,50),Q(1,125)}){
        Q x=d==Q(3,50)?Q(1,8):Q(3,64);
        assert(d-2*u>3*sq(x)*(1+d));
    }
    assert(u/(1-2*u)<ten(-8));
    std::cout<<"128 exact contractions and finite-scale inequalities passed\n";
}
