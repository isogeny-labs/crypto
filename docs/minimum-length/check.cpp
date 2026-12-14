// Exhaustive audit of the local cancellation rule and both witnesses.
#include <algorithm>
#include <iostream>
#include <map>
#include <set>
#include <stdexcept>
#include <vector>
using namespace std;
using Row = vector<int>;
using Rows = vector<Row>;

// Fraction-free elimination over Q. Each operation preserves row rank.
int rank_over_q(Rows a) {
    if (a.empty()) return 0;
    size_t r=0;
    for (size_t c=0;c<a.front().size();++c) {
        size_t t=r;
        while (t<a.size() && !a[t][c]) ++t;
        if (t==a.size()) continue;
        swap(a[r],a[t]);
        for (size_t i=r+1;i<a.size();++i) {
            int x=a[r][c], y=a[i][c];
            for (size_t j=c;j<a[i].size();++j) a[i][j]=x*a[i][j]-y*a[r][j];
        }
        ++r;
    }
    return int(r);
}

Rows profile(Rows a) {
    for (auto& r:a) sort(r.begin(),r.end());
    sort(a.begin(),a.end());
    return a;
}

void audit(int n) {
    Rows all;
    for (int i=0;i<n;++i) for (int j=i;j<n;++j) for (int k=j;k<n;++k) {
        Row r(n);
        ++r[i]; ++r[j]; ++r[k];
        all.push_back(r);
    }
    int m=int(all.size());
    vector<unsigned> conflicts(m);
    for (int i=0;i<m;++i) for (int j=0;j<i;++j) {
        int shared=0;
        for (int c=0;c<n;++c) shared+=min(all[i][c],all[j][c]);
        if (shared>=2) conflicts[i]|=1u<<j;
    }
    map<Rows,vector<pair<unsigned,int>>> groups;
    int families=0,pairs=0;
    for (unsigned mask=1;mask<(1u<<m);++mask) {
        Rows rows;
        bool ok=true;
        for (int i=0;i<m;++i) if (mask&(1u<<i)) {
            if (mask&conflicts[i]) {ok=false; break;}
            rows.push_back(all[i]);
        }
        if (!ok) continue;
        ++families;
        auto& others=groups[profile(rows)];
        int rank=rank_over_q(rows);
        for (auto [other,other_rank]:others) if (!(other&mask)) {
            ++pairs;
            if (rank!=other_rank) throw logic_error("disjoint profile gap");
        }
        others.emplace_back(mask,rank);
    }
    cout<<n<<" letters: "<<m<<" rows, "<<families<<" families, "<<pairs<<" pairs\n";
}

void witness(Row letters,int modulus,int length,int x,int y,int rx,int ry) {
    vector<set<Row>> fibers(modulus);
    int n=int(letters.size()),words=1;
    for (int i=0;i<length;++i) words*=n;
    for (int code=0;code<words;++code) {
        Row r(n);
        int sum=0,t=code;
        for (int j=0;j<length;++j) {
            sum+=letters[t%n];
            ++r[t%n];
            t/=n;
        }
        fibers[sum%modulus].insert(r);
    }
    Rows a(fibers[x].begin(),fibers[x].end()),b(fibers[y].begin(),fibers[y].end());
    if (profile(a)!=profile(b) || rank_over_q(a)!=rx || rank_over_q(b)!=ry)
        throw logic_error("witness failed");
    cout<<words<<" ordered words modulo "<<modulus<<", ranks "<<rx<<" and "<<ry<<'\n';
}

int main() {
    for (int n=1;n<=4;++n) audit(n);
    witness({0,1,2,3,4},7,3,5,6,5,4);
    witness({0,1,2,7},16,4,0,4,3,2);
}
