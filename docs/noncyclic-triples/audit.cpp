// Separate implementation: ordered triples, support masks, modular rank.
#include <algorithm>
#include <array>
#include <iostream>
#include <map>
#include <set>
#include <sstream>
#include <stdexcept>
#include <vector>
using namespace std;
using Word=array<int,3>;
using Shape=array<int,3>;
using Mask=unsigned;
constexpr long long P=2147483647;
const map<int,int> orders={{22,4},{24,8},{222,8},{33,9},{26,12},{2222,16},
    {44,16},{224,16},{28,16},{36,18},{55,25},{333,27},{226,24},{22222,32}};

int add(int tag,int a,int b){
    if(tag<16) return (a+b)%tag;
    if(tag==22 || tag==222 || tag==2222 || tag==22222) return a^b;
    if(tag==224 || tag==226) return ((a^b)&3)+4*((a/4+b/4)%(tag%10));
    if(tag==333) return (a+b)%3+3*((a/3+b/3)%3)+9*((a/9+b/9)%3);
    int x=tag/10,y=tag%10;
    return (a+b)%x+x*((a/x+b/x)%y);
}

struct Basis {
    int rank=0;
    long long pivots[16][16]{};
    void insert(Word w,const array<int,32>& col,int size){
        if(rank==size) return;
        long long v[16]{};
        for(int a:w) ++v[col[a]];
        for(int i=0;i<size;++i) if(v[i]){
            auto& b=pivots[i];
            if(!b[i]) {
                copy(v,v+size,b);
                ++rank;
                return;
            }
            long long c=v[i];
            for(int j=i;j<size;++j) v[j]=(v[j]*b[i]-c*b[j])%P;
        }
    }
};

struct Entry {
    Word word;
    Mask support;
    int target,type;
};

int main(){
    string line;
    set<int> missing{1,2,3,4,22,5,6,8,24,222,33,26,2222,7,9,10,11,12,13,14,15,44,224,28,36,55,333,226,22222};
    while(getline(cin,line)){
        istringstream in(line);
        int tag,x,y;
        in>>tag;
        if(!missing.erase(tag)) throw logic_error("group list");
        int n=tag<16 ? tag : orders.at(tag);
        bool positive=bool(in>>x>>y);
        if(!positive && n>16) throw logic_error("size");
        Mask alphabet=0;
        int a;
        while(in>>a) alphabet|=1u<<a;
        set<Word> seen;
        vector<Entry> entries;
        for(int i=0;i<n;++i) for(int j=0;j<n;++j) for(int k=0;k<n;++k){
            Word w{i,j,k};
            sort(w.begin(),w.end());
            if(!seen.insert(w).second) continue;
            Mask mask=(1u<<i)|(1u<<j)|(1u<<k);
            entries.push_back({w,mask,add(tag,i,add(tag,j,k)),3-__builtin_popcount(mask)});
        }
        cout<<tag;
        for(Mask m=positive?alphabet:1;;++m){
            int size=__builtin_popcount(m);
            if(!size || size>16) throw logic_error("rank bound");
            array<int,32> col{};
            int next=0;
            for(int i=0;i<n;++i) if(m>>i&1) col[i]=next++;
            Shape profile[32]{};
            for(auto& e:entries) if((e.support&m)==e.support) ++profile[e.target][e.type];
            int rank[32];
            fill(rank,rank+n,-1);
            auto get_rank=[&](int t){
                if(rank[t]<0){
                    Basis basis;
                    for(auto& e:entries) if(e.target==t && (e.support&m)==e.support)
                        basis.insert(e.word,col,size);
                    rank[t]=basis.rank;
                }
                return rank[t];
            };
            if(positive){
                if(profile[x]!=profile[y] || get_rank(x)==get_rank(y)) throw logic_error("witness");
                cout<<" ranks "<<get_rank(x)<<" "<<get_rank(y)<<" shape";
                for(int v:profile[x]) cout<<" "<<v;
                cout<<'\n';
                break;
            }
            for(int i=0;i<n;++i) for(int j=0;j<i;++j)
                if(profile[i]==profile[j] && get_rank(i)!=get_rank(j))
                    throw logic_error("unexpected gap");
            if(m==(1u<<n)-1) break;
        }
        if(!positive) cout<<" excluded "<<((1u<<n)-1)<<'\n';
    }
    if(!missing.empty()) throw logic_error("missing cases");
}
