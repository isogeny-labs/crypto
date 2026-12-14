// g++ -std=c++17 -O2 -Wall -Wextra -pedantic check.cpp -o check && ./check
#include <algorithm>
#include <array>
#include <cassert>
#include <iostream>
#include <map>
#include <vector>
using namespace std;
using Row = array<int, 4>;
using Rows = vector<Row>;

Rows profile(Rows rows) {
    for (auto& row : rows) sort(row.begin(), row.end());
    sort(rows.begin(), rows.end());
    return rows;
}

// Nonempty rows of weight four on three letters have rank three
// precisely when their first two coordinates span an affine plane.
int rank3(const Rows& rows) {
    if (rows.size() < 3) return int(rows.size());
    auto a = rows[0], b = rows[1];
    for (auto c : rows)
        if ((b[0]-a[0])*(c[1]-a[1]) != (b[1]-a[1])*(c[0]-a[0]))
            return 3;
    return 2;
}

int main() {
    int cases = 0;
    // Encode C_a x C_b by x*b+y. The first letter is zero.
    for (int a = 1; a*a <= 16; ++a)
        for (int b = a; a*b <= 16; b += a)
            for (int u = 1; u < a*b; ++u)
                for (int v = u+1; v < a*b; ++v) {
                    vector<Rows> fibers(a*b);
                    for (int i = 0; i <= 4; ++i)
                        for (int j = 0; i+j <= 4; ++j) {
                            int x = (i*(u/b)+j*(v/b)) % a;
                            int y = (i*(u%b)+j*(v%b)) % b;
                            fibers[x*b+y].push_back({4-i-j,i,j,0});
                        }
                    map<Rows,int> ranks;
                    for (const auto& rows : fibers) {
                        auto entry = ranks.emplace(profile(rows), rank3(rows));
                        if (entry.first->second != rank3(rows)) return 1;
                    }
                    ++cases;
                }
    cout << cases << " three-letter cases passed\n";
    vector<Rows> fibers(16);
    for (int i = 0; i <= 4; ++i)
        for (int j = 0; i+j <= 4; ++j)
            for (int k = 0; i+j+k <= 4; ++k)
                fibers[(i+2*j+7*k)%16].push_back({4-i-j-k,i,j,k});
    Rows zero{{4,0,0,0},{1,0,1,2},{0,2,0,2}};
    Rows four{{2,0,2,0},{1,2,1,0},{0,4,0,0}};
    if (fibers[0] != zero || fibers[4] != four || profile(zero) != profile(four))
        return 2;
    cout << "Four-letter witness verified\n";
}
