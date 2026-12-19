#ifdef NDEBUG
#error "Assertions must be enabled"
#endif
#include <array>
#include <cassert>
#include <gmpxx.h>
#include <iostream>
#include <vector>

// Exact jets in Q[t]. All comparisons after one division by t stop
// before the last coefficient. The axes and quadratics are independent
// of the Lean definitions.
namespace {
using Q = mpq_class;
constexpr int precision = 22;
constexpr int depth = 20;
struct Jet {
  std::array<Q, precision> a{};
  Jet() = default;
  Jet(int c) { a[0] = c; }
  Jet(const Q &c) { a[0] = c; }
  static Jet variable(int e, int scale = 1) {
    assert(0 <= e && e < precision);
    Jet r;
    r.a[e] = scale;
    return r;
  }
  Jet operator-() const {
    Jet r;
    for (int i = 0; i < precision; ++i) r.a[i] = -a[i];
    return r;
  }
  Jet operator+(const Jet &x) const {
    Jet r;
    for (int i = 0; i < precision; ++i) r.a[i] = a[i] + x.a[i];
    return r;
  }
  Jet operator-(const Jet &x) const { return *this + (-x); }
  Jet operator*(const Jet &x) const {
    Jet r;
    for (int i = 0; i < precision; ++i) if (a[i] != 0)
      for (int j = 0; i + j < precision; ++j)
        if (x.a[j] != 0) r.a[i+j] += a[i] * x.a[j];
    return r;
  }
  Jet operator/(const Jet &x) const {
    assert(x.a[0] != 0);
    Jet r;
    for (int i = 0; i < precision; ++i) {
      Q c = a[i];
      for (int j = 1; j <= i; ++j) c -= x.a[j] * r.a[i-j];
      r.a[i] = c / x.a[0];
    }
    return r;
  }
  Jet over_t() const {
    assert(a[0] == 0);
    Jet r;
    for (int j = 1; j < precision; ++j) r.a[j-1] = a[j];
    return r;
  }
  int order() const {
    for (int j = 0; j < depth; ++j) if (a[j] != 0) return j;
    return depth;
  }
  bool operator==(const Jet &x) const { return (*this-x).order() == depth; }
  bool operator!=(const Jet &x) const { return !(*this == x); }
};

Jet root(const Jet &s, const Q &lead) {
  assert(lead != 0 && lead * lead == s.a[0]);
  Jet r(lead);
  for (int i = 1; i < precision; ++i) {
    Q q = s.a[i];
    for (int j = 1; j < i; ++j) q -= r.a[j] * r.a[i-j];
    r.a[i] = q / (2 * lead);
  }
  assert(r*r == s);
  return r;
}

using F = std::vector<Q>;
void trim(F &p) {
  while (!p.empty() && p.back() == 0) p.pop_back();
}

int repeated_degree(const F &f) {
  F a = f, b;
  for (unsigned i = 1; i < f.size(); ++i) b.push_back(f[i] * i);
  while (!b.empty()) {
    while (a.size() >= b.size()) {
      Q k = a.back() / b.back();
      for (unsigned j = 0; j < b.size(); ++j) a[a.size()-b.size()+j] -= k*b[j];
      trim(a);
    }
    a.swap(b);
  }
  return static_cast<int>(a.size())-1;
}

Jet eval(const F &f, const Jet &x) {
  Jet r;
  for (auto i = f.rbegin(); i != f.rend(); ++i) r = r*x + Jet(*i);
  return r;
}

struct Point {
  int x, y;
};
struct Quadratic {
  Jet b, c;
  Jet at(const Jet &x) const { return (x+b)*x+c; }
};
struct Line {
  Jet b, c;
  Jet at(const Jet &x) const { return b*x+c; }
};
using Poly = std::array<Jet, 6>;

// Divide by a monic quadratic and check both coefficients of the remainder.
std::array<Jet,4> quotient(Poly f, const Quadratic &a) {
  std::array<Jet,4> w;
  for (int i = 3; i >= 0; --i) {
    w[i] = f[i+2];
    f[i+1] = f[i+1] - a.b*w[i];
    f[i] = f[i] - a.c*w[i];
  }
  assert(f[0] == 0 && f[1] == 0);
  return w;
}

std::array<Jet,4> cubic(const F &f, const Quadratic &a, const Line &v) {
  Poly z;
  for (int i = 0; i <= 5; ++i) z[i] = f[i];
  z[0] = z[0] - v.c*v.c;
  z[1] = z[1] - Jet(2)*v.b*v.c;
  z[2] = z[2] - v.b*v.b;
  return quotient(z,a);
}

// Interpolate a parabola through P, Q and the moving point at infinity
// X = 1/t², Y = B/t⁵. Work with t times that parabola until its pole
// cancels in the remainder. The other two roots give the chart datum.
void origin(const F &f, Point p, Point q, int lead) {
  Jet t = Jet::variable(1), u = t*t, B = root(eval(F(f.rbegin(),f.rend()),u),lead);
  const Jet lambda(f[5]);
  Quadratic pair{-(p.x+q.x),p.x*q.x};
  Jet m = Jet(p.y-q.y) / Jet(p.x-q.x);
  Line L{m,Jet(p.y)-m*p.x};
  Jet k = (B - t*u*(L.b+u*L.c))/(Jet(1)+u*(pair.b+u*pair.c));
  std::array<Jet,3> poly{t*L.c+k*pair.c,t*L.b+k*pair.b,k};
  Poly z;
  for (int i = 0; i <= 5; ++i) z[i] = u*Jet(f[i]);
  for (int i = 0; i < 3; ++i)
    for (int j = 0; j < 3; ++j) z[i+j] = z[i+j] - poly[i]*poly[j];
  auto H = quotient(z,pair);
  // H(X) = lambda * (u*X - 1) * A(X). Read upward from the constant term.
  Jet c = -H[0]/lambda;
  Quadratic a{u*c-H[1]/lambda,c};
  assert(H[2] == lambda*(u*a.b-Jet(1)) && H[3] == lambda*u);
  Line v{(poly[1]-k*a.b).over_t(),(poly[0]-k*a.c).over_t()};
  auto w = cubic(f,a,v);
  assert(a.b.a[0] == pair.b.a[0] && a.c.a[0] == pair.c.a[0]);
  assert(v.at(p.x).a[0] == -p.y && v.at(q.x).a[0] == -q.y);

  Jet N = a.at(p.x), D = Jet(p.y)-v.at(p.x);
  Jet shift = w[2]+lambda*Jet(p.x+q.x);
  Jet den = D*D-N*N*shift;
  assert(N.order() == 1 && den.a[0] == 4*p.y*p.y);
  auto recover = [&](const Jet &denominator, const Jet &numerator) {
    Jet x = lambda*numerator/denominator;
    Jet y = (lambda*N*D/denominator)*(Jet(1)+x*(a.b+x*a.c))+x*x*(v.b+x*v.c);
    return x == u && y == t*B;
  };
  assert(recover(den,N*N));
  assert(!recover(den,N)); // missing multiplicity
  assert(!recover(den+N*N,N*N)); // changed shift
  assert(!recover(den,-(N*N)));
  assert(eval(F(f.rbegin(),f.rend()),u)*u == t*B*t*B);
}

void incidence(const F &f, Point p, Point q, int e, int scale) {
  Jet change = Jet::variable(e,scale);
  Jet x = Jet(p.x)+change, y = root(eval(f,x),p.y);
  // R + conjugate(Q) in the chart centered at P + conjugate(Q).
  Quadratic a{-(x+q.x),x*q.x};
  Jet m = (-y-q.y)/(x-q.x);
  Line v{m,-y-m*x};
  assert(v.at(x) == -y && v.at(q.x) == q.y);
  cubic(f,a,v);
  Jet cut = a.at(p.x);
  assert(cut.order() == e);
  assert(cut == change*Jet(q.x-p.x));
  assert(cut != -change*Jet(q.x-p.x));
  assert((cut*cut).order() == 2*e);
  assert(a.at(q.x).order() == depth);
  assert(-a.b-q.x == x && -v.at(-a.b-q.x) == y);
}

void check(const char *name, const F &f, int leadingRoot, std::vector<int> xs, int ordinate) {
  assert(f.size() == 6 && repeated_degree(f) == 0);
  std::vector<Point> points;
  for (int x : xs) {
    assert(eval(f,x) == ordinate*ordinate);
    for (int sign : {-1,1}) points.push_back({x,sign*ordinate});
  }
  int poles = 0, cuts = 0;
  for (auto p : points) for (auto q : points) if (p.x != q.x) {
    for (int s : {-1,1}) {
      origin(f,p,q,s*leadingRoot);
      ++poles;
    }
    for (int e = 1; e <= 4; ++e) for (int s : {-3,-1,1,2}) {
      incidence(f,p,q,e,s);
      ++cuts;
    }
  }
  assert(poles == 160 && cuts == 1280);
  std::cout << name << " pole-inverses=" << poles << " corruptions-rejected=" << poles*3
            << " contacts=" << cuts << " wrong-sign=" << cuts
            << " doubled-order=" << cuts << " wrong-root=" << cuts << '\n';
}

F model(const std::vector<int> &roots, int lead, int ordinate) {
  F f{lead};
  for (int a : roots) {
    F g(f.size()+1);
    for (unsigned j = 0; j < f.size(); ++j) {
      g[j+1] += f[j];
      g[j] -= a*f[j];
    }
    f.swap(g);
  }
  f[0] += ordinate*ordinate;
  return f;
}
} // namespace

int main() {
  std::vector<int> a{-2,-1,0,1,2}, b{0,1,3,4,7};
  check("A+1",model(a,1,1),1,a,1);
  check("4B+9",model(b,4,3),2,b,3);
  // At a node the local ideal (x,y) cannot be generated by x.
  // The slopes on the two branches disagree, so y/x is not regular.
  F f{0,0,1,-1,0,1};
  assert(repeated_degree(f) == 1);
  Jet t = Jet::variable(1);
  Jet y = t*root(eval({1,-1,0,1},t),1);
  assert(y*y == eval(f,t) && (-y)*(-y) == eval(f,t));
  assert(y.over_t().a[0] != (-y).over_t().a[0]);
  std::cout << "node repeated-degree=1 branches=2 incompatible-residues=1\n";
}
