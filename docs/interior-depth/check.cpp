// Exhaust the deletion alternatives using determinants on the seven sites.
#include <array>
#include <vector>
#include <set>
#include <iostream>
#include <cassert>
#include <algorithm>
#ifdef NDEBUG
#error assertions required
#endif
using namespace std;
using Point=array<int,3>;
Point diff(int i,int j){
    Point p{};
    for(int k=0;k<3;k++)p[k]=((i>>k)&1)-((j>>k)&1);
    return p;
}
int det(Point a,Point b,Point c){
    int z=0;
    for(int i=0;i<3;i++){
        int j=(i+1)%3,k=(i+2)%3;
        z+=a[i]*(b[j]*c[k]-b[k]*c[j]);
    }
    return z;
}
vector<int> sites(int mask){
    vector<int> s;
    for(int i=0;i<7;i++)if(mask>>i&1)s.push_back(i);
    return s;
}
int dim(int mask){
    auto s=sites(mask);
    if(s.size()<3)return int(s.size())-1;
    // No three distinct binary points are collinear.
    for(int i:s)for(int j:s)for(int k:s)
        if(det(diff(i,s[0]),diff(j,s[0]),diff(k,s[0])))return 3;
    return 2;
}
int main(){
    constexpr int all=127;
    set<int> left;
    int count=0;
    for(int B=1;B<all;B++){
        int d=dim(B);
        if(d==3)continue;
        int L=0;
        for(int i:sites(all^B))if(dim(B|(1<<i))>d)L|=1<<i;
        for(int H=B;H;H=(H-1)&B){
            // Form connected components from signed differences to H.
            int connected[7]{};
            for(int u:sites(L))for(int v:sites(L))
                for(int a:sites(H))for(int b:sites(H))
                    if(diff(u,a)==diff(v,b)||diff(u,a)==diff(b,v))
                        connected[u]|=1<<v;
            for(int k:sites(L))for(int u:sites(L))
                if(connected[u]>>k&1)connected[u]|=connected[k];
            bool possible=true;
            for(int K=L;K;K=(K-1)&L){
                int closure=0;
                for(int u:sites(K))closure|=connected[u];
                if(closure!=K)continue;
                for(int A:{B,H}){
                    count++;
                    if((A|K)!=all&&dim(A|K)==3)possible=false;
                }
            }
            if(possible){
                assert(B==H&&L==(all^B));
                left.insert(B);
            }
        }
    }
    assert(left==set<int>({15,22,25,37,42,51,60,67,76,85,90,102,112}));
    cout<<count<<" deletion tests, surviving masks";
    for(int i:left)cout<<" "<<i;
    cout<<"\n";
}
