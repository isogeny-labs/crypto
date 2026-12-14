#include <functional>
#include <algorithm>
#include <array>
#include <iostream>
#include <numeric>
#include <set>
#include <stdexcept>
#include <string>
#include <sstream>
#include <vector>
using namespace std;
using Row=array<long long,11>;
using Key=array<int,13>;
set<Key> gaps;
struct Fiber {
    int shape[4]{};
    vector<Row> rows;
    void add(int i,int j,int h) {
        Row r{};
        ++r[i]; ++r[j]; ++r[h];
        ++shape[1+(i==j)+(j==h)];
        rows.push_back(r);
    }
    int rank() const {
        auto a=rows;
        int r=0;
        for(int j=0;j<11;++j) {
            int b=r;
            while(b<int(a.size()) && !a[b][j]) ++b;
            if(b==int(a.size())) continue;
            swap(a[r],a[b]);
            for(int i=r+1;i<int(a.size());++i) if(a[i][j]) {
                long long c=a[i][j],g=0;
                for(int h=j;h<11;++h) {
                    a[i][h]=a[r][j]*a[i][h]-c*a[r][h];
                    g=gcd(g,a[i][h]);
                }
                if(g) for(int h=j;h<11;++h) a[i][h]/=g;
            }
            ++r;
        }
        return r;
    }
    bool same(const Fiber& b) const {return equal(shape,shape+4,b.shape);}
};

Fiber bins[1024];
vector<int> a;
int count_sets=0;
void audit() {
    ++count_sets;
    vector<int> used;
    for(int i=0;i<int(a.size());++i) for(int j=0;j<=i;++j) for(int h=0;h<=j;++h) {
        int x=a[i]^a[j]^a[h];
        auto& b=bins[x];
        if(b.rows.empty()) used.push_back(x);
        b.add(h,j,i);
    }
    // Only targets outside the alphabet can have no constant triple.
    vector<pair<int,int>> seen;
    for(int x:used) {
        auto& b=bins[x];
        if(!b.shape[3] && b.rows.size()>=3) {
            int r=b.rank();
            for(auto [y,t]:seen) if(t!=r && b.same(bins[y])) {
                if(a.size()!=11 || a.back()>=32 || a.back()<16) throw logic_error("unexpected gap");
                Key key={r<t?x:y,r<t?y:x};
                copy(a.begin(),a.end(),key.begin()+2);
                gaps.insert(key);
            }
            seen.emplace_back(x,r);
        }
    }
    for(int x:used) {
        auto& b=bins[x];
        b.rows.clear();
        fill(b.shape,b.shape+4,0);
    }
}
// Build sorted subsets one bit at a time. Every power of two is mandatory.
void extend(int power) {
    if(a.size()>1) audit();
    if(a.size()==11) return;
    for(int x=a.back()+1;x<=power;++x) {
        a.push_back(x);
        extend(power+(x==power?power:0));
        a.pop_back();
    }
}

void frames(const Key& rep) {
    set<Key> images;
    int frames=0, stabilizer=0;
    for(int o=2;o<13;++o) {
        int inverse[32],span[32]={};
        fill(inverse,inverse+32,-1);
        inverse[0]=0;
        auto build=[&](auto& self,int size)->void {
            if(size==32) {
                ++frames;
                Key image=rep;
                for(int& v:image) v=inverse[v^rep[o]];
                sort(image.begin()+2,image.end());
                stabilizer+=image==rep;
                images.insert(image);
                return;
            }
            for(int i=2;i<13;++i) {
                int v=rep[i]^rep[o];
                if(inverse[v]!=-1) continue;
                for(int j=0;j<size;++j) {
                    span[j+size]=span[j]^v;
                    inverse[span[j+size]]=j+size;
                }
                self(self,2*size);
                for(int j=size;j<2*size;++j) inverse[span[j]]=-1;
            }
        };
        build(build,1);
    }
    if(!stabilizer || images.size()*stabilizer!=unsigned(frames)) throw logic_error("frames");
    for(auto& x:images) if(!gaps.erase(x)) throw logic_error("missing or duplicate");
    cout<<"frames "<<frames<<" stabilizer "<<stabilizer<<" normalized "<<images.size()
        <<" ambient "<<319979520/stabilizer<<"\n";
}
void example(string tag,int x,int y,vector<int> letters) {
    vector<int> ds;
    if(stoi(tag)<=16) ds.push_back(stoi(tag));
    else for(char c:tag) ds.push_back(c-'0');
    int n=accumulate(ds.begin(),ds.end(),1,multiplies<int>());
    if(min(x,y)<0 || max(x,y)>=n || letters.size()>11 || letters.empty()
        || !is_sorted(letters.begin(),letters.end()) || letters.front()<0 || letters.back()>=n
        || adjacent_find(letters.begin(),letters.end())!=letters.end()) throw logic_error("bounds");
    Fiber f,g;
    for(int i=0;i<int(letters.size());++i) for(int j=0;j<=i;++j) for(int h=0;h<=j;++h) {
        int s=0,w=1;
        for(int d:ds) {
            s+=w*((letters[i]/w+letters[j]/w+letters[h]/w)%d);
            w*=d;
        }
        if(s==x) f.add(h,j,i);
        if(s==y) g.add(h,j,i);
    }
    if(!f.same(g) || f.rank()==g.rank()) throw logic_error("example");
    cout<<tag<<" "<<letters.size()<<" letters "<<f.shape[1]<<","<<f.shape[2]<<","<<f.shape[3]
        <<" ranks "<<f.rank()<<","<<g.rank()<<"\n";
}
int main() {
    a={0};
    extend(1);
    cout<<"sets "<<count_sets<<" gaps "<<gaps.size()<<"\n";
    for(int i=0;i<2;++i) {
        Key rep{};
        for(int& v:rep) if(!(cin>>v)) throw logic_error("representative");
        example("22222",rep[0],rep[1],vector<int>(rep.begin()+2,rep.end()));
        frames(rep);
    }
    if(!gaps.empty()) throw logic_error("unclassified");
    string line;
    getline(cin,line);
    while(getline(cin,line)) {
        istringstream in(line);
        string tag;
        int x,y;
        if(!(in>>tag>>x>>y)) throw logic_error("input");
        vector<int> letters;
        for(int v;in>>v;) letters.push_back(v);
        example(tag,x,y,letters);
    }
}
