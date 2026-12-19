#ifdef NDEBUG
#error "This checker requires assertions"
#endif
#include <array>
#include <cassert>
#include <gmpxx.h>
#include <iostream>

// Lift from Q[t]/(t^4) to Q[t]/(t^8). At an ordinary point, write y =
// sqrt(d) w. All computations of y^2 and of the correction for w stay in Q.
namespace {
using Q = mpq_class;
using Roots = std::array<int, 5>;
constexpr int n = 8;
using Jet = std::array<Q, n>;

Jet term(int i, Q q) {
  Jet z{};
  z[i] = q;
  return z;
}
const Jet one = term(0, 1);
const Jet t = term(1, 1);
Jet operator+(Jet a, const Jet &b) {
  for (int i = 0; i < n; ++i)
    a[i] += b[i];
  return a;
}
Jet operator-(Jet a, const Jet &b) {
  for (int i = 0; i < n; ++i)
    a[i] -= b[i];
  return a;
}
Jet operator*(const Jet &a, const Jet &b) {
  Jet z{};
  for (int i = 0; i < n; ++i)
    for (int j = 0; i + j < n; ++j)
      z[i + j] += a[i] * b[j];
  return z;
}
Jet inv(const Jet &a) {
  assert(a[0] != 0);
  Jet z{};
  z[0] = 1 / a[0];
  for (int i = 1; i < n; ++i) {
    for (int j = 1; j <= i; ++j)
      z[i] -= a[j] * z[i - j];
    z[i] /= a[0];
  }
  assert(a * z == one);
  return z;
}
bool zero_mod_four(const Jet &z) {
  for (int i = 0; i < n / 2; ++i)
    if (z[i] != 0)
      return false;
  return true;
}
struct Equation {
  Roots roots;
  bool reciprocal;
  // Use the product rule on the linear factors.
  std::pair<Jet, Jet> rhs(const Jet &x) const {
    Jet f = reciprocal ? x : one;
    Jet df = reciprocal ? one : Jet{};
    for (int r : roots) {
      Jet a = reciprocal ? term(0, -r) : one;
      Jet b = reciprocal ? one : term(0, -r);
      Jet factor = a * x + b;
      df = df * factor + f * a;
      f = f * factor;
    }
    return {f, df};
  }
};

using Vec = std::array<Jet, 4>;
Vec project(const Jet &x, bool reciprocal) {
  if (reciprocal)
    return {x * x * x, x * x, x, one};
  return {one, x, x * x, x * x * x};
}
void check_image(const Equation &e, const Jet &x, const Jet &yy) {
  auto v = project(x, e.reciprocal);
  assert(v[1] * v[1] == v[0] * v[2]);
  assert(v[1] * v[2] == v[0] * v[3]);
  assert(v[2] * v[2] == v[1] * v[3]);
  // Independently expand the quintic at a formal variable.
  auto c = Equation{e.roots, false}.rhs(t).first;
  Jet value{};
  for (int i = 0; i <= 5; ++i)
    value = value + term(0, c[i]) * v[i > 3 ? 3 : 0] * v[i > 3 ? i - 3 : i];
  assert(yy == value);
  if (x[0] != 0) {
    Jet u = inv(x);
    auto other = project(u, !e.reciprocal);
    Jet s = u * u * u;
    for (int i = 0; i < 4; ++i)
      assert(s * v[i] == other[i]);
    Equation alt{e.roots, !e.reciprocal};
    assert(s * s * yy == alt.rhs(u).first);
    assert(s * s * yy + term(7, 1) != alt.rhs(u).first);
  }
}

void run(const char *name, const Roots &roots, bool singular) {
  int centers = 0, lifts = 0, controls = 0, obstructed = 0;
  for (int i = 0; i < 8; ++i) {
    Equation e{roots, i == 5 || i == 7};
    const bool branch = i < 6;
    Q center = branch ? Q(i == 5 ? 0 : roots[i]) : (i == 6 ? Q(5) : Q(1, 5));
    Jet x = term(0, center);
    auto [f, df] = e.rhs(x);
    if (branch && df[0] == 0) {
      assert(singular && center == 1 && f[0] == 0);
      // At a double root, x = 1, y = t solves the equation mod t^2.
      // Neither second-order correction can alter [t^2](y^2-f(x)).
      for (int a = -2; a <= 2; ++a)
        for (int b = -2; b <= 2; ++b) {
          auto y = t + term(2, b);
          auto error = y * y - e.rhs(x + term(2, a)).first;
          assert(error[0] == 0 && error[1] == 0 && error[2] == 1);
          ++obstructed;
        }
      continue;
    }
    ++centers;
    Jet d = term(0, branch ? Q(1) : f[0]);
    assert(d[0] != 0);
    Jet w = branch ? t : one;
    if (branch)
      x[2] = 1 / df[0];
    else {
      x[1] = 1;
      for (int j = 1; j < n / 2; ++j) {
        auto error = e.rhs(x).first - d * w * w;
        w[j] = error[j] / (2 * d[0]);
      }
    }
    for (int j = 4; j < n; ++j)
      for (int a = -2; a <= 2; ++a)
        for (int b = -2; b <= 2; ++b) {
          auto z = x + term(j, a), h = w + term(j, b);
          auto [p, dp] = e.rhs(z);
          Jet error = d * h * h - p;
          assert(zero_mod_four(error) && error * error == Jet{});
          auto dz = branch ? inv(dp) * error : Jet{};
          auto dh = branch ? Jet{} : term(0, Q(-1, 2)) * inv(p) * h * error;
          assert(zero_mod_four(dz) && zero_mod_four(dh));
          auto yy = d * (h + dh) * (h + dh);
          assert(yy == e.rhs(z + dz).first);
          check_image(e, z + dz, yy);
          ++lifts;
          if (error != Jet{}) {
            assert(d * (h - dh) * (h - dh) != e.rhs(z - dz).first);
            ++controls;
          }
        }
  }
  assert(centers == (singular ? 6 : 8) && lifts == 100 * centers);
  assert(obstructed == (singular ? 50 : 0) && controls > 50 * centers);
  std::cout << name << " centers=" << centers << " corrected-lifts=" << lifts
            << " detected-sign-errors=" << controls
            << " obstructed-lifts=" << obstructed << '\n';
}
} // namespace

int main() {
  run("A", {-2, -1, 0, 1, 2}, false);
  run("B", {0, 1, 3, 4, 7}, false);
  run("degenerate", {0, 1, 1, 4, 7}, true);
}
