#ifdef NDEBUG
#error "This checker requires assertions"
#endif
#include <array>
#include <cassert>
#include <gmpxx.h>
#include <iostream>

// Exact jets in Q[t]/(t^7), including the constant term.
namespace {
constexpr int n = 7;
using Q = mpq_class;
using Jet = std::array<Q, n>;
using Roots = std::array<int, 5>;
Jet basis(int j) {
  Jet a{};
  if (j < n)
    a[j] = 1;
  return a;
}
Jet operator+(Jet a, const Jet &b) {
  for (int i = 0; i < n; ++i)
    a[i] += b[i];
  return a;
}
Jet operator*(const Jet &a, const Jet &b) {
  Jet c{};
  for (int i = 0; i < n; ++i)
    for (int j = 0; i + j < n; ++j)
      c[i + j] += a[i] * b[j];
  return c;
}
Jet inverse(const Jet &a) {
  assert(a[0] != 0);
  Jet b{};
  b[0] = 1 / a[0];
  for (int i = 1; i < n; ++i) {
    for (int j = 1; j <= i; ++j)
      b[i] -= a[j] * b[i - j];
    b[i] /= a[0];
  }
  assert(a * b == basis(0));
  return b;
}

// At a finite ramification point take t=Y and x the abscissa.
// At W take t=V and x the reciprocal abscissa.
Jet rhs(const Roots &roots, bool infinity, const Jet &x) {
  Jet value = infinity ? x : basis(0);
  for (int r : roots) {
    Jet factor = infinity ? basis(0) : x;
    if (infinity) {
      for (int j = 0; j < n; j++)
        factor[j] -= r * x[j];
    } else
      factor[0] -= r;
    value = value * factor;
  }
  return value;
}

bool solve(const Roots &roots, int branch, Jet &x) {
  const bool infinity = branch == 5;
  x = Jet{};
  if (!infinity)
    x[0] = roots[branch];
  assert(rhs(roots, infinity, x) == Jet{});
  Q slope = rhs(roots, infinity, x + basis(1))[1];
  if (slope == 0)
    return false;
  for (int j = 1; j < n; j++)
    x[j] = (basis(2)[j] - rhs(roots, infinity, x)[j]) / slope;
  assert(rhs(roots, infinity, x) == basis(2));
  assert(x[2] * slope == 1 && x[1] == 0 && x[3] == 0 && x[5] == 0);
  assert(rhs(roots, infinity, x + basis(6)) != basis(2));
  return true;
}

using Table = std::array<std::array<Jet, n>, n>;

// A Q-bilinear family is balanced precisely when moving t between
// the inputs leaves it unchanged and agrees with multiplication by t.
bool linear(const Table &p) {
  for (int i = 0; i < n; ++i)
    for (int j = 0; j < n; ++j) {
      const auto shifted = basis(1) * p[i][j];
      if (shifted != (i + 1 < n ? p[i + 1][j] : Jet{}) ||
          shifted != (j + 1 < n ? p[i][j + 1] : Jet{}))
        return false;
    }
  return true;
}

void test(const char *name, const Roots &roots, int singular) {
  int pairs = 0, corrupt = 0, centers = 0, rejected = 0;
  for (int branch = 0; branch <= 5; ++branch) {
    Jet x{};
    if (!solve(roots, branch, x)) {
      assert(branch < 5 && roots[branch] == singular);
      ++rejected;
      continue;
    }
    ++centers;
    // Arbitrary changes of local generators on the two lines.
    const auto a = basis(0) + basis(1) + x * x;
    const auto b = basis(0) + basis(3) + x * x * x * x;
    const auto tensor = a * b;
    const auto back = inverse(tensor);
    assert(back == inverse(a) * inverse(b));
    // Test the monomial images
    // of the generator, including the zero map.
    for (int k = 0; k <= n; ++k) {
      Table p{};
      const auto factor = basis(k) * back;
      for (int i = 0; i < n; ++i)
        for (int j = 0; j < n; ++j) {
          // Direct bilinear table, independent of the new generators.
          p[i][j] = basis(i + j + k);
          const auto product = (basis(i) * a) * (basis(j) * b);
          assert(product * factor == p[i][j]);
          ++pairs;
        }
      assert(linear(p));
      assert(p[0][0] * back == factor);
      assert(tensor * (factor + basis(n - 1)) != p[0][0]);
      p[1][2][n - 1] += 1;
      assert(!linear(p));
      ++corrupt;
    }
  }
  assert(rejected == (singular < 0 ? 0 : 2));
  std::cout << name << " regular-centers=" << centers
            << " rejected-inputs=" << rejected << " products=" << pairs
            << " detected-table-errors=" << corrupt
            << " detected-factor-errors=" << corrupt << '\n';
}
} // namespace

int main() {
  test("A", {-2, -1, 0, 1, 2}, -1);
  test("B", {0, 1, 3, 4, 7}, -1);
  test("degenerate", {0, 1, 1, 4, 7}, 1);
}
