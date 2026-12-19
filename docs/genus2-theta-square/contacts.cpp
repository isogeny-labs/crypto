#ifdef NDEBUG
#error "Assertions must be enabled"
#endif
#include <array>
#include <cassert>
#include <gmpxx.h>
#include <iostream>
#include <vector>

// Evaluate H^0(4W) at P, Q and S = bar(R). Its determinant, corrected
// for the moving diagonals, tests effectiveness of 4W-P-Q-S. This class
// is R+2W-P-Q. The determinant calculation uses no surface equations.
namespace {
using Q = mpq_class;
using Roots = std::array<int,5>;
using Poly = std::array<Q,11>;
using Row = std::array<Q,3>;
using Table = std::array<Poly,3>;

Poly product(const Poly &p, const Poly &q) {
  Poly a{};
  for (std::size_t i = 0; i < p.size(); ++i)
    for (std::size_t j = 0; i+j < p.size(); ++j)
      a[i+j] += p[i] * q[j];
  return a;
}

int order(const Poly &s) {
  for (std::size_t i = 0; i < s.size(); ++i)
    if (s[i] != 0) return static_cast<int>(i);
  return -1;
}

// With Y = t^k sqrt(d) B(t), B(0) = sign, solve Y^2=f(X).
// At infinity the input is t^10 f(t^-2), and k is measured for t^5 Y.
Q lift(const Poly &f, int k, int sign) {
  assert(order(f) == 2*k);
  assert(sign == 1 || sign == -1);
  Q d = f[2*k];
  Poly b{};
  b[k] = sign;
  for (std::size_t i = 2*k+1; i < f.size(); ++i) {
    Q w = 0;
    for (std::size_t j = k+1; j < i-k; ++j) w += b[j] * b[i-j];
    b[i-k] = (f[i] / d - w) / (2*sign);
  }
  Poly check = product(b,b);
  for (std::size_t i = 0; i < f.size(); ++i) assert(d*check[i] == f[i]);
  return d;
}

struct Point {
  int x;
  int sign;  // 0 for a branch or W
  bool infinity;
  int conjugate;
  Table sections;
};

Table chart(const Roots &roots, int leading, int x, int sign, bool infinity) {
  Poly u{}, v{};
  if (infinity) {
    // Local frame t^-4 for O(4W), with X=t^-2.
    u[0] = 1;
    v[2] = 1;
  } else {
    u[0] = x;
    u[sign ? 1 : 2] = 1;
    v[0] = 1;
  }
  Poly f{leading};
  for (int a : roots) {
    Poly linear = u;
    for (std::size_t i = 0; i < u.size(); ++i) linear[i] -= a*v[i];
    f = product(f,linear);
  }
  Q d = lift(f, (!infinity && !sign) ? 1 : 0, sign ? sign : 1);
  if (infinity) assert(d == leading);
  return {product(v,v), product(u,v), product(u,u)};
}

Row row(const Point &p, int n) {
  return {p.sections[0][n],p.sections[1][n],p.sections[2][n]};
}

Q determinant(const Row &a, const Row &b, const Row &c) {
  return a[0]*(b[1]*c[2]-b[2]*c[1]) + a[1]*(b[2]*c[0]-b[0]*c[2])
       + a[2]*(b[0]*c[1]-b[1]*c[0]);
}

void check(const char *name, const Roots &roots, int leading) {
  std::vector<Point> points;
  auto append = [&](int x, int sign, bool infinity) {
    int index = static_cast<int>(points.size());
    points.push_back({x,sign,infinity,index+sign,chart(roots,leading,x,sign,infinity)});
  };
  append(0,0,true);
  for (int x : roots) append(x,0,false);
  for (int x : {-4,5,6,8}) {
    append(x,1,false);
    append(x,-1,false);
  }
  const int n = static_cast<int>(points.size());
  for (const auto &p : points) {
    const Point &q = points[p.conjugate];
    assert(q.x == p.x && q.infinity == p.infinity && q.sign == -p.sign);
  }
  int totals = 0, self = 0, doubles = 0, simple = 0, diagonals = 0;
  int signErrors = 0, lostJet = 0, atW = 0, branch = 0;
  for (int i = 0; i < n; ++i) for (int j = 0; j < n; ++j) {
    const bool zeroClass = (points[i].conjugate == j);
    Row a = row(points[i],0);
    Row b = row(points[j],i == j ? 1 : 0); // length-two evaluation at a double point
    int degree = 0;
    for (int k = 0; k < n; ++k) {
      Poly raw{};
      // All three normalized entries have degree at most four.
      for (int m = 0; m <= 4; ++m) raw[m] = determinant(a,b,row(points[k],m));
      int v = order(raw);
      if (zeroClass) {
        assert(v == -1);
        ++self;
        continue;
      }
      // Divided differences at moving coincident points. The expected
      // order comes independently from the multiplicity of bar(S) in P+Q.
      int collision = (i == k) + (j == k);
      assert(v >= collision);
      int actual = v - collision;
      int r = points[k].conjugate;
      int expected = (i == r) + (j == r);
      assert(actual == expected);
      degree += actual;
      ++totals;
      if (actual == 2) ++doubles;
      if (actual == 1) ++simple;
      if (actual && points[r].infinity) ++atW;
      if (actual && !points[r].infinity && !points[r].sign) ++branch;
      if (collision) { assert(v != expected); ++diagonals; }
      if (collision != expected) { assert(actual != collision); ++signErrors; }
      if (i == j) {
        assert(determinant(a,row(points[j],0),row(points[k],v)) == 0);
        assert(raw[v] != 0);
        ++lostJet;
      }
    }
    assert(degree == (zeroClass ? 0 : 2));
  }
  assert(totals == n*n*(n-1) && self == n*n && doubles == n-6);
  assert(simple + 2*doubles == 2*n*(n-1) && branch && atW);
  assert(diagonals && signErrors && lostJet);
  std::cout << name << " tested " << totals << " moving cuts, " << simple
            << " simple, " << doubles << " double, " << atW << " at W, "
            << branch << " finite branch contacts, " << self << " zero determinants\n"
            << "rejected " << diagonals << " missing diagonal corrections, "
            << signErrors << " wrong signs, " << lostJet << " lost derivative rows\n";
}

void node() {
  // Y^2 = X^2 (X-1)(X-2)(X-3). Both normalized branches have X=t.
  Poly f{};
  f[2] = 1;
  for (int a : {1,2,3}) f = product(f, Poly{-a,1});
  assert(order(f) == 2);
  Q d = lift(f,1,1);
  assert(d == -6 && lift(f,1,-1) == d);
  // A false smooth ramification chart X=t^2 forces Y to have order two.
  // Both coordinate derivatives would then be zero.
  Poly wrong{};
  for (int i = 0; i <= 5; ++i) wrong[2*i] = f[i];
  assert(order(wrong) == 4 && lift(wrong,2,1) == d);
  std::cout << "node has two normalization branches, singular ramification chart rejected\n";
}
}

int main() {
  check("A",{-2,-1,0,1,2},1);
  check("4B",{0,1,3,4,7},4);
  node();
}
