// Exhaustive fixed-sum orbit profiles, using only integer arithmetic.
#include <algorithm>
#include <array>
#include <iostream>
#include <map>
#include <set>
#include <stdexcept>
#include <vector>
using namespace std;
using Row = array<int,3>;
using Rows = vector<Row>;
using Partition = vector<int>;

int rank_of(const Rows& v) {
    if (v.size() < 3) return int(v.size());
    auto a = v[0], b = v[1];
    for (auto c : v)
        if ((b[0]-a[0])*(c[1]-a[1]) != (b[1]-a[1])*(c[0]-a[0]))
            return 3;
    return 2;
}

Rows profile(Rows rows) {
    for (auto& r : rows) sort(r.begin(), r.end());
    sort(rows.begin(), rows.end());
    return rows;
}

// Canonical labels in order of first appearance, independent of group encoding.
Partition labels(const Partition& ids) {
    map<int,int> names;
    Partition result;
    for (int id : ids) result.push_back(names.emplace(id,int(names.size())).first->second);
    return result;
}

set<Partition> direct(int limit, const Rows& rows) {
    set<Partition> result;
    for (int a=1; a*a<=limit; ++a)
        for (int b=a; a*b<=limit; b+=a)
            for (int u=1; u<a*b; ++u)
                for (int v=1; v<a*b; ++v) {
                    if (u==v) continue;
                    Partition ids;
                    for (auto r : rows) {
                        int x=(r[0]*(u/b)+r[1]*(v/b))%a;
                        int y=(r[0]*(u%b)+r[1]*(v%b))%b;
                        ids.push_back(x*b+y);
                    }
                    result.insert(labels(ids));
                }
    return result;
}

void check(int m) {
    int limit=m*(m/2);
    Rows rows;
    for (int x=0; x<=m; ++x)
        for (int y=0; x+y<=m; ++y) rows.push_back({x,y,m-x-y});
    vector<Rows> fibers(limit+1);
    set<Partition> observed;
    long long lattices=0, mixed=0, probes=0;
    for (int a=1; a<=limit; ++a)
        for (int b=1; a*b<=limit; ++b)
            for (int h=0; h<a; ++h) {
                auto id = [=](int x, int y) {
                    int t=(x-(y/b)*h)%a;
                    return (t<0 ? t+a : t)*b + y%b;
                };
                if (!id(1,0) || !id(0,1) || id(1,0)==id(0,1)) continue;
                ++lattices;
                Partition ids;
                for (auto r : rows) {
                    int z=id(r[0],r[1]);
                    fibers[z].push_back(r);
                    if (m<=10) ids.push_back(z);
                }
                if (m<=10) observed.insert(labels(ids));
                vector<int> two, three;
                for (int j=0; j<a*b; ++j) {
                    auto& f=fibers[j];
                    if (f.size()>=3) (rank_of(f)==2 ? two : three).push_back(j);
                }
                if (!two.empty() && !three.empty()) {
                    ++mixed;
                    set<Rows> candidates;
                    for (int j : two) candidates.insert(profile(fibers[j]));
                    for (int j : three)
                        if (candidates.count(profile(fibers[j]))) {
                            cout << "Witness " << m << ' ' << a << ' ' << b << ' ' << h << ' ' << j << endl;
                            throw logic_error("rank gap");
                        }
                    probes+=three.size();
                }
                for (int j=0; j<a*b; ++j) fibers[j].clear();
            }
    if (m<=10 && observed!=direct(limit,rows)) throw logic_error("partition mismatch");
    cout << m << ' ' << limit << ' ' << lattices << ' ' << mixed << ' ' << probes << endl;
}

int main() {
    cout << "length index_bound lattices mixed rank3_profiles\n";
    for (int m=1; m<=48; ++m) check(m);
}
