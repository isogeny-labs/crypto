// Deterministic proof checks. No key material, timing or random inputs.
#include <gmpxx.h>
#include <iostream>
#include <stdexcept>
#include <vector>

using Z = mpz_class;

void check(bool ok, const char* why) {
    if (!ok) throw std::runtime_error(why);
}

// Count affine points via a table of square-root multiplicities, plus infinity.
// The independent 2-torsion count uses the actual roots of the cubic.
struct Counts { int order = 1, two = 1; };
Counts count(int p, int a, int b, const std::vector<int>& roots) {
    Counts c;
    for (int x = 0; x < p; ++x) {
        int rhs = x * (x*x + a*x + b) % p;
        c.order += roots[rhs];
        c.two += rhs == 0;
    }
    return c;
}

void census(int p) {
    std::vector<int> roots(p);
    for (int y = 0; y < p; ++y) ++roots[y*y%p];
    int models = 0, pairs = 0, ordinary = 0, three = 0;
    for (int b = 1; b < p; ++b) {
        for (int a = 0; a < p; ++a) {
            int d = (a*a + 4*p - 4*b) % p;
            if (!d) continue;
            ++models;
            auto e = count(p,a,b,roots);
            auto f = count(p,(2*p-2*a)%p,d,roots);
            check(e.order == f.order, "order mismatch");
            bool matched = e.two == 2 && f.two == 4;
            check(matched == (roots[b] == 2 && roots[d] == 0), "root criterion");
            if (!matched) continue;
            ++pairs;
            check(e.order % 4 == 0, "order mod 4");
            ordinary += e.order != p+1;
            if ((4*a - b*b + 6*b + 3) % p == 0) {
                ++three;
                check(e.order % 3 == 0, "order mod 3");
                if (p%3 == 1) check(e.order != p+1, "trace mod 3");
            }
        }
    }
    check(models == (p-1)*(p-1) && pairs*4 == models, "model count");
    if (p%4 == 1) check(ordinary == pairs, "trace mod 4");
    int trace = 4*three - (p-3);
    check(trace*trace <= 4*p, "quartic Hasse bound");
    std::cout << p << ',' << models << ',' << pairs << ',' << ordinary
              << ',' << three << '\n';
}

const Z p = (Z(1)<<255)-19;
Z mod(Z x) { mpz_mod(x.get_mpz_t(),x.get_mpz_t(),p.get_mpz_t()); return x; }
Z inv(const Z& x) {
    Z r;
    check(mpz_invert(r.get_mpz_t(),x.get_mpz_t(),p.get_mpz_t()),"zero inverse");
    return r;
}
struct Point {
    Z x=0, y=0;
    bool inf=true;
    bool operator==(const Point&) const = default;
};
struct Curve {
    Z a,b;
    bool contains(const Point& u) const {
        return u.inf || mod(u.y*u.y-u.x*(u.x*u.x+a*u.x+b))==0;
    }
    Point add(const Point& u, const Point& v) const {
        if (u.inf) return v;
        if (v.inf) return u;
        if (u.x==v.x && mod(u.y+v.y)==0) return {};
        Z m;
        if (u.x==v.x) m=mod((3*u.x*u.x+2*a*u.x+b)*inv(2*u.y));
        else m=mod((v.y-u.y)*inv(v.x-u.x));
        Z x=mod(m*m-a-u.x-v.x);
        return {x,mod(m*(u.x-x)-u.y),false};
    }
    Point mul(Z k, Point u) const {
        Point r;
        while (k>0) {
            if (mpz_odd_p(k.get_mpz_t())) r=add(r,u);
            u=add(u,u);
            k>>=1;
        }
        return r;
    }
    Point map(const Point& u) const {
        if (u.inf || u.x==0) return {};
        Z z=inv(u.x);
        return {mod(u.x+a+b*z),mod(u.y*(1-b*z*z)),false};
    }
};

void rfc7748() {
    const Curve e{486662,1}, f{-2*e.a,e.a*e.a-4*e.b};
    const Point g{9,Z("14781619447589544791020593568409986887264606134616475288964881837755586237401"),false};
    const Z q=(Z(1)<<252)+Z("14def9dea2f79cd65812631a5cf5d3ed",16);
    const auto h=e.map(g);
    check(e.contains(g) && f.contains(h) && !h.inf, "RFC image");
    check(mpz_legendre(f.b.get_mpz_t(),p.get_mpz_t())==-1,"E nonsplit");
    for (int i : {-2,0,2})
        check(f.contains({i==0 ? Z(0) : Z(e.a+i),0,false}),"F roots");
    check(e.mul(q,g).inf && f.mul(q,h).inf,"prime order");
    check(e.map({0,0,false}).inf && e.map({}).inf,"kernel");
    Point u,v;
    for (int i=1; i<=4096; ++i) {
        u=e.add(u,g);
        v=f.add(v,h);
        check(!u.inf && !v.inf && e.contains(u) && f.contains(v),"membership");
        check(e.map(u)==v, "commutation");
        Point w=f.map(v);
        check(!w.inf && Point{mod(w.x*inv(4)),mod(w.y*inv(8)),false}==e.add(u,u),
              "dual composition");
    }
    std::cerr << "Curve25519: qG and qH at infinity, 4096 image and dual checks passed\n";
}
// A different curve over the NIST P-256 field with a flex of order three.
void p256_field() {
    const Z prime=(Z(1)<<256)-(Z(1)<<224)+(Z(1)<<192)+(Z(1)<<96)-1;
    const Z b=16, a=(157+prime)/4, y=(15+prime)/2;
    const Z d=a*a-4*b;
    check(4*a%prime==157 && 2*y%prime==15,"P-256 field coefficients");
    check(mpz_legendre(d.get_mpz_t(),prime.get_mpz_t())==-1,"P-256 field nonsplit");
    check((y*y-1-a-b)%prime==0,"point at x=1");
    const Z derivative=3+2*a+b;
    check((derivative*derivative-4*y*y*(3+a))%prime==0,"tangent flex");
    check(prime%3==1,"ordinary criterion");
    std::cerr << "P-256 field: nonsplit source and order-three point passed\n";
}
int main() {
    std::cout << "p,smooth_models,matched,ordinary_matched,three_subfamily\n";
    for (int n=5; n<=257; ++n) {
        bool prime=true;
        for (int i=2; i*i<=n; ++i) if (n%i==0) prime=false;
        if (prime) census(n);
    }
    rfc7748();
    p256_field();
}
