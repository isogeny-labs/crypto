// Independent finite checks for the seven-row proof. No external dependencies.
#include <algorithm>
#include <array>
#include <iostream>
#include <numeric>
#include <set>
#include <stdexcept>
#include <vector>
using namespace std;
using V = array<int,3>;
using Poly = array<int,3>; // coefficients in ascending order

void require(bool ok) {
    if (!ok) throw logic_error("seven-row check failed");
}

// Generate the determinant polynomials from the action itself by interpolation.
int value(V perm, int p, int q) {
    V w{p,q,-p-q};
    return abs(p*w[perm[1]]-q*w[perm[0]]);
}

Poly polynomial(V perm) {
    int c=value(perm,0,1), end=value(perm,1,1);
    int b=value(perm,1,2)-3*c-end;
    return {c,b,end-c-b};
}

int main() {
    V perm{0,1,2};
    vector<Poly> polys;
    while (next_permutation(perm.begin(),perm.end())) {
        auto f=polynomial(perm);
        for (int q=1; q<=64; ++q)
            for (int p=0; p<=q; ++p)
                require(value(perm,p,q)==f[0]*q*q+f[1]*p*q+f[2]*p*p);
        polys.push_back(f);
    }
    set<vector<int>> patterns;
    int words=0;
    for (int code=0; code<78125; ++code) {
        array<int,5> last{-9,-9,-9,-9,-9};
        vector<int> gaps;
        int n=code;
        for (int i=0; i<7; ++i) {
            int label=n%5;
            n/=5;
            if (last[label]>=0) gaps.push_back(i-last[label]);
            last[label]=i;
        }
        sort(gaps.begin(),gaps.end());
        if (gaps.front()<4) continue;
        patterns.insert(gaps);
        ++words;
    }
    require(patterns==set<vector<int>>{{4,4},{4,5},{4,6},{5,5},{4,4,4}});
    int mixed=0;
    for (int d : {5,6})
        for (auto f : polys)
            for (auto g : polys) {
                int c=4*f[0]-d*g[0], b=4*f[1]-d*g[1], a=4*f[2]-d*g[2];
                require(a || b || c);
                // Rational root theorem, including the case of zero constant.
                if (!a) { a=b; b=c; c=0; }
                if (!a) continue; // nonzero constant
                int bound=abs(c ? c : b);
                for (int p=1; p<=bound; ++p)
                    for (int q=p+1; q<=abs(a); ++q)
                        require(a*p*p+b*p*q+c*q*q!=0);
                ++mixed;
            }
    int slopes=0;
    for (int q=2; q<=512; ++q)
        for (int p=1; p<q; ++p) {
            if (gcd(p,q)>1) continue;
            int h=p*p+p*q+q*q;
            for (int gap=1; gap<=6; ++gap)
                require((gap*(q*q-p*p))%h!=0);
            ++slopes;
        }
    cout << words << " words, " << patterns.size() << " gap patterns, "
         << mixed << " mixed equations, " << slopes << " primitive slopes\n";
}
