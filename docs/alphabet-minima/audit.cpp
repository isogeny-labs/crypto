// Character-space audit of all new exclusions.
#include <algorithm>
#include <array>
#include <iostream>
#include <numeric>
#include <stdexcept>
#include <vector>
using namespace std;
using Vec=array<int,8>; // entries 1..k-1, with zero at index 0
using Mat=vector<Vec>;
using Row=array<long long,8>;
int rankQ(vector<Row> a) {
    int r=0;
    for(int j=0;j<8;++j) {
        int b=r;
        while(b<int(a.size()) && !a[b][j]) ++b;
        if(b==int(a.size())) continue;
        swap(a[r],a[b]);
        for(int i=r+1;i<int(a.size());++i) if(a[i][j]) {
            long long v=a[i][j],g=0;
            for(int l=j;l<8;++l) {
                a[i][l]=a[i][l]*a[r][j]-v*a[r][l];
                g=gcd(g,a[i][l]);
            }
            if(g) for(auto& c:a[i]) c/=g;
        }
        ++r;
    }
    return r;
}

struct Audit {
    int k;
    long long spaces=0,distinct=0,compared=0;
    struct Triple {int a,b,c;};
    vector<Triple> triples;
    explicit Audit(int size):k(size) {
        for(int i=0;i<k;++i) for(int j=i;j<k;++j)
            for(int h=j;h<k;++h) triples.push_back({i,j,h});
    }
    void check(const Mat& m,const vector<int>& mods) {
        ++spaces;
        for(int i=0;i<k;++i) for(int j=0;j<i;++j) {
            bool same=true;
            for(auto& v:m) if(v[i]!=v[j]) {same=false;break;}
            if(same) return;
        }
        ++distinct;
        int keys[120]{};
        for(int r=0;r<int(m.size());++r) {
            const auto& v=m[r];
            int p=mods[r],t=0;
            for(auto [i,j,h]:triples) {
                keys[t]=keys[t]*p+(v[i]+v[j]+v[h])%p;
                ++t;
            }
        }
        // Attach the triple index to its sum, then sort into complete fibers.
        int n=int(triples.size());
        for(int i=0;i<n;++i) keys[i]=128*keys[i]+i;
        sort(keys,keys+n);
        vector<pair<array<int,3>,int>> seen;
        for(int i=0,j;i<n;i=j) {
            j=i+1;
            while(j<n && keys[j]/128==keys[i]/128) ++j;
            if(j-i<3) continue;
            array<int,3> profile{};
            vector<Row> rows;
            for(int h=i;h<j;++h) {
                auto [a,b,c]=triples[keys[h]%128];
                ++profile[(a==b)+(b==c)];
                Row row{};
                ++row[a];++row[b];++row[c];
                rows.push_back(row);
            }
            int r=rankQ(rows);
            for(auto& [s,t]:seen) if(s==profile) {
                ++compared;
                if(r!=t) throw logic_error("unexpected gap");
            }
            seen.emplace_back(profile,r);
        }
    }
    void report(const char* group) {
        cout<<group<<" k "<<k<<" spaces "<<spaces<<" distinct "<<distinct
            <<" comparisons "<<compared<<"\n";
    }
};

template<class F> void rref(int n,int p,F visit) {
    for(int mask=0;mask<(1<<n);++mask) {
        Mat m;
        vector<pair<int,int>> free_cells;
        for(int j=1;j<=n;++j) {
            if(mask>>(j-1)&1) {m.push_back({});m.back()[j]=1;}
            else for(int i=0;i<int(m.size());++i) free_cells.emplace_back(i,j);
        }
        auto fill_cells=[&](auto& self,int pos)->void {
            if(pos==int(free_cells.size())) {visit(m,mask);return;}
            auto [i,j]=free_cells[pos];
            for(int x=0;x<p;++x) {m[i][j]=x;self(self,pos+1);}
        };
        fill_cells(fill_cells,0);
    }
}

void four() {
    Audit audit(6);
    rref(5,2,[&](const Mat& v,int pivots) {
        // V = order-two characters divided by 2, U = reductions mod 2.
        rref(int(v.size()),2,[&](const Mat& coeff,int lead) {
            Mat m;
            vector<int> mods;
            for(auto& c:coeff) {
                Vec row{};
                for(int j=0;j<int(v.size());++j) if(c[j+1])
                    for(int t=1;t<=5;++t) row[t]^=v[j][t];
                m.push_back(row);
                mods.push_back(4);
            }
            for(int j=0;j<int(v.size());++j) if(!(lead>>j&1)) {
                m.push_back(v[j]);mods.push_back(2);
            }
            int bits=int(coeff.size())*(5-int(v.size()));
            for(int mask=0;mask<(1<<bits);++mask) {
                int b=0;
                for(int i=0;i<int(coeff.size());++i) for(int j=1;j<=5;++j)
                    if(!(pivots>>(j-1)&1)) m[i][j]=(m[i][j]&1)+2*((mask>>b++)&1);
                audit.check(m,mods);
            }
        });
    });
    audit.report("exponent-dividing-4");
}
void small() {
    for(int k:{7,8}) {
        Audit audit(k);
        for(int mask=1;mask<65536;mask+=2) if(__builtin_popcount(unsigned(mask))==k) {
            // Use all subsets containing zero of C4 x C2 x C2.
            Mat m(3);
            int t=0;
            for(int i=0;i<16;++i) if(mask>>i&1) {
                m[0][t]=i%4;m[1][t]=i/4%2;m[2][t]=i/8;
                ++t;
            }
            audit.check(m,{4,2,2});
        }
        audit.report("C4xC2xC2");
    }
}
int main() {
    for(int p:{3,5,11}) for(int k=6;k<=(p==3?7:6);++k) {
        Audit audit(k);
        rref(k-1,p,[&](const Mat& m,int) {audit.check(m,vector<int>(m.size(),p));});
        cout<<p<<" ";audit.report("elementary");
    }
    Audit mixed(6);
    rref(5,2,[&](const Mat& v,int) {
        rref(5,3,[&](const Mat& u,int) {
            if(u.size()>1) return;
            Mat m=v;
            m.insert(m.end(),u.begin(),u.end());
            vector<int> mods(v.size(),2);
            if(!u.empty()) mods.push_back(3);
            mixed.check(m,mods);
        });
    });
    mixed.report("binary-times-C3");
    four();
    small();
}
