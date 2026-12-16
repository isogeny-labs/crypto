// Check every heavy triangle using integer plane normals.
#include <array>
#include <cassert>
#include <iostream>
#include <set>
#include <map>
#ifdef NDEBUG
#error assertions required
#endif
using namespace std;
using V=array<int,3>;
V diff(int i,int j){
    V v{};
    for(int k=0;k<3;k++)v[k]=((j>>k)&1)-((i>>k)&1);
    return v;
}
int main(){
    int counts[5]{};
    for(int mask=0;mask<128;mask++)if(__builtin_popcount(mask)==3){
        auto heavy=[&](int i){return (mask>>i)&1;};
        int a=__builtin_ctz(mask), b=__builtin_ctz(mask&(mask-1));
        int c=31-__builtin_clz(mask);
        V u=diff(a,b),v=diff(a,c),n{};
        for(int k=0;k<3;k++){
            int l=(k+1)%3,r=(k+2)%3;
            n[k]=u[l]*v[r]-u[r]*v[l];
        }
        assert(n!=V{});
        auto height=[&](int i){
            V p=diff(a,i);
            return p[0]*n[0]+p[1]*n[1]+p[2]*n[2];
        };
        int size=0;
        set<V> internal;
        map<V,set<int>> ends;
        for(int i=0;i<7;i++){
            if(height(i))size++;
            for(int j=0;j<7;j++)if(i!=j){
                V w=diff(i,j);
                if(heavy(i)&&heavy(j))assert(internal.insert(w).second);
                if(heavy(i)&&height(j))
                    assert(ends[min(w,diff(j,i))].insert(j).second);
            }
        }
        assert(size==3||size==4);
        counts[size]++;
        for(auto const& item:ends){
            set<int> used;
            for(int i=0;i<7;i++)for(int j=0;j<7;j++)
                if(diff(i,j)==item.first){
                    assert(height(i)!=height(j));
                    assert(used.insert(i).second);
                    assert(used.insert(j).second);
                    if(heavy(i)||heavy(j))assert(item.second.count(heavy(i)?j:i));
                }
        }
        // All possible exterior-to-coplanar labels, including those
        // with no heavy contact, must also be matchings.
        for(int i=0;i<7;i++)for(int j=0;j<7;j++)if(height(i)&&!height(j)){
            set<int> used;
            for(int k=0;k<7;k++)for(int l=0;l<7;l++)
                if(diff(k,l)==diff(i,j)){
                    assert(height(k)||height(l));
                    assert(used.insert(k).second);
                    assert(used.insert(l).second);
                }
        }
    }
    assert(counts[3]+counts[4]==35);
    cout<<counts[3]<<" triangles with a fourth coplanar site, "
        <<counts[4]<<" without\n";
}
