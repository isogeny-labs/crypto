#ifdef NDEBUG
#error "This checker requires assertions"
#endif
#include <algorithm>
#include <array>
#include <cassert>
#include <iostream>
#include <vector>

namespace {
using Z = long long;
using Poly = std::array<Z, 40>;
using Roots = std::array<int, 5>;

int degree(const Poly &p) {
  for (int i = int(p.size()) - 1; i >= 0; --i)
    if (p[i])
      return i;
  return -1;
}
Poly operator+(Poly p, const Poly &q) {
  for (size_t i = 0; i < p.size(); i++)
    p[i] += q[i];
  return p;
}
Poly operator*(const Poly &p, const Poly &q) {
  Poly r{};
  int a = degree(p), b = degree(q);
  assert(a + b < int(r.size()));
  for (int i = 0; i <= a; i++)
    for (int j = 0; j <= b; j++)
      r[i + j] += p[i] * q[j];
  return r;
}
// Evaluate T^d p(1/T), rejecting any negative exponent.
Poly reverseAt(const Poly &p, int d) {
  assert((degree(p) == -1 || degree(p) <= d) && d < int(p.size()));
  Poly q{};
  for (int i = 0; i <= d; i++)
    q[d - i] = p[i];
  return q;
}

struct Section {
  Poly a, b;
  bool operator==(const Section &s) const { return a == s.a && b == s.b; }
};
Section product(const Section &s, const Section &t, const Poly &model) {
  return {s.a * t.a + model * s.b * t.b, s.a * t.b + s.b * t.a};
}
Section transfer(const Section &s, int n) {
  return {reverseAt(s.a, n), reverseAt(s.b, n - 3)};
}
int pole(const Section &s) {
  int a = degree(s.a), b = degree(s.b);
  assert(a >= 0 || b >= 0);
  return std::max(2 * a, b < 0 ? -1 : 5 + 2 * b);
}
bool fits(const Section &s, int n) {
  return degree(s.a) <= n && (degree(s.b) == -1 || degree(s.b) <= n - 3);
}

void check(const Roots &roots, bool smooth) {
  Poly f{1}, g{0, 1};
  for (int r : roots) {
    f = f * Poly{-r, 1};
    g = g * Poly{1, -r};
  }
  assert(reverseAt(f, 6) == g && reverseAt(g, 6) == f);
  assert(g[0] == 0 && g[1] == 1);
  // The test at W alone cannot reject a singularity elsewhere.
  bool simple = true;
  for (int r : roots) {
    Z derivative = 0;
    for (int i = degree(f); i > 0; i--)
      derivative = derivative * r + i * f[i];
    simple &= derivative != 0;
  }
  assert(simple == smooth);
  if (!simple) {
    std::cout << "regular at infinity, repeated finite root rejected\n";
    return;
  }
  std::vector<Section> samples;
  for (int a = -1; a <= 6; ++a)
    for (int b = -1; b <= 5; ++b) {
      if (a == -1 && b == -1)
        continue;
      Section s{};
      for (int i = 0; i <= a; ++i)
        s.a[i] = (i % 2 ? 2 : -1);
      for (int i = 0; i <= b; ++i)
        s.b[i] = (i % 2 ? -2 : 3);
      samples.push_back(s);
    }
  int products = 0, controls = 0, regular = 0, poles = 0;
  auto wrong = g;
  wrong[3]++;
  for (const auto &s : samples) {
    int n = (pole(s) + 1) / 2;
    assert(transfer(transfer(s, n), n) == s);
    auto square = product(s, s, f);
    int k = pole(s);
    assert(fits(square, k) && transfer(square, k).a[0] != 0);
    assert(!fits(square, k - 1));
    assert(transfer(square, k + 1).a[0] == 0);
    for (const auto &t : samples) {
      int m = (pole(t) + 1) / 2;
      auto st = product(s, t, f);
      auto left = transfer(st, n + m);
      auto right = product(transfer(s, n), transfer(t, m), g);
      assert(left == right && transfer(right, n + m) == st);
      products++;
      if (degree(s.b) >= 0 && degree(t.b) >= 0) {
        assert(!(left == product(transfer(s, n), transfer(t, m), wrong)));
        controls++;
      }
      // The fraction t/s uses numerator st and denominator s².
      bool bounded = fits(st, k);
      assert(bounded == (pole(t) <= pole(s)));
      bounded ? ++regular : ++poles;
    }
  }
  assert(products == 3025 && controls == 2304 && regular + poles == products);
  std::cout << products << " products both ways, " << controls
            << " wrong equations detected, " << samples.size()
            << " unit denominators, " << regular << " regular fractions and "
            << poles << " poles\n";
}
} // namespace

int main() {
  check({-2, -1, 0, 1, 2}, true);
  check({0, 1, 3, 4, 7}, true);
  check({0, 1, 1, 4, 7}, false);
}
