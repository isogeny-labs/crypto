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
  check({-2, -1, 0, 1, 2}, true);
  check({0, 1, 3, 4, 7}, true);
  check({0, 1, 1, 4, 7}, false);
}
