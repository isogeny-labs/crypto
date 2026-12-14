// Independent enumeration. No label symmetry reduction or lattice echelon code.
#include <algorithm>
#include <array>
#include <iostream>
#include <map>
#include <numeric>
#include <set>
#include <stdexcept>
#include <vector>
using namespace std;
using Row=array<int,4>;
using Mask=unsigned long long;
using Pair=pair<Mask,Mask>;
vector<Row> rows;
map<Row,int> ids;
map<vector<int>,array<vector<Mask>,5>> profiles;
Mask bit(int i) {return 1ULL<<i;}

int rank_q(vector<Row> m) {
    int r=0;
    for(int j=0;j<4;++j) {
        int t=r;
        while(t<int(m.size()) && !m[t][j]) ++t;
        if(t==int(m.size())) continue;
        swap(m[r],m[t]);
        for(int i=r+1;i<int(m.size());++i) {
            int a=m[r][j],b=m[i][j],g=0;
            for(int k=0;k<4;++k) {
                m[i][k]=a*m[i][k]-b*m[r][k];
                g=gcd(g,m[i][k]);
            }
            if(g) for(int& x:m[i]) x/=g;
        }
        ++r;
    }
    return r;
}
vector<Row> expand(Mask m) {
    vector<Row> out;
    for(int i=0;i<35;++i) if(m&bit(i)) out.push_back(rows[i]);
    return out;
}
int families=0;
Row diff(Row x,Row y) {
    for(int i=0;i<4;++i) x[i]-=y[i];
    return x;
}
struct Span {
    vector<Row> gens;
    array<int,4> divisors{1,0,0,0};
    void append(Row x) {
        for(int i=0;i<3;++i) divisors[1]=gcd(divisors[1],x[i]);
        for(int i=0;i<int(gens.size());++i) {
            Row y=gens[i];
            Row cross{x[1]*y[2]-x[2]*y[1],x[2]*y[0]-x[0]*y[2],x[0]*y[1]-x[1]*y[0],0};
            for(int n:cross) divisors[2]=gcd(divisors[2],n);
            for(int j=0;j<i;++j)
                divisors[3]=gcd(divisors[3],inner_product(cross.begin(),cross.end(),gens[j].begin(),0));
        }
        gens.push_back(x);
    }
    void add(Mask m) {
        auto r=expand(m);
        for(size_t i=1;i<r.size();++i) append(diff(r[i],r.front()));
    }
    bool contains(Row x) const {
        Span enlarged=*this;
        enlarged.append(x);
        return divisors==enlarged.divisors;
    }
    bool possible(Mask m) const {
        if(divisors[3] && divisors[3]<4) return false;
        for(int i=0;i<4;++i) for(int j=0;j<i;++j) {
            Row x{}; x[i]=1; x[j]=-1;
            if(contains(x)) return false;
        }
        Row base=expand(m).front();
        for(int i=0;i<35;++i) if(!(m&bit(i)) && contains(diff(rows[i],base))) return false;
        return true;
    }
};
Mask triples[35]{};
int closed=0;
void enumerate(int start,Mask m,Mask used) {
    if(m) {
        ++families;
        Span span;
        span.add(m);
        if(span.possible(m)) {
            ++closed;
            auto r=expand(m);
            vector<int> shapes;
            for(auto x:r) shapes.push_back(inner_product(x.begin(),x.end(),x.begin(),0));
            sort(shapes.begin(),shapes.end());
            profiles[shapes][rank_q(r)].push_back(m);
        }
    }
    for(int i=start;i<35;++i) if(!(used&triples[i]))
        enumerate(i+1,m|bit(i),used|triples[i]);
}

set<Pair> formal,actual;
int group_count=0,alphabets=0;
void inspect(const vector<int>& factors,int n) {
    ++group_count;
    int sum[16][16]{};
    for(int a=0;a<n;++a) for(int b=0;b<n;++b) {
        int stride=1;
        for(int q:factors) {
            sum[a][b]+=stride*(((a/stride)+(b/stride))%q);
            stride*=q;
        }
    }
    int hits=0;
    for(int i=0;i<n;++i) for(int j=i+1;j<n;++j)
    for(int k=j+1;k<n;++k) for(int h=k+1;h<n;++h) {
        ++alphabets;
        Row letters{i,j,k,h};
        Mask fibers[16]{};
        for(int code=0;code<256;++code) {
            Row r{};
            int t=code,s=0;
            for(int l=0;l<4;++l,t/=4) {
                ++r[t%4];
                s=sum[s][letters[t%4]];
            }
            fibers[s]|=bit(ids.at(r));
        }
        map<vector<Row>,vector<pair<int,Mask>>> seen;
        for(int s=0;s<n;++s) {
            auto r=expand(fibers[s]);
            int rank=rank_q(r);
            for(auto& x:r) sort(x.begin(),x.end());
            sort(r.begin(),r.end());
            for(auto [prev,mask]:seen[r]) if(prev!=rank) {
                ++hits;
                Row p{0,1,2,3};
                do {
                    auto rename=[&](Mask m) {
                        Mask out=0;
                        for(auto x:expand(m)) {
                            Row y{};
                            for(int a=0;a<4;++a) y[p[a]]=x[a];
                            out|=bit(ids.at(y));
                        }
                        return out;
                    };
                    Mask a=rename(mask),b=rename(fibers[s]);
                    if(prev>rank) swap(a,b);
                    actual.emplace(a,b);
                } while(next_permutation(p.begin(),p.end()));
            }
            seen[r].emplace_back(rank,fibers[s]);
        }
    }
    if(hits) {
        cout<<"factors";
        for(int q:factors) cout<<" "<<q;
        cout<<": "<<hits<<" witnesses\n";
    }
}
void groups(vector<int> factors,int product,int last) {
    if(product>=4) inspect(factors,product);
    for(int q=(last==1?2:last);q*product<=16;q+=last) {
        factors.push_back(q);
        groups(factors,q*product,q);
        factors.pop_back();
    }
}
int main() {
    map<Row,int> three;
    for(int code=0;code<256;++code) {
        Row r{};
        for(int j=0,t=code;j<4;++j,t/=4) ++r[t%4];
        if(ids.count(r)) continue;
        int id=int(rows.size());
        ids[r]=id; rows.push_back(r);
        for(int j=0;j<4;++j) if(r[j]) {
            Row x=r; --x[j];
            auto it=three.emplace(x,int(three.size())).first;
            triples[id]|=bit(it->second);
        }
    }
    if(rows.size()!=35 || three.size()!=20) throw logic_error("row count");
    enumerate(0,0,0);
    int tested=0,deficient=0;
    for(auto& entry:profiles) {
        auto& g=entry.second;
        for(int r=1;r<4;++r) for(int s=r+1;s<=4;++s)
            for(Mask a:g[r]) for(Mask b:g[s]) if(!(a&b)) {
                ++tested;
                Span span;
                span.add(a); span.add(b);
                if(!span.possible(a)||!span.possible(b)) continue;
                formal.emplace(a,b);
                if(!span.divisors[3]) ++deficient;
            }
    }
    cout<<families<<" families, "<<closed<<" individually closed, "<<tested<<" pairs\n";
    cout<<formal.size()<<" survivors, "<<deficient<<" deficient\n";
    groups({},1,1);
    cout<<group_count<<" groups, "<<alphabets<<" alphabets, "<<actual.size()<<" labeled pairs realized\n";
    if(actual!=formal || actual.empty()) throw logic_error("incomplete classification");
}
