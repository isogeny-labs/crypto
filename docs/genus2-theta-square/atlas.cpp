#ifdef NDEBUG
#error "This checker requires assertions"
#endif
#include <array>
#include <cassert>
#include <gmpxx.h>
#include <iostream>
#include <vector>

// Arithmetic in Q(sqrt(d)). The two ordinary points above x=5 are
// conjugates. Branch points and all polynomial coefficients lie in Q.
namespace {
using Q = mpq_class;
struct K {
  static Q d;
  Q a, b;
  K(int n = 0) : a(n), b(0) {}
  K(Q x, Q y) : a(x), b(y) {}
  K operator-() const { return {-a, -b}; }
  K operator+(const K &x) const { return {a + x.a, b + x.b}; }
  K operator-(const K &x) const { return *this + (-x); }
  K operator*(const K &x) const {
    return {a * x.a + d * b * x.b, a * x.b + b * x.a};
  }
  K operator/(const K &x) const {
    Q norm = x.a * x.a - d * x.b * x.b;
    assert(norm != 0);
    return *this * K(x.a / norm, -x.b / norm);
  }
  bool operator==(const K &x) const { return a == x.a && b == x.b; }
  bool operator!=(const K &x) const { return !(*this == x); }
};
Q K::d = 1;
using Poly = std::array<K, 7>;
int deg(const Poly &p) {
  for (int i = 6; i >= 0; --i)
    if (p[i] != 0)
      return i;
  return -1;
}
Poly operator+(Poly a, const Poly &b) {
  for (int j = 0; j <= 6; ++j)
    a[j] = a[j] + b[j];
  return a;
}
Poly operator-(Poly a, const Poly &b) {
  for (int j = 0; j <= 6; ++j)
    a[j] = a[j] - b[j];
  return a;
}
Poly operator*(const Poly &a, const Poly &b) {
  Poly z{};
  int m = deg(a), n = deg(b);
  assert(m + n <= 6);
  for (int i = 0; i <= m; ++i)
    for (int j = 0; j <= n; ++j)
      z[i + j] = z[i + j] + a[i] * b[j];
  return z;
}
K eval(const Poly &p, K x) {
  K z;
  for (int i = deg(p); i >= 0; --i)
    z = z * x + p[i];
  return z;
}
Poly prime(const Poly &p) {
  Poly q{};
  for (int i = 1; i <= 6; ++i)
    q[i - 1] = K(i) * p[i];
  return q;
}
Poly divide(Poly a, const Poly &b) {
  const int n = deg(b);
  assert(n >= 0 && b[n] == 1);
  Poly q{};
  for (int j = deg(a); j >= n; --j) {
    q[j - n] = a[j];
    for (int i = 0; i <= n; ++i)
      a[j - n + i] = a[j - n + i] - q[j - n] * b[i];
  }
  assert(deg(a) == -1);
  return q;
}
struct Point {
  K x, y;
  Point bar() const { return {x, -y}; }
  bool operator==(const Point &p) const { return x == p.x && y == p.y; }
};
struct Chart {
  Poly a, v, w;
  bool operator==(const Chart &z) const {
    return a == z.a && v == z.v && w == z.w;
  }
  bool valid(const Poly &f) const {
    return deg(a) == 2 && a[2] == 1 && deg(v) < 2 && deg(w) == 3 && w[3] == 1 &&
           a * w + v * v == f;
  }
  bool usable(const Point &p) const {
    return eval(a, p.x) != 0 || eval(v, p.x) != p.y;
  }
  K slope(const Point &p) const {
    assert(usable(p));
    auto A = eval(a, p.x), V = eval(v, p.x);
    auto k = A == 0 ? eval(w, p.x) / (V - p.y) : (-p.y - V) / A;
    assert(V + k * A == -p.y);
    assert(k * (V - p.y) == eval(w, p.x));
    return k;
  }
  Chart step(const Point &p, const Poly &f) const {
    K k = slope(p);
    Poly line = v + Poly{k} * a;
    // Divide the whole quintic independently of the residual cubic formula.
    auto next = divide(f - line * line, a * Poly{-p.x, 1});
    auto tail = Poly{k} * next - line;
    Chart z{next, tail, divide(f - tail * tail, next)};
    assert(z.valid(f));
    assert(w - Poly{K(2) * k} * v - Poly{k * k} * a == (Poly{-p.x, 1} * next));
    return z;
  }
};
K tangent(const Poly &f, Point p) {
  assert(p.y != 0);
  return eval(prime(f), p.x) / (K(2) * p.y);
}
Chart make(const Poly &f, Point p, Point q) {
  assert(!(p == q.bar()));
  K m = p == q ? -tangent(f, p) : (p.y - q.y) / (q.x - p.x);
  Poly v{-p.y - m * p.x, m};
  auto a = Poly{-p.x, 1} * Poly{-q.x, 1};
  return {a, v, divide(f - v * v, a)};
}

// Vanishing of the four-point evaluation determinant in the basis
// 1,X,X^2,Y. Equal points impose successive Taylor coefficients.
bool dependent(const Poly &f, const std::array<Point, 4> &points) {
  std::array<std::array<K, 4>, 4> rows{};
  for (int i = 0; i < 4; ++i) {
    Point p = points[i];
    int order = 0;
    for (int j = 0; j < i; ++j) {
      assert(!(points[j] == p.bar()));
      order += points[j] == p;
    }
    if (order == 0)
      rows[i] = {1, p.x, p.x * p.x, p.y};
    else if (order == 1)
      rows[i] = {0, 1, K(2) * p.x, tangent(f, p)};
    else {
      assert(order == 2);
      K m = tangent(f, p);
      K y2 = (eval(prime(prime(f)), p.x) / 2 - m * m) / (K(2) * p.y);
      rows[i] = {0, 0, 1, y2};
    }
  }
  for (int i = 0; i < 4; ++i) {
    int j = i;
    while (j < 4 && rows[j][i] == 0)
      ++j;
    if (j == 4)
      return true;
    std::swap(rows[i], rows[j]);
    for (int r = i + 1; r < 4; ++r) {
      auto k = rows[r][i] / rows[i][i];
      for (int s = i; s < 4; ++s)
        rows[r][s] = rows[r][s] - k * rows[i][s];
    }
  }
  return false;
}

void test(const char *name, const std::array<int, 5> &roots, bool singular) {
  Poly f{1};
  std::vector<Point> points;
  for (int a : roots) {
    f = f * Poly{-a, 1};
    points.push_back({a, 0});
  }
  int bad = 0;
  for (auto p : points)
    bad += eval(prime(f), p.x) == 0;
  assert(bad == (singular ? 2 : 0));
  if (singular) {
    // The equation alone accepts a pair supported at the singularity.
    Poly a = Poly{-1, 1} * Poly{-1, 1};
    Chart z{a, {}, divide(f, a)};
    assert(z.valid(f) && !z.usable({1, 0}) && eval(prime(f), 1) == 0);
    std::cout << name << " rejected-roots=" << bad
              << " singular-chart-point=detected\n";
    return;
  }
  K::d = eval(f, 5).a;
  assert(K::d < 0 || !mpz_perfect_square_p(K::d.get_num_mpz_t()));
  points.push_back({5, K(0, 1)});
  points.push_back({5, K(0, -1)});
  for (auto p : points)
    assert(p.y * p.y == eval(f, p.x));
  int pairs = 0, doubled = 0, steps = 0, coincident = 0;
  int cuts = 0, exchanged = 0, reversed = 0, missed = 0, altered = 0, jets = 0;
  for (auto p : points)
    for (auto q : points) {
      if (p == q.bar())
        continue;
      auto z = make(f, p, q);
      assert(z.valid(f) && z == make(f, q, p));
      ++pairs;
      doubled += p == q;
      Chart corrupted = z;
      corrupted.w[1] = corrupted.w[1] + 1;
      assert(!corrupted.valid(f));
      ++altered;
      for (auto r : points) {
        bool allowed = !(r == p.bar() || r == q.bar());
        assert(z.usable(r) == allowed);
        if (!allowed) {
          ++missed;
          continue;
        }
        ++steps;
        coincident += eval(z.a, r.x) == 0;
        auto b = z.step(r, f);
        K k = z.slope(r);
        assert(b.slope(r.bar()) == -k);
        assert(b.step(r.bar(), f) == z);
        for (auto s : points) {
          if (r.x == s.x || !z.usable(s))
            continue;
          auto c = z.step(s, f);
          K l = z.slope(s);
          bool cut = dependent(f, {p, q, r, s});
          assert(cut == (k == l));
          assert(cut == !b.usable(s) && cut == !c.usable(r));
          jets += p == q || p == r || p == s || q == r || q == s;
          if (cut) {
            ++cuts;
            continue;
          }
          ++exchanged;
          K gap = (l - k) * (b.slope(s) + k);
          assert(gap == s.x - r.x);
          assert(gap != r.x - s.x);
          ++reversed;
          assert(b.step(s, f) == c.step(r, f));
        }
      }
    }
  assert(pairs == 42 && doubled == 2 && cuts && exchanged && coincident &&
         jets);
  std::cout << name << " pairs=" << pairs << " double-pairs=" << doubled
            << " inverse-steps=" << steps
            << " second-denominator=" << coincident
            << " excluded-steps=" << missed << " theta-cuts=" << cuts
            << " commuting-squares=" << exchanged << " jet-matrices=" << jets
            << " detected-gap-errors=" << reversed
            << " detected-cubic-errors=" << altered << '\n';
}
} // namespace

int main() {
  test("A", {-2, -1, 0, 1, 2}, false);
  test("B", {0, 1, 3, 4, 7}, false);
  test("degenerate", {0, 1, 1, 4, 7}, true);
}
