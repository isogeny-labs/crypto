// Independent enumeration of all small quotient lattices, including
// those in which two formal letters have the same image.
#include <algorithm>
#include <array>
#include <iostream>
#include <map>
#include <stdexcept>
#include <vector>
using namespace std;
using Row=array<int,3>;
using Rows=vector<Row>;

int main() {
    long long kernels=0, profiles=0;
    for (int m=3;m<=21;++m) {
        int bound=m*(m/3);
        vector<Rows> fibers(bound+1);
        for (int a=1;a<=bound;++a)
            for (int b=1;a*b<=bound;++b)
                for (int h=0;h<a;++h) {
                    ++kernels;
                    for (int y=0;y<=m;++y) {
                        int shift=(y/b)*h%a;
                        for (int x=0;x+y<=m;++x) {
                            int label=((x+a-shift)%a)*b+y%b;
                            fibers[label].push_back({x,y,m-x-y});
                        }
                    }
                    map<Rows,bool> seen;
                    for (int j=0;j<a*b;++j) {
                        auto& f=fibers[j];
                        if (f.size()==4) {
                            ++profiles;
                            bool line=true;
                            for (auto z:f)
                                if ((z[0]-f[0][0])*(f[1][1]-f[0][1]) !=
                                    (z[1]-f[0][1])*(f[1][0]-f[0][0])) line=false;
                            for (auto& z:f) sort(z.begin(),z.end());
                            sort(f.begin(),f.end());
                            if (seen.emplace(f,line).first->second!=line)
                                throw logic_error("rank gap");
                        }
                        f.clear();
                    }
                }
    }
    cout << kernels << " length-lattice pairs, " << profiles << " four-row fibers\n";
}
