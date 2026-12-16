// Exact dual certificate via rational elimination on the quadratic form.
#include <gmpxx.h>
#include <cassert>
#include <iostream>
#ifdef NDEBUG
#error assertions required
#endif
using Q=mpq_class;
Q sq(Q x){return x*x;}
int main(){
    Q U(1,20000000), d(3,250), r(13,20), t(7,4);
    Q third=Q(1,100000)-U, second=(Q(1,2500)-U)/2;
    assert(second>third && third>0);
    Q remaining=d-2*U/third-U/second-2*U;
    assert(remaining>0 && sq(remaining)>25*U);
    assert(3*(1+6*U)<sq(Q(7,4)-d));
    assert(2*(2+2*U)<5);
    // Matrix order a,b,c,1. Off-diagonals count twice.
    Q k=sq(r)/8, h=k*t*t*t/(27*sq(Q(3,4)));
    Q M[4][4]={
        {Q(1,2)+k,0,0,r-2*k+2*h-1},
        {0,Q(4,3),Q(-1,3),-1},
        {0,Q(-1,3),Q(7,12),0},
        {r-2*k+2*h-1,-1,0,2*r-3*sq(r)+4*k+h*(4-3*t)+1}
    };
    for(int i=0;i<3;i++){
        assert(M[i][i]>0);
        for(int j=i+1;j<4;j++)for(int l=i+1;l<4;l++)
            M[j][l]-=M[j][i]*M[i][l]/M[i][i];
    }
    Q cost=6*U+(2+5*k)*d;
    assert(M[3][3]>Q(7,250) && cost<Q(7,250));
    std::cout<<"quadratic minimum "<<M[3][3]<<", error cap "<<cost<<"\n";
}
