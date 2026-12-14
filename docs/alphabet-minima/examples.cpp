#include <functional>
#include <algorithm>
#include <array>
#include <iostream>
#include <numeric>
#include <stdexcept>
#include <string>
#include <sstream>
#include <vector>
using namespace std;
using Row=array<long long,11>;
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
    string line;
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
