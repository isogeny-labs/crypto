// Enumerate planes, then compare the spectral action with raw row sums
// in rational coordinates (conjugating by the light mass roots).
#include <array>
#include <iostream>
#include <cassert>
#include <set>
#include <gmpxx.h>
#ifdef NDEBUG
#error assertions required
#endif
using namespace std;
using Q=mpq_class;
using V=array<int,3>;
V diff(int i,int j){
    V w{};
    for(int k=0;k<3;k++)w[k]=((j>>k)&1)-((i>>k)&1);
    return w;
}
int label(int i,int j){
    auto w=diff(i,j);
    return 13+9*w[0]+3*w[1]+w[2];
}
int det(V a,V b,V c){
    int t=0;
    for(int i=0;i<3;i++){
        int j=(i+1)%3,k=(i+2)%3;
        t+=a[i]*(b[j]*c[k]-b[k]*c[j]);
    }
    return t;
}
Q sq(Q x){return x*x;}
int main(){
    set<int> planes,faces;
    for(int mask=1;mask<128;mask++){
        if(__builtin_popcount(mask)<4)continue;
        auto heavy=[&](int i){return (mask>>i)&1;};
        int o=__builtin_ctz(mask);
        bool planar=true;
        for(int i=0;i<7;i++)if(heavy(i))
            for(int j=0;j<7;j++)if(heavy(j))
                for(int k=0;k<7;k++)if(heavy(k))
                    if(det(diff(o,i),diff(o,j),diff(o,k)))planar=false;
        if(!planar)continue;
        assert(__builtin_popcount(mask)==4);
        planes.insert(mask);
        bool face=mask==15||mask==51||mask==85;
        if(face)faces.insert(mask);
        int type[27]{};
        for(int i=0;i<7;i++)for(int j=0;j<7;j++)
            type[label(i,j)]|=heavy(i)&&heavy(j)?1:heavy(i)!=heavy(j)?2:4;
        for(int t:type){
            assert((t&3)!=3);
            if(face)assert(t!=6);
        }
        for(int trial=0;trial<8;trial++){
            Q q[7][7],m[7],p[27],s[27],f[27],U=0,total=0;
            for(int i=0;i<7;i++)for(int j=0;j<7;j++){
                int n=1+(i+3)*(j+3);
                q[i][j]=(i==j||!trial||n%8>=trial)?n:0;
                total+=q[i][j];
            }
            for(int i=0;i<7;i++)for(int j=0;j<7;j++){
                int w=label(i,j);
                Q t=(q[i][j]/=total);
                m[i]+=t;
                s[w]+=t;
                if(heavy(i)&&heavy(j))p[w]+=t;
                if(heavy(i)!=heavy(j))f[w]+=t;
                if(!heavy(i))U+=t;
            }
            Q norm=0,cap=0,cost[27];
            for(int i=0;i<7;i++){
                Q kept=0,loss=0;
                for(int j=0;j<7;j++)if(q[i][j]>0){
                    int w=label(i,j);
                    Q z=sq(q[i][j])/(s[w]*m[i]*m[j]);
                    cost[w]+=z;
                    if(heavy(i)){
                        if(heavy(j))kept+=q[i][j]*p[w]/s[w];
                    }else if(heavy(j)){
                        kept+=q[i][j]*f[w]/s[w];
                    }else{
                        kept+=q[i][j]*p[w]/s[w];
                        Q d=q[i][j]*(s[w]-p[w])/s[w];
                        norm+=sq(d)/(m[i]*m[j]);
                        loss+=d;
                    }
                }
                if(heavy(i))assert(m[i]-kept<=(face?1:2)*U);
                else if(face)assert(kept+loss==m[i]);
            }
            for(auto t:cost)cap=max(cap,t);
            assert(norm<=2*cap*U);
            if(face)assert(norm<=sq(cap*U));
        }
    }
    assert(planes==set<int>({15,51,60,85,90,102})&&faces.size()==3);
    cout<<"6 planes, 3 coordinate faces, 48 exact table fixtures passed\n";
}
