#include <sstream>
#include <string>
// Weak compositions, modular elimination and direct automorphism testing.
#include <algorithm>
#include <array>
#include <iostream>
#include <functional>
#include <numeric>
#include <set>
#include <stdexcept>
#include <vector>
using namespace std;
using Row=array<long long,16>;
using Key=array<int,6>; // length, alphabet mask, low target, high target, ranks
constexpr long long prime=2305843009213693951LL;

struct Fiber {
    vector<Row> shapes;
    Row pivots[16]{};
    int rank=0;
    void insert(Row r,int k) {
        Row shape=r;
        sort(shape.begin(),shape.end());
        shapes.push_back(shape);
        if(rank==k) return;
        for(int i=0;i<k;++i) if(r[i]) {
            Row& b=pivots[i];
            if(!b[i]) {b=r; ++rank; return;}
            long long v=r[i];
            for(int j=i;j<k;++j) r[j]=(static_cast<__int128_t>(r[j])*b[i]-static_cast<__int128_t>(v)*b[j])%prime;
        }
    }
};

struct Census {
    vector<int> factors;
    int n=1, sum[16][16]{};
    vector<vector<int>> autos;
    set<Key> hits;
    long long rows=0;
    explicit Census(vector<int> f): factors(f) {
        for(int d:f) n*=d;
        for(int i=0;i<n;++i) for(int j=0;j<n;++j) {
            int stride=1;
            for(int d:f) {
                sum[i][j]+=stride*((i/stride+j/stride)%d);
                stride*=d;
            }
        }
        // Every homomorphism is determined by the images of the generators.
        int tuples=1;
        for(size_t j=0;j<f.size();++j) tuples*=n;
        for(int id=0;id<tuples;++id) {
            vector<int> p(n);
            int code=id,stride=1;
            bool ok=true;
            for(int d:f) {
                int image=code%n;
                code/=n;
                int z=0;
                for(int t=0;t<d;++t) z=sum[z][image];
                if(z) {ok=false;break;}
                for(int i=0;i<n;++i)
                    for(int j=0;j<(i/stride)%d;++j) p[i]=sum[p[i]][image];
                stride*=d;
            }
            if(ok && int(set<int>(p.begin(),p.end()).size())==n) autos.push_back(p);
        }
    }
    void inspect(int mask,int m) {
        vector<int> letters;
        for(int i=0;i<n;++i) if(mask>>i&1) letters.push_back(i);
        int k=int(letters.size());
        Fiber fiber[16];
        Row r{};
        auto visit=[&](auto& self,int slot,int left,int target)->void {
            if(slot==k-1) {
                r[slot]=left;
                for(int j=0;j<left;++j) target=sum[target][letters[slot]];
                fiber[target].insert(r,k);
                ++rows;
                return;
            }
            for(int j=0;j<=left;++j) {
                r[slot]=j;
                self(self,slot+1,left-j,target);
                target=sum[target][letters[slot]];
            }
        };
        visit(visit,0,m,0);
        for(int i=0;i<n;++i) sort(fiber[i].shapes.begin(),fiber[i].shapes.end());
        for(int i=0;i<n;++i) for(int j=0;j<n;++j)
            if(fiber[i].rank<fiber[j].rank && fiber[i].shapes==fiber[j].shapes)
                hits.insert({m,mask,i,j,fiber[i].rank,fiber[j].rank});
    }
    set<Key> orbit(Key x) const {
        set<Key> out;
        for(auto& p:autos) for(int t=0;t<n;++t) {
            int mask=0, delta=0;
            for(int i=0;i<n;++i) if(x[1]>>i&1) mask|=1<<sum[p[i]][t];
            for(int j=0;j<x[0];++j) delta=sum[delta][t];
            out.insert({x[0],mask,sum[p[x[2]]][delta],sum[p[x[3]]][delta],x[4],x[5]});
        }
        return out;
    }
    void run() {
        int limit=n<=8?2*n-2:n==9?6:n==12?11:5;
        int representatives=0;
        vector<bool> done(1<<n);
        for(int mask=1;mask<(1<<n);++mask) if(!done[mask]) {
            ++representatives;
            for(auto& p:autos) for(int t=0;t<n;++t) {
                int other=0;
                for(int i=0;i<n;++i) if(mask>>i&1) other|=1<<sum[p[i]][t];
                done[other]=true;
            }
            for(int m=3;m<=limit;++m) inspect(mask,m);
        }
        set<Key> full;
        for(auto x:hits) if(!full.count(x)) {
            auto group=orbit(x);
            full.insert(group.begin(),group.end());
            {
                cout<<"  length "<<x[0]<<" letters";
                for(int j=0;j<n;++j) if(x[1]>>j&1) cout<<" "<<j;
                cout<<" sums "<<x[2]<<","<<x[3]<<" ranks "<<x[4]<<","<<x[5]
                    <<" orbit "<<group.size()<<"\n";
            }
        }
        {
            cout<<"group "; for(int d:factors) cout<<"C"<<d; cout<<" ";
            cout<<"order "<<n<<" automorphisms "<<autos.size()<<" alphabet orbits "
                <<representatives<<" rows "<<rows<<" gaps "<<full.size()<<"\n";
        }
    }
};
void witness(string line) {
    istringstream in(line);
    string tag;
    int x,y;
    if(!(in>>tag>>x>>y)) throw logic_error("missing targets");
    vector<int> factors,letters;
    if(stoi(tag)<=16) factors.push_back(stoi(tag));
    else for(char c:tag) factors.push_back(c-'0');
    int n=accumulate(factors.begin(),factors.end(),1,multiplies<int>());
    for(int a;in>>a;) {
        if(a<0 || a>=n || (!letters.empty() && letters.back()>=a))
            throw logic_error("bad alphabet");
        letters.push_back(a);
    }
    int k=int(letters.size());
    if(k>16 || min(x,y)<0 || max(x,y)>=n) throw logic_error("bad bounds");
    Fiber f,g;
    for(int i=0;i<k;++i) for(int j=i;j<k;++j) for(int h=j;h<k;++h) {
        int s=0,stride=1;
        for(int d:factors) {
            s+=stride*((letters[i]/stride+letters[j]/stride+letters[h]/stride)%d);
            stride*=d;
        }
        Row r{};
        ++r[i]; ++r[j]; ++r[h];
        if(s==x) f.insert(r,k);
        if(s==y) g.insert(r,k);
    }
    sort(f.shapes.begin(),f.shapes.end());
    sort(g.shapes.begin(),g.shapes.end());
    if(f.shapes!=g.shapes || f.rank==g.rank) throw logic_error("invalid witness");
    cout<<"triple "<<tag<<" ranks "<<f.rank<<","<<g.rank<<" rows "<<f.shapes.size()<<"\n";
}

int main() {
    for(auto f:vector<vector<int>>{{1},{2},{3},{4},{2,2},{5},{6},{7},{8},{2,4},{2,2,2},{3,3},{2,6},{2,2,2,2}})
        Census(f).run();
    for(string line;getline(cin,line);) witness(line);
}
