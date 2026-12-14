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
using Row=array<int,5>;
using Mask=unsigned long long;
using Pair=pair<Mask,Mask>;
vector<Row> rows;
map<Row,int> ids;
map<vector<int>,array<vector<Mask>,6>> profiles;
Mask bit(int i) {return 1ULL<<i;}

int rank_q(vector<Row> m) {
    int r=0;
    for(int j=0;j<5;++j) {
        int t=r;
        while(t<int(m.size()) && !m[t][j]) ++t;
        if(t==int(m.size())) continue;
        swap(m[r],m[t]);
        for(int i=r+1;i<int(m.size());++i) {
            int a=m[r][j],b=m[i][j],g=0;
            for(int k=0;k<5;++k) {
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
void enumerate(int start,Mask m,Mask used) {
    if(m) {
        ++families;
        auto r=expand(m);
        vector<int> shapes;
        for(auto x:r) shapes.push_back(count(x.begin(),x.end(),0));
        sort(shapes.begin(),shapes.end());
        profiles[shapes][rank_q(r)].push_back(m);
    }
    for(int i=start;i<35;++i) {
        Mask pairs=0;
        for(int j=0;j<5;++j) for(int k=0;k<=j;++k)
            if(rows[i][j] && rows[i][k]>(j==k)) pairs|=bit(5*j+k);
        if(!(used&pairs)) enumerate(i+1,m|bit(i),used|pairs);
    }
}
int minor4(Row a,Row b,Row c,Row d) {
    // Cauchy expansion along the first two rows.
    auto f=[](Row x,Row y,int i,int j){return x[i]*y[j]-x[j]*y[i];};
    return f(a,b,0,1)*f(c,d,2,3)-f(a,b,0,2)*f(c,d,1,3)
          +f(a,b,0,3)*f(c,d,1,2)+f(a,b,1,2)*f(c,d,0,3)
          -f(a,b,1,3)*f(c,d,0,2)+f(a,b,2,3)*f(c,d,0,1);
}
Row diff(Row a,Row b) {
    for(int i=0;i<5;++i) a[i]-=b[i];
    return a;
}
// Update the gcd of maximal minors on adjoining one row.
int append_gcd(const vector<Row>& m,Row x,int g) {
    for(int i=2;i<int(m.size());++i) for(int j=1;j<i;++j) for(int k=0;k<j;++k) {
        g=gcd(g,minor4(m[k],m[j],m[i],x));
        if(g==1) return g;
    }
    return g;
}
int test(Mask a,Mask b) {
    vector<Row> m;
    int g=0;
    for(auto mask:{b,a}) {
        auto list=expand(mask);
        for(size_t i=1;i<list.size();++i) {
            Row x=diff(list[i],list[0]);
            g=append_gcd(m,x,g);
            m.push_back(x);
            if(g && g<5) return 0;
        }
    }
    if(!g) throw logic_error("missing full rank");
    for(int i=0;i<5;++i) for(int j=0;j<i;++j) {
        Row x{}; x[i]=1; x[j]=-1;
        if(append_gcd(m,x,g)==g) return 0;
    }
    for(auto mask:{a,b}) {
        auto anchor=expand(mask).front();
        for(int i=0;i<35;++i) if(!(mask&bit(i)))
            if(append_gcd(m,diff(rows[i],anchor),g)==g) return 0;
    }
    return g;
}

set<Pair> survivors, realized;
set<array<int,7>> orbits;
int witnesses=0;
void inspect(Row letters) {
    array<Mask,7> fiber{};
    for(int i=0;i<35;++i)
        fiber[inner_product(letters.begin(),letters.end(),rows[i].begin(),0)%7]|=bit(i);
    for(int i=0;i<7;++i) for(int j=0;j<7;++j) {
        if(rank_q(expand(fiber[i]))>=rank_q(expand(fiber[j]))) continue;
        auto shape=[](Mask mask){
            auto f=expand(mask);
            for(auto& r:f) sort(r.begin(),r.end());
            sort(f.begin(),f.end());
            return f;
        };
        if(shape(fiber[i])!=shape(fiber[j])) continue;
        realized.insert({fiber[i],fiber[j]});
        if(!is_sorted(letters.begin(),letters.end())) continue;
        ++witnesses;
        array<int,7> best; best.fill(7);
        for(int u=1;u<7;++u) for(int t=0;t<7;++t) {
            array<int,7> key{};
            for(int k=0;k<5;++k) key[k]=(u*letters[k]+t)%7;
            sort(key.begin(),key.begin()+5);
            key[5]=(u*i+3*t)%7; key[6]=(u*j+3*t)%7;
            best=min(best,key);
        }
        orbits.insert(best);
    }
}
int main() {
    for(int code=0;code<125;++code) {
        Row x{};
        for(int n=code,k=0;k<3;++k,n/=5) ++x[n%5];
        if(!ids.count(x)) {ids[x]=int(rows.size());rows.push_back(x);}
    }
    enumerate(0,0,0);
    int tested=0;
    for(auto& entry:profiles) {
        auto& group=entry.second;
        for(int r=1;r<=4;++r) for(int s=r+1;s<=5;++s)
            for(Mask a:group[r]) for(Mask b:group[s]) if(!(a&b)) {
                if(r!=4 || s!=5) throw logic_error("unexpected ranks");
                ++tested;
                int g=test(a,b);
                if(!g) continue;
                if(g!=7) throw logic_error("unexpected index");
                survivors.insert({a,b});
            }
    }
    array<int,7> order{0,1,2,3,4,5,6};
    do {
        if(order[5]<order[6]) inspect({order[0],order[1],order[2],order[3],order[4]});
    } while(next_permutation(order.begin(),order.end()));
    if(survivors.empty() || realized!=survivors || orbits.size()!=1)
        throw logic_error("classification mismatch");
    cout<<families<<" families, "<<tested<<" pairs, "<<survivors.size()<<" survivors\n";
    cout<<witnesses<<" alphabet/target pairs, "<<orbits.size()<<" affine orbit\n";
}
