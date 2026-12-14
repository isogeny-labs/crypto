// Exact necessary-condition check. Compile with C++17.
#include <algorithm>
#include <array>
#include <iostream>
#include <numeric>
#include <stdexcept>
#include <vector>
using namespace std;
using V = array<int,3>;
V sub(V u, V v) {
    for (int i=0;i<3;++i) u[i]-=v[i];
    return u;
}
V apply_perm(V perm, V z) {
    return {z[perm[0]],z[perm[1]],z[perm[2]]};
}
int det(V u, V v) { return u[0]*v[1]-u[1]*v[0]; }

int main() {
    long long bases=0, starts=0, targets=0, covered=0;
    for (int q=1;q<=14;++q) for (int p=1;p<=q;++p) {
        if (gcd(p,q)!=1) continue;
        int s=p+q;
        V w{p,q,-s};
        for (V label : {V{1,0,2}, V{2,1,0}, V{0,2,1}, V{1,2,0}, V{2,0,1}})
            for (int d=3;d<=5;++d) {
                if (p<q && label[0]!=0 && label[1]!=1 && label[2]!=2) continue;
                V v=apply_perm(label,w);
                for (int& n:v) n*=d;
                int N=abs(det(w,v));
                if (N<=4*q*s) continue;
                ++bases;
                auto in_kernel=[&](V u) {
                    return det(w,u)%N==0 && det(u,v)%N==0;
                };
                for (int t=0;t<s;++t)
                    for (int x=0;4*p*s+s*x+p*t<N;++x)
                        for (int y=0;4*q*s+s*y+q*t<N;++y) {
                            if (x>=p && y>=q) continue;
                            ++starts;
                            array<V,6> row{};
                            for (int i=0;i<6;++i)
                                row[i]={x+i*p,y+i*q,(5-i)*s+t};
                            for (int j=0;j+d<6;++j) {
                                V target=apply_perm(label,row[j]);
                                if (in_kernel(sub(target,row[0]))) continue;
                                ++targets;
                                bool all=true;
                                for (V z:row) {
                                    V perm{0,1,2};
                                    bool hit=false;
                                    do {
                                        if (in_kernel(sub(apply_perm(perm,z),target))) {
                                            hit=true;
                                            break;
                                        }
                                    } while (next_permutation(perm.begin(),perm.end()));
                                    if (!hit) { all=false; break; }
                                }
                                if (all) {
                                    ++covered;
                                    cout << "Covered " << p << " " << q << " " << d << " " << x << " " << y << " " << t << " " << j << " " << label[0] << label[1] << label[2] << "\n";
                                    int m=x+y+5*s+t;
                                    auto profile=[&](V anchor) {
                                        vector<V> out;
                                        for (int a=0;a<=m;++a)
                                            for (int b=0;a+b<=m;++b) {
                                                V r{a,b,m-a-b};
                                                if (!in_kernel(sub(r,anchor))) continue;
                                                sort(r.begin(),r.end());
                                                out.push_back(r);
                                            }
                                        sort(out.begin(),out.end());
                                        return out;
                                    };
                                    auto left=profile(row[0]);
                                    if (left.size()!=6 || left!=profile(target)) continue;
                                    cerr << "Survivor " << p << ' ' << q << ' ' << d
                                         << ' ' << x << ' ' << y << ' ' << t << ' ' << j << '\n';
                                    return 1;
                                }
                            }
                        }
            }
    }
    cout << bases << " bases, " << starts << " starts, " << targets << " targets, " << covered << " covered\n";
}
