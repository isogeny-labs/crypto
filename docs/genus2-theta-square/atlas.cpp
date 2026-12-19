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

// First-order displacements in K[t]/(t^2).
struct Jet {
  K v, d;
  Jet operator+(Jet x) const { return {v + x.v, d + x.d}; }
  Jet operator-(Jet x) const { return {v - x.v, d - x.d}; }
  Jet operator*(Jet x) const { return {v * x.v, v * x.d + d * x.v}; }
  Jet operator/(Jet x) const {
    K q = v / x.v;
    return {q, (d - q * x.d) / x.v};
  }
};

void local_checks(const Poly &f, const std::vector<Point> &branches,
                  const std::array<Point, 3> &positive) {
  K::d = eval(f, positive[0].x).a;
  assert(K::d < 0 || !mpz_perfect_square_p(K::d.get_num_mpz_t()));
  std::vector<Point> pts;
  for (Point p : positive) {
    assert(p.y != 0 && p.y * p.y == eval(f, p.x));
    pts.push_back(p);
    pts.push_back(p.bar());
  }
  int directions = 0, contacts = 0, sign_errors = 0, poles = 0, back = 0;
  for (auto p : pts)
    for (auto q : pts) {
      if (p.x == q.x)
        continue;
      for (int i = -2; i <= 2; ++i)
        for (int j = -2; j <= 2; ++j) {
          if (!i && !j)
            continue;
          Jet X{p.x, 0}, Y{p.y, 0}, U{q.x, 0}, V{q.y, 0};
          Jet x{p.x, p.y * i}, y{p.y, tangent(f, p) * x.d};
          Jet u{q.x, q.y * j}, v{q.y, tangent(f, q) * u.d};
          // Construct the two moving roots and interpolate again in the jet ring.
          auto a = [&](Jet t) { return (t - x) * (t - u); };
          auto b = [&](Jet t) { return (y - v) * (t - x) / (u - x) - y; };
          Jet r = (V - b(U)) * a(X), s = (Y - b(X)) * a(U);
          Jet e = r - s;
          assert(e.v == 0 && a(X).v == 0 && a(U).v == 0);
          assert((a(X).d == 0) == (i == 0));
          assert((a(U).d == 0) == (j == 0));
          K omega = x.d / (K(2) * y.v) + u.d / (K(2) * v.v);
          K scale = K(4) * (U.v - X.v) * Y.v * V.v;
          assert(e.d == scale * omega);
          if (omega == 0) {
            ++contacts;
            assert((r + s).d != 0);
          }
          if (j) {
            assert((r + s).d != scale * omega);
            ++sign_errors;
          }
          ++directions;
        }
      Chart z = make(f, p.bar(), q);
      for (Point r : pts) {
        if (r.x == p.x || r.x == q.x)
          continue;
        // Clear a(p.x) in k_r - k_p before evaluating at the pole.
        K clear = z.slope(r) * eval(z.a, p.x) + p.y + eval(z.v, p.x);
        assert(clear == K(2) * p.y && clear != 0);
        assert(clear != -K(2) * p.y);
        ++poles;
        K t = K(1) / r.x, s = r.y * t * t * t;
        K A = K(1) + z.a[1] * t + z.a[0] * t * t;
        K B = z.v[1] + z.v[0] * t;
        K C = z.w[2] + z.w[1] * t + z.w[0] * t * t;
        K short_k = -(s + t * t * B) / A;
        K shift = (C - z.a[1] - z.a[0] * t - K(2) * short_k * B) / A;
        K k = z.slope(r);
        assert(short_k == t * k && shift == k * k - r.x);
        ++back;
      }
    }
  assert(directions == 576 && contacts == 96 && sign_errors == 480);
  assert(poles == 48 && back == 48);
  // Two orders of addition in the rational certificate for P+R and Q.
  // The second factor must be evaluated after the first translation.
  int products = 0, lost_shift = 0, reversed = 0, outside = 0;
  for (int i = 0; i < 5; ++i)
    for (int j = 0; j < i; ++j) {
      Chart z = make(f, branches[i], branches[j]);
      for (Point p : pts)
        for (Point q : pts)
          for (Point r : pts) {
            if (p.x == q.x || p.x == r.x || q.x == r.x)
              continue;
            auto a = z.step(p, f), b = z.step(r, f);
            assert(a.usable(r) == (z.slope(p) != z.slope(r)));
            assert(b.usable(p) == a.usable(r));
            assert(a.usable(q) == (z.slope(p) != z.slope(q)));
            assert(b.usable(q) == (z.slope(r) != z.slope(q)));
            if (!a.usable(r) || !a.usable(q) || !b.usable(p) || !b.usable(q)) {
              ++outside;
              continue;
            }
            assert(a.step(r, f) == b.step(p, f));
            K pq = z.slope(q) - z.slope(p);
            K rq = z.slope(q) - z.slope(r);
            K lhs = pq * (a.slope(q) - a.slope(r));
            K rhs = rq * (b.slope(q) - b.slope(p));
            assert(lhs == rhs);
            // Clear the slope denominator to test an independent expression.
            K pr = z.slope(r) - z.slope(p);
            assert(lhs * pr == (q.x - p.x) * pr - (r.x - p.x) * pq);
            assert((lhs != 0) == a.step(r, f).usable(q));
            assert((rhs != 0) == b.step(p, f).usable(q));
            ++products;
            lost_shift += lhs != pq * rq;
            reversed += lhs != -rhs;
          }
    }
  assert(products + outside == 480 && products > 0 &&
         lost_shift == products && reversed == products);
  std::cout << " directions=" << directions << " contacts=" << contacts
            << " detected-cut-errors=" << sign_errors
            << " cleared-poles=" << poles << " reciprocal-slopes=" << back
            << " certificate-products=" << products << " intermediate-poles=" << outside
            << " detected-missing-shifts=" << lost_shift
            << " detected-product-signs=" << reversed;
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
            << " detected-cubic-errors=" << altered;
  if (roots[0] == -2)
    local_checks(f, points, {Point{6, K(0, 1)}, Point{7, K(0, Q(3, 2))},
                     Point{K(Q(-4, 3), 0), K(0, Q(1, 54))}});
  else
    local_checks(f, points, {Point{5, K(0, 1)}, Point{6, K(0, Q(3, 2))},
                     Point{2, K(0, Q(1, 2))}});
  std::cout << '\n';
}
} // namespace

int main() {
  test("A", {-2, -1, 0, 1, 2}, false);
  test("B", {0, 1, 3, 4, 7}, false);
  test("degenerate", {0, 1, 1, 4, 7}, true);
}
