// Standalone small-field checks. Bounds here assume 5 <= p <= 31.
#include <algorithm>
#include <array>
#include <cassert>
#include <iostream>
#include <vector>
using namespace std;

int mod(int x, int p) { return (x % p + p) % p; }
using Poly = vector<int>; // constant first
void trim(Poly& f) {
    while (!f.empty() && !f.back()) f.pop_back();
}
bool smooth(int p, int a, int b) {
    Poly f{1,a,b,0,0,0,1}, g{a,2*b%p,0,0,0,6%p};
    while (!g.empty()) {
        while (f.size() >= g.size()) {
            int lead = f.back();
            for (int& v : f) v = v*g.back()%p;
            for (size_t j=0; j<g.size(); ++j) {
                int& v = f[f.size()-g.size()+j];
                v = mod(v-lead*g[j],p);
            }
            trim(f);
        }
        swap(f,g);
    }
    return f.size()==1;
}

// Encode u+v sqrt(d) as u+p*v.
int count_points(int p, int a, int b, bool extension) {
    int d=2, q=extension?p*p:p;
    vector<int> squares(q);
    for (int i=0;i<p;i++) squares[i*i%p]++;
    while (squares[d]) ++d;
    auto mul=[&](int x,int y) {
        int u=x%p,v=x/p,s=y%p,t=y/p;
        return (u*s+d*v*t)%p+p*((u*t+v*s)%p);
    };
    auto add=[&](int x,int y) {
        return (x%p+y%p)%p+p*((x/p+y/p)%p);
    };
    for (int i=p;i<q;i++) squares[mul(i,i)]++;
    int n=2;
    for (int x=0;x<q;x++) {
        int y=1;
        for (int c : {0,0,0,b,a,1}) y=add(mul(x,y),c);
        n+=squares[y];
    }
    return n;
}

// In F_l[z]/(Weil), require 1,z^m,z^(2m),z^(3m) independent.
// A nonzero determinant modulo any one prime suffices for each m.
bool absolute(int p,int A,int B) {
    int D=A*A-4*(B-2*p);
    if (D<=0) return false;
    for (int i=0;i*i<=D;i++) if (i*i==D) return false;
    array<bool,43> ok{};
    for (int l : {101,103,107,109,113}) {
        using Row=array<int,4>;
        Row rel{-p*p,p*A,-B,A};
        array<Row,127> powers{};
        powers[0][0]=1;
        for (int i=1;i<=126;i++) {
            auto prev=powers[i-1];
            for (int j=0;j<4;j++)
                powers[i][j]=mod((j?prev[j-1]:0)+prev[3]*rel[j],l);
        }
        for (int m=1;m<=42;m++) {
            Row u=powers[m],v=powers[2*m],w=powers[3*m];
            int det=u[1]*(v[2]*w[3]-v[3]*w[2])
                   -u[2]*(v[1]*w[3]-v[3]*w[1])
                   +u[3]*(v[1]*w[2]-v[2]*w[1]);
            if (det%l) ok[m]=true;
        }
    }
    return all_of(ok.begin()+1,ok.end(),[](bool x){return x;});
}

bool run(int p,int a,int b) {
    if (!smooth(p,a,b)) return false;
    int n=count_points(p,a,b,false), n2=count_points(p,a,b,true);
    int A=p+1-n, B=(A*A+n2-p*p-1)/2;
    assert(2*B==A*A+n2-p*p-1);
    bool simple=absolute(p,A,B);
    if (a && !simple) return false;
    assert(simple==(a!=0));
    // For t=y-x^3 finite, 2t x^3 - b x^2 - a x + t^2-1 = 0.
    // Count distinct rational roots and multiplicities, including infinity.
    int split=0,pair=0,cycle=0,dbl=0,triple=1; // pole at infinity minus
    int fixed=1,conj=0,branch=0,lifts=0;
    for (int t=0;t<p;t++) {
        int roots=(t==0), mult=roots;
        for (int x=0;x<p;x++) {
            if (((2*t*x-b)*x*x-a*x+t*t-1)%p) continue;
            roots++; mult++;
            if ((6*t*x*x-2*b*x-a)%p==0) {
                mult++;
                if ((6*t*x-b)%p==0) mult++;
            }
        }
        // Independent discriminant check for a binary cubic, including t=0.
        int u=2*t,v=-b,w=-a,z=(t*t-1)%p;
        int disc=mod(v*v*w*w-4*u*w*w*w-4*v*v*v*z-27*u*u*z*z+18*u*v*w*z,p);
        bool square=false;
        for (int i=1;i<p;i++) square |= (i*i%p==disc);
        assert((!disc)==(roots<mult));
        if (disc) assert(square==(roots!=1));
        if (roots<mult) {
            assert(mult==3);
            if (roots==1) triple++; else dbl++;
        } else if (roots==3) split++;
        else if (roots==1) pair++;
        else { assert(!roots); cycle++; }
    }
    // Control: hyperelliptic pencil plus fixed P=(0,1).
    // x=0 gives 2P+iota(P). Infinity has two distinct rational points.
    for (int x=0;x<p;x++) {
        int x2=x*x%p, f=mod(x2*x2*x2+b*x2+a*x+1,p);
        int r=0;
        for (int y=0;y<p;y++) r+=(y*y%p==f);
        if (mod(f-2*a*x,p)==f) lifts+=r;
        if (!x) continue;
        if (!r) conj++; else if (r==1) branch++; else fixed++;
    }
    assert(lifts==(a?2:n-2));
    assert(split+pair+cycle+dbl+triple==p+1);
    assert(3*split+pair+2*dbl+triple==n);
    assert(fixed+conj+branch+1==p+1 && 2*fixed+branch+2==n);
    // Distinct rational theta pairs with coincident Kummer sum and difference.
    int collisions=branch*(n-branch)+branch*(branch-1)/2;
    cout<<p<<' '<<a<<' '<<b<<' '<<n<<' '<<n2<<' '<<A<<' '<<B<<' '
        <<lifts<<' '<<split<<' '<<pair<<' '<<cycle<<' '<<dbl<<' '
        <<triple<<' '<<6*split<<' '<<fixed<<' '<<conj<<' '<<branch<<' '<<6*fixed<<' '<<collisions<<'\n';
    return true;
}
int main() {
    cout<<"p a b N1 N2 A B lifts 111 12 3 double triple ord fixed111 fixed12 branch fixedOrd collisions\n";
    assert(!smooth(31,0,1));
    for (auto [p,a] : vector<pair<int,int>>{{11,3},{13,2},{17,4},{19,1},{23,1},{29,1}}) {
        if (!run(p,0,1) || !run(p,a,1)) return 1;
    }
}
