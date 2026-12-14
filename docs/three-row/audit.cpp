// Independent dual certificates. Evaluate each configuration on unit inputs
// to obtain linear forms. Certify signs by adding multiples of the equations.
#include <array>
#include <iostream>
#include <numeric>
#include <stdexcept>
using namespace std;
using Vec = array<long long,5>;
using Point = array<int,3>;
const Point labels[]={{1,0,2},{2,1,0},{0,2,1},{2,0,1},{1,2,0}};

bool certify(Vec f, Vec e, Vec g) {
    auto valid=[&](long long x,long long y,long long d) {
        if (!d) return false;
        for(int k=0;k<5;++k) {
            auto value=d*f[k]+x*e[k]+y*g[k];
            if(d>0 ? value<0 : value>0) return false;
        }
        return true;
    };
    if(valid(0,0,1)) return true;
    for(int i=0;i<5;++i) {
        if(valid(-f[i],0,e[i]) || valid(0,-f[i],g[i])) return true;
        for(int j=0;j<i;++j)
            if(valid(g[i]*f[j]-g[j]*f[i],e[j]*f[i]-e[i]*f[j],
                     e[i]*g[j]-e[j]*g[i])) return true;
    }
    return false;
}

int main() {
    int excluded=0, forced=0;
    for(auto r:labels) for(auto s:labels) for(auto t:labels) {
        Point perm[]={r,s,t};
        Vec source[3]{}, target[3]{}, u[3]{}, v[3]{}, step[3]{};
        // Unit inputs in order p, q-p, x, y, tail. Anchor at the last row.
        for(int k=0;k<5;++k) {
            int p=(k==0), q=p+(k==1);
            Point w{p,q,-p-q}, image[3];
            for(int i=0;i<3;++i) {
                Point z{(k==2)+i*p,(k==3)+i*q,(k==4)+(2-i)*(p+q)};
                for(int j=0;j<3;++j) {
                    image[i][j]=z[perm[i][j]];
                    if(i==2) source[j][k]=z[j];
                }
            }
            for(int j=0;j<3;++j) {
                target[j][k]=image[2][j];
                u[j][k]=image[0][j]-image[2][j];
                v[j][k]=image[1][j]-image[2][j];
                step[j][k]=-w[j];
            }
        }
        for(int a=-3;a<=3;++a) for(int b=-3;b<=3;++b) {
            if(abs(a+b)>3 || gcd(a,b)!=1) continue;
            Vec e{},g{};
            for(int k=0;k<5;++k) {
                e[k]=a*u[1][k]+b*v[1][k]-step[1][k];
                g[k]=a*u[2][k]+b*v[2][k]-step[2][k];
            }
            bool impossible=certify({-1,-1,0,0,0},e,g);
            for(auto l:perm) {
                if(l==Point{0,2,1}) impossible|=certify({-1,0,0,0,0},e,g);
                if(l==Point{1,0,2}) impossible|=certify({0,-1,0,0,0},e,g);
            }
            if(impossible) { ++excluded; continue; }
            bool covered=false;
            for(int i=-3;i<=3 && !covered;++i) for(int j=-3;j<=3 && !covered;++j) {
                if(!i && !j) continue;
                for(int side=0;side<2;++side) {
                    if(side==0 && ((i==a && j==b)||(i==2*a && j==2*b))) continue;
                    if(side==1 && ((i==1 && !j)||(!i && j==1))) continue;
                    bool ok=true;
                    for(int h=0;h<3 && ok;++h) {
                        Vec f=side ? target[h] : source[h];
                        for(int k=0;k<5;++k) f[k]+=i*u[h][k]+j*v[h][k];
                        ok=certify(f,e,g);
                    }
                    if(ok) { covered=true; break; }
                }
            }
            if(!covered) throw logic_error("missing dual certificate");
            ++forced;
        }
    }
    cout<<excluded<<" excluded, "<<forced<<" forced by dual certificates\n";
    if(excluded+forced!=3000) throw logic_error("case count");
}
