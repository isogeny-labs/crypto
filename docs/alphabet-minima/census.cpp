#include <algorithm>
#include <array>
#include <iostream>
#include <stdexcept>
#include <vector>
using namespace std;
using Row=array<long long,8>;
struct Fiber {
    int shape[4]{}, rank=0;
    Row basis[8]{};
    void add(int i,int j,int h) {
        ++shape[1+(i==j)+(j==h)];
        Row r{};
        ++r[i]; ++r[j]; ++r[h];
        for(int b=0;b<8;++b) if(r[b]) {
            if(!basis[b][b]) {basis[b]=r; ++rank; return;}
            auto v=r[b];
            for(int c=b;c<8;++c) r[c]=(r[c]*basis[b][b]-v*basis[b][c])%2147483647;
        }
    }
};
struct Search {
    vector<int> f,stride,a;
    int n=1,k;
    vector<int> ids;
    long long sets=0;
    bool mixed;
    int sum(int x,int y,int z) const {
        int s=0;
        for(int q=0;q<int(f.size());++q) {
            int w=stride[q],d=f[q];
            s+=w*((x/w+y/w+z/w)%d);
        }
        return s;
    }
    void inspect() {
        ++sets;
        int rows[120][3],next[120],targets[120],head[120],count[120]{};
        int used=0,m=0;
        for(int i=0;i<k;++i) for(int j=0;j<=i;++j) for(int h=0;h<=j;++h) {
            int s=sum(a[i],a[j],a[h]);
            int& b=ids[s];
            if(b<0) {b=used++;targets[b]=s;head[b]=-1;}
            ++count[b];
            next[m]=head[b];head[b]=m;
            rows[m][0]=i;rows[m][1]=j;rows[m][2]=h;
            ++m;
        }
        int freq[121]{};
        for(int b=0;b<used;++b) {ids[targets[b]]=-1; ++freq[count[b]];}
        vector<pair<int,Fiber>> list;
        for(int b=0;b<used;++b) if(count[b]>=3 && freq[count[b]]>1) {
            Fiber t;
            for(int h=head[b];h>=0;h=next[h]) t.add(rows[h][0],rows[h][1],rows[h][2]);
            for(auto& [s,u]:list) if(u.rank!=t.rank && equal(t.shape,t.shape+4,u.shape)) {
                throw logic_error("unexpected gap");
            }
            list.emplace_back(targets[b],t);
        }
    }
    void extra(int start) {
        int left=k-int(a.size());
        if(!left) {inspect();return;}
        for(int x=start;x+left<=n;++x) if(find(a.begin(),a.end(),x)==a.end()) {
            a.push_back(x); extra(x+1); a.pop_back();
        }
    }
    void basis(int i) {
        if(i==int(f.size())) {extra(1);return;}
        for(int v=0;v<stride[i];++v) {
            bool ok=true;
            if(mixed && v>=3) continue;
            if(!mixed) for(int j=0;j<i;++j)
                if((v/stride[j])%f[j]>=f[j]/f[i]) ok=false;
            if(!ok) continue;
            a.push_back(stride[i]+v); basis(i+1); a.pop_back();
        }
    }
    void run(vector<int> factors,int letters,bool colors=false) {
        f=factors;k=letters;mixed=colors;
        cout<<"k "<<k<<" group";
        for(int d:f) {cout<<" "<<d;stride.push_back(n);n*=d;}
        ids.assign(n,-1);
        a={0};
        basis(mixed?1:0);
        cout<<" sets "<<sets<<" gaps 0"<<endl;
    }
};
int main() {
    for(int p:{3,5,11}) for(int k=6;k<=(p==3?7:6);++k)
        for(int d=1;d<k;++d) Search().run(vector<int>(d,p),k);
    for(int d=1;d<=5;++d) {
        vector<int> f(d,2);
        f.insert(f.begin(),3);
        Search().run(f,6,true);
    }
    for(int k=6;k<=8;++k) for(int d=1;d<k;++d)
        for(int b=1;b<=d;++b) {
            if(k>6 && (b>1 || d>3)) continue;
            vector<int> f(d,2);
            fill_n(f.begin(),b,4);
            Search().run(f,k);
        }
}
