// C++17. Exhaustive checks for the bounded cases in README.md.
#include <algorithm>
#include <iostream>
#include <functional>
#include <numeric>
#include <stdexcept>
#include <vector>
using namespace std;
using Row = vector<int>;
using Rows = vector<Row>;

void require(bool ok) {
    if (!ok) throw logic_error("fiber check failed");
}

struct Group {
    Row mod;
    int size() const {
        return accumulate(mod.begin(), mod.end(), 1, multiplies<int>());
    }
    int add(int x, int y) const {
        int z = 0, stride = 1;
        for (int n : mod) {
            z += ((x%n + y%n)%n)*stride;
            x /= n;
            y /= n;
            stride *= n;
        }
        return z;
    }
};

void parts(int n, int bound, Row prefix, Rows& out) {
    if (!n) out.push_back(prefix);
    for (int i = min(n,bound); i > 0; --i) {
        prefix.push_back(i);
        parts(n-i,i,prefix,out);
        prefix.pop_back();
    }
}

int check(const Group& g, int m) {
    int n = g.size(), total = 1;
    for (int i = 0; i < m; ++i) total *= n;
    Rows types;
    parts(m,m,{},types);
    Rows character(n,Row(types.size()));
    vector<Rows> profiles(n);
    for (int id = 0; id < total; ++id) {
        Row word;
        int sum = 0, code = id;
        for (int j = 0; j < m; ++j) {
            word.push_back(code%n);
            sum = g.add(sum,code%n);
            code /= n;
        }
        if (is_sorted(word.begin(),word.end())) {
            Row counts(n);
            for (int x : word) ++counts[x];
            sort(counts.begin(),counts.end());
            profiles[sum].push_back(counts);
        }
        // Use a permutation with consecutive blocks as its cycles.
        for (size_t k = 0; k < types.size(); ++k) {
            int start = 0;
            bool fixed = true;
            for (int len : types[k]) {
                for (int j = 1; j < len; ++j)
                    if (word[start+j] != word[start]) fixed = false;
                start += len;
            }
            if (fixed) ++character[sum][k];
        }
    }
    for (auto& p : profiles) sort(p.begin(),p.end());
    for (size_t k = 0; k < types.size(); ++k) {
        int d = 0;
        for (int c : types[k]) d = gcd(d,c);
        for (int r = 0; r < n; ++r) {
            int x = r, expected = 1;
            for (int q : g.mod) {
                int h = gcd(d,q);
                expected *= (x%q)%h ? 0 : h;
                x /= q;
            }
            for (size_t j = 1; j < types[k].size(); ++j) expected *= n;
            require(character[r][k] == expected);
        }
    }
    bool uniform = true;
    for (int r = 0; r < n; ++r)
        for (int s = 0; s < n; ++s) {
            bool equal = character[r] == character[s];
            require(equal == (profiles[r] == profiles[s]));
            uniform &= equal;
        }
    require(uniform == (gcd(m,n) == 1));
    return n*int(types.size());
}

int det(const Rows& matrix, int n) {
    Row p(n);
    iota(p.begin(),p.end(),0);
    int sum = 0;
    do {
        int term = 1;
        for (int i = 0; i < n; ++i) {
            term *= matrix[i][p[i]];
            for (int j = 0; j < i; ++j)
                if (p[j] > p[i]) term = -term;
        }
        sum += term;
    } while (next_permutation(p.begin(),p.end()));
    return sum;
}

int main() {
    vector<Group> groups{{{2,2}},{{2,3}},{{2,4}},{{2,2,2}}};
    for (int n = 1; n <= 8; ++n) groups.push_back({{n}});
    int checks = 0;
    for (const auto& g : groups)
        for (int m = 1; m <= 5; ++m) checks += check(g,m);
    require(checks == 1116);
    vector<Rows> fibers(7);
    for (int i = 0; i < 5; ++i)
        for (int j = i; j < 5; ++j)
            for (int k = j; k < 5; ++k) {
                Row counts(5);
                ++counts[i]; ++counts[j]; ++counts[k];
                fibers[(i+j+k)%7].push_back(counts);
            }
    auto a = fibers[5], b = fibers[6];
    require(a.size() == 5 && b.size() == 5);
    require(det(a,5) == 21 && det(b,4) == 6);
    for (int j = 0; j < 5; ++j)
        require(-b[0][j]+b[1][j]+b[2][j]-2*b[3][j]+b[4][j] == 0);
    for (auto rows : {&a,&b}) {
        for (auto& row : *rows) sort(row.begin(),row.end());
        sort(rows->begin(),rows->end());
    }
    require(a == b);
    cout << checks << " checks passed. Restricted ranks 5 and 4 verified.\n";
}
