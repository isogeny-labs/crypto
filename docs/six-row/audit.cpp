// Independent cross-check using one residue per fiber and all word lengths
// under the normalized mass bound. No permutation matching or choice of start.
#include <algorithm>
#include <array>
#include <iostream>
#include <map>
#include <numeric>
#include <set>
#include <stdexcept>
#include <vector>
using namespace std;
using Row = array<int,3>;
using Rows = vector<Row>;

int main() {
    long long cases=0, sixes=0;
    for (int q=1;q<=14;++q) for (int p=1;p<=q;++p) {
        if (gcd(p,q)!=1) continue;
        const int s=p+q;
        set<int> indices;
        for (int D : {q*(s+p),p*(s+q),s*(q-p)})
            for (int d=3;d<=5;++d)
                if (d*D>4*q*s) indices.insert(d*D);
        for (int N:indices) {
            // Adding the two strict directional inequalities gives m < s+2N/s.
            for (int m=5*s; m*s<s*s+2*N; ++m) {
                ++cases;
                vector<Rows> fibers(N);
                for (int x=0;x<=m;++x)
                    for (int y=0;y<=m-x;++y) {
                        int id=((p*y-q*x)%N+N)%N;
                        fibers[id].push_back({x,y,m-x-y});
                    }
                map<Rows,bool> seen;
                for (auto& rows:fibers) {
                    if (rows.size()!=6) continue;
                    ++sixes;
                    bool line=true;
                    for (auto z:rows)
                        if ((z[0]-rows[0][0])*(rows[1][1]-rows[0][1]) !=
                            (z[1]-rows[0][1])*(rows[1][0]-rows[0][0])) line=false;
                    for (auto& z:rows) sort(z.begin(),z.end());
                    sort(rows.begin(),rows.end());
                    if (seen.emplace(rows,line).first->second!=line)
                        throw logic_error("six-row gap");
                }
            }
        }
    }
    cout << cases << " quotient-length pairs, " << sixes << " six-row fibers\n";
}
