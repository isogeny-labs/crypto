#ifdef NDEBUG
#error "This checker requires assertions"
#endif
#include <algorithm>
#include <array>
#include <cassert>
#include <iostream>
#include <vector>
using namespace std;
using Div = array<int, 6>; // five finite ramification points and infinity
Div operator+(Div a, Div b) {
  for (int i = 0; i < 6; i++)
    a[i] += b[i];
  return a;
}
Div operator-(Div a, Div b) {
  for (int i = 0; i < 6; i++)
    a[i] -= b[i];
  return a;
}
Div point(int i) {
  Div d{};
  d[i] = 1;
  return d;
}

// On the chart of branch i remove the other five branch points.
// Encode units on overlaps by their six orders and a sign. Use Y as a
// parameter at finite branches and (X-r0)^2/Y at infinity.
struct Unit {
  Div order{};
  int sign = 1;
  Unit inverse() const { return {Div{} - order, sign}; }
  Unit operator*(const Unit &v) const {
    return {order + v.order, sign * v.sign};
  }
  bool operator==(const Unit &v) const {
    return order == v.order && sign == v.sign;
  }
};
void checkGluing() {
  Div y{1, 1, 1, 1, 1, -5};
  Div x = point(0) + point(0) - point(5) - point(5);
  Div pi = x + x - y;
  int total = 0;
  for (int seed = 0; seed < 64; seed++) {
    array<Unit, 6> basis{};
    for (int i = 0; i < 6; i++) {
      Unit u{i == 5 ? pi : y, (seed >> i & 1) ? -1 : 1};
      basis[i] = u.sign == 1 ? u : u.inverse();
      assert(basis[i].order[i] == u.sign);
    }
    Unit g[6][6];
    for (int i = 0; i < 6; i++)
      for (int j = 0; j < 6; j++)
        g[i][j] = basis[i] * basis[j].inverse();
    for (int anchor = 0; anchor < 6; anchor++) {
      Unit section{x - y, -1};
      for (int i = 0; i < 6; i++) {
        Unit local = section * basis[i].inverse();
        Unit atAnchor = local * g[i][anchor];
        assert(atAnchor * g[anchor][i] == local);
        assert(atAnchor * basis[anchor] == section);
        for (int j = 0; j < 6; j++) {
          Unit via = g[i][anchor] * g[anchor][j];
          assert(via == g[i][j]);
          via.sign *= -1;
          assert(!(via == g[i][j]));
          via.sign *= -1;
          via.order = via.order + x;
          assert(!(via == g[i][j]));
          total++;
        }
      }
    }
  }
  assert(total == 13824);
  cout << total << " transition triples, sign and order errors detected\n";
}
// Decide principality by looking for a function with divisor >= d.
// Clear finite poles by multiplying by powers of X-root[i].
// Functions regular off infinity are A(X)+Y B(X). At branch points
// the two terms have opposite order parity, also at infinity.
bool principal(Div d) {
  int deg = 0;
  for (int n : d)
    deg += n;
  assert(deg == 0);
  int a = 0, b = 5;
  for (int i = 0; i < 5; i++) {
    while (d[i] < 0) {
      d[i] += 2;
      d[5] -= 2;
    }
    a += 2 * ((d[i] + 1) / 2);
    b += 2 * (d[i] / 2);
  }
  return min(a, b) <= -d[5];
}
// Evaluate 1,X,... and Y,XY,... directly. At a nonbranch t we scale
// the second family by 1/sqrt(f(t)), so both conjugates use integer rows.
using Row = array<long long, 2>;
int sectionRank(array<int, 5> roots, int d, int kind, int sign,
                bool omitJet = false) {
  const int m = kind == 0 ? 0 : kind == 1 ? 1 : 2;
  const int t = 8;
  long long f = 1, df = 0;
  for (int r : roots) {
    df = df * (t - r) + f;
    f *= t - r;
  }
  assert(f != 0);
  vector<Row> rows;
  for (int y = 0; y < 2; y++) {
    long long a = 1, b = 1, v = 1, dv = 0;
    for (int k = 0; 2 * k + 5 * y <= d + m; k++) {
      Row w{};
      if (kind == 1 || kind == 2) {
        w[0] = y ? 0 : a;
        if (kind == 2)
          w[1] = y ? 0 : b;
      } else if (kind == 3) {
        w[0] = y ? sign * v : v;
        // At a double point impose the derivative, clearing 2 f(t).
        if (!omitJet)
          w[1] = y ? sign * (2 * f * dv + df * v) : 2 * f * dv;
      } else if (kind == 5) {
        // Conjugate pair, with two values and no derivative.
        w[0] = y ? sign * v : v;
        w[1] = y ? -sign * v : v;
      } else if (kind == 4) {
        w[0] = y ? 0 : a;
        w[1] = y ? sign * v : v;
      }
      rows.push_back(w);
      a *= roots[0];
      b *= roots[1];
      dv = dv * t + v;
      v *= t;
    }
  }
  int rank = 0;
  for (auto r : rows) {
    if (r[0] || r[1])
      rank = max(rank, 1);
    for (auto s : rows)
      if (r[0] * s[1] != r[1] * s[0])
        rank = 2;
  }
  return int(rows.size()) - rank;
}
void checkSections(array<int, 5> roots) {
  int total = 0;
  for (int kind = 0; kind < 5; kind++)
    for (int sign : {-1, 1})
      for (int d = -8; d <= 10; d++) {
        int n = sectionRank(roots, d, kind, sign);
        int dual = sectionRank(roots, 2 - d, kind, -sign);
        const int m = kind == 0 ? 0 : kind == 1 ? 1 : 2;
        assert(n == max(0, (d - m + 2) / 2) + max(0, (d + m - 3) / 2));
        assert(n - dual == d - 1);
        ++total;
      }
  for (int sign : {-1, 1}) {
    assert(sectionRank(roots, 2, 5, sign) == 2);
    for (int kind = 1; kind <= 4; kind++)
      assert(sectionRank(roots, 2, kind, sign) == 1);
  }
  assert(sectionRank(roots, 0, 3, 1, true) != sectionRank(roots, 0, 3, 1));
  cout << total
       << " complementary dimensions, conjugate and double points "
          "distinguished, missing derivative detected\n";
}
// A degree-zero divisor on the branch set is generated by div(Y) and
// div(X-r_i) exactly when its finite orders all have the same parity.
// Compare this lattice test with the independent pole-space test above.
void checkChanges() {
  int accepted = 0, rejected = 0;
  for (int k = 0; k < 16807; k++) {
    Div d{};
    int digits = k;
    bool same = true;
    for (int i = 0; i < 5; i++) {
      d[i] = digits % 7 - 3;
      digits /= 7;
      d[5] -= d[i];
      same &= (d[i] - d[0]) % 2 == 0;
    }
    assert(principal(d) == same);
    assert(principal(Div{} - d) == same);
    if (same) {
      int y = d[0] % 2;
      int pole = 5 * y;
      for (int i = 0; i < 5; i++)
        pole += 2 * ((d[i] - y) / 2);
      assert(pole == -d[5]);
      assert(!principal(d + point(1) - point(5)));
      accepted++;
    } else {
      rejected++;
    }
  }
  assert(accepted == 1267 && rejected == 15540);
  cout << accepted << " rational changes and " << rejected
       << " inequivalent divisors checked in both directions\n";
}
// Expand the quintic from its roots and evaluate its homogeneous equation.
// Use integer points and nonunit scales, including negative scales.
void checkProjective(array<int, 5> roots) {
  using Z = long long;
  array<Z, 6> c{1};
  for (int r : roots) {
    for (int i = 5; i > 0; i--)
      c[i] = c[i - 1] - r * c[i];
    c[0] *= -r;
  }
  auto withSquare = [&](Z a, Z b, Z d, Z e, Z h2) {
    return (a || b || d || e || h2) && a*d == b*b && a*e == b*d &&
      b*e == d*d && h2 == c[0]*a*a + c[1]*a*b + c[2]*a*d +
        c[3]*a*e + c[4]*b*e + c[5]*d*e;
  };
  auto on = [&](Z a, Z b, Z d, Z e, Z h) {
    return withSquare(a, b, d, e, h*h);
  };
  int total = 0, good = 0, nonbranch = 0;
  for (Z scale : {-3, -1, 1, 2}) {
    for (Z x = -8; x <= 9; x++) {
      Z f = 1;
      for (int r : roots)
        f *= x - r;
      if (f) {
        // A formal ordinate with square f covers both conjugates.
        Z h2 = scale*scale*f;
        assert(withSquare(scale, scale*x, scale*x*x, scale*x*x*x, h2));
        assert(!withSquare(scale, scale*x, scale*x*x, scale*x*x*x, h2 + 1));
        nonbranch++;
      }
      for (Z y = -300; y <= 300; y++) {
        bool hit = on(scale, scale*x, scale*x*x, scale*x*x*x, scale*y);
        assert(hit == (y*y == f));
        total++;
        good += hit;
      }
    }
    assert(on(0, 0, 0, scale, 0));
    assert(!on(0, 0, 1, scale, 0));
    assert(!on(0, 0, 0, scale, 1));
  }
  assert(!on(0, 0, 0, 0, 0));
  assert(good >= 20 && nonbranch == 52);
  cout << total << " scaled affine tests, " << good
       << " hits, " << nonbranch << " nonbranch fibers, infinity and corruptions checked\n";
}
void check(array<int, 5> roots, bool smooth) {
  long long disc = 1;
  for (int i = 0; i < 5; i++)
    for (int j = 0; j < i; j++) {
      long long t = roots[i] - roots[j];
      disc *= t * t;
    }
  assert((disc != 0) == smooth);
  if (!disc) {
    cout << "repeated root rejected\n";
    return;
  }
  checkProjective(roots);
  checkSections(roots);
  Div K = point(5) + point(5);
  vector<Div> cuts{K};
  for (int i = 0; i < 6; i++)
    for (int j = 0; j < i; j++)
      cuts.push_back(point(i) + point(j));
  // For dx/y and x dx/y use y at a branch and a uniformizer at infinity.
  // At root r the leading vector is (2,2r)/f'(r). At infinity it is (0,-2).
  array<array<int, 2>, 6> tangent{};
  for (int i = 0; i < 5; i++) {
    int derivative = 1;
    for (int j = 0; j < 5; j++)
      if (i != j)
        derivative *= roots[i] - roots[j];
    assert(derivative != 0);
    tangent[i] = {2, 2 * roots[i]}; // clear the common denominator
  }
  tangent[5] = {0, -2};
  auto det = [](auto u, auto v) { return u[0] * v[1] - v[0] * u[1]; };
  int count = 0, bad = 0, transverse = 0;
  for (auto A : cuts) {
    Div x = A - K;
    assert(principal(x + x));
    if (!principal(x))
      bad++;
    Div support{};
    if (A != K) {
      for (int i = 0; i < 6; i++)
        for (int j = 0; j < 6; j++)
          if (principal(point(i) + x - point(j))) {
            assert(det(tangent[i], tangent[j]) != 0);
            assert(det(tangent[i], tangent[i]) == 0);
            support[i]++;
            transverse++;
          }
      assert(support == A);
    }
    for (auto B : cuts) {
      // Two-element subsets add by symmetric difference modulo complement.
      Div C{};
      int weight = 0;
      for (int i = 0; i < 6; i++)
        weight += (C[i] = (A[i] + B[i]) % 2);
      if (weight == 4)
        for (int &n : C)
          n = 1 - n;
      if (!weight)
        C = K;
      assert(principal(A + B - C - K));
      assert(!principal(A + B - C - K + point(0) - point(5)));
      count++;
    }
  }
  assert(bad == 15 && count == 256 && transverse == 30);
  // Candidate images of delta on restriction. At zero delta is zero.
  // On nonzero branch classes the formula gives -x-c where c is the offset.
  int rejected = 0;
  for (auto C : cuts) {
    vector<Div> image{Div{}};
    for (auto A : cuts)
      if (A != K)
        image.push_back(K - A + K - C);
    bool closed = true;
    for (auto u : image)
      for (auto v : image) {
        bool found = false;
        for (auto w : image)
          if (principal(u + v - w)) {
            found = true;
            break;
          }
        if (!found)
          closed = false;
      }
    assert(closed == (C == K));
    rejected += !closed;
  }
  assert(rejected == 15);
  cout << transverse << " transverse contacts, " << rejected
       << " wrong offsets rejected\n";
  cout << "disc " << disc << ", " << count
       << " restricted squares and corruptions checked, " << bad
       << " nontrivial translates\n";
}
int main() {
  checkChanges();
  checkGluing();
  check({-2, -1, 0, 1, 2}, true);
  check({0, 1, 3, 4, 7}, true);
  check({0, 1, 1, 4, 7}, false);
}
