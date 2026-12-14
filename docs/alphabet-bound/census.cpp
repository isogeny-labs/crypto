#include <algorithm>
#include <array>
#include <iostream>
#include <set>
#include <stdexcept>
#include <vector>
using namespace std;
using Row=array<long long,11>;
using Hit=vector<int>; // low target, high target, then sorted alphabet
constexpr long long p=2147483647;

int dimension(const vector<int>& triples) {
    Row piv[11]{};
    int rank=0;
    for(int bits:triples) {
        Row r{};
        for(int i=0;i<11;++i) r[i]=bits>>i&1;
        for(int i=0;i<11;++i) if(r[i]) {
            if(!piv[i][i]) {piv[i]=r; ++rank; break;}
            auto a=r[i];
            for(int j=i;j<11;++j) r[j]=(r[j]*piv[i][i]-a*piv[i][j])%p;
        }
    }
    return rank;
}

struct Search {
    vector<int> a, fibers[1024];
    set<Hit> hits;
    int d, total=0;
    void inspect() {
        ++total;
        vector<int> touched;
        int k=int(a.size());
        for(int i=0;i<k;++i) for(int j=0;j<i;++j) for(int h=0;h<j;++h) {
            int s=a[i]^a[j]^a[h];
            if(fibers[s].empty()) touched.push_back(s);
            fibers[s].push_back((1<<i)|(1<<j)|(1<<h));
        }
        vector<pair<int,int>> ranks;
        for(int x:touched) if(fibers[x].size()>=6 && find(a.begin(),a.end(),x)==a.end()) {
            int r=dimension(fibers[x]);
            for(auto [y,t]:ranks) if(t!=r && fibers[x].size()==fibers[y].size()) {
                Hit hit={r<t?x:y,r<t?y:x};
                hit.insert(hit.end(),a.begin(),a.end());
                sort(hit.begin()+2,hit.end());
                hits.insert(hit);
            }
            ranks.emplace_back(x,r);
        }
        for(int x:touched) fibers[x].clear();
    }
    void choose(int first,int left) {
        if(!left) {inspect();return;}
        for(int x=first;x+left<=(1<<d);++x) if(x&(x-1)) {
            a.push_back(x);
            choose(x+1,left-1);
            a.pop_back();
        }
    }
    void orbits() {
        while(!hits.empty()) {
            vector<Hit> queue{*hits.begin()};
            hits.erase(hits.begin());
            for(size_t i=0;i<queue.size();++i) {
                Hit h=queue[i];
                auto apply=[&](auto map) {
                    Hit next=h;
                    for(int& x:next) x=map(x);
                    sort(next.begin()+2,next.end());
                    if(hits.erase(next)) queue.push_back(next);
                };
                // Swap e1 and ej, swap zero and e1, or replace e1.
                for(int j=1;j<d;++j)
                    apply([j](int x){return ((x^(x>>j))&1)?x^1^(1<<j):x;});
                apply([](int x){return x^1^__builtin_parity(unsigned(x)>>1);});
                for(size_t j=2;j<h.size();++j) if(h[j]&1)
                    apply([v=h[j]](int x){return x&1?x^1^v:x;});
            }
            cout<<"orbit "<<queue.size()<<" targets";
            for(int v:queue.front()) cout<<" "<<v;
            cout<<"\n";
        }
    }
    void run() {
        for(d=1;d<=10;++d) {
            a={0};
            for(int j=0;j<d;++j) a.push_back(1<<j);
            for(int k=d+1;k<=min(11,1<<d);++k) {
                total=0;
                choose(3,k-d-1);
                cout<<d<<" "<<k<<" "<<total<<" "<<hits.size()<<"\n";
                orbits();
            }
        }
    }
};
int main(){ Search s; s.run(); }
