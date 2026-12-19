#ifdef NDEBUG
#error "Assertions must be enabled"
#endif
#include <algorithm>
#include <array>
#include <cassert>
#include <gmpxx.h>
#include <iostream>

// Laurent polynomials over Z. Products check that no term is truncated.
namespace {
constexpr int bound = 12;
struct Laurent {
  std::array<mpz_class, 2*bound+1> c{};
  Laurent(int a = 0) { c[bound] = a; }
  bool operator==(const Laurent &b) const { return c == b.c; }
  int degree() const {
    for (int i=bound; i>=-bound; --i) if (c[i+bound]!=0) return i;
    return -bound-1;
  }
  Laurent reverse() const {
    Laurent r;
    std::reverse_copy(c.begin(),c.end(),r.c.begin());
    return r;
  }
};
Laurent operator+(Laurent a, const Laurent &b) {
  for (int i=0; i<=2*bound; ++i) a.c[i] += b.c[i];
  return a;
}
Laurent operator-(Laurent a, const Laurent &b) {
  for (int i=0; i<=2*bound; ++i) a.c[i] -= b.c[i];
  return a;
}
Laurent operator*(const Laurent &a, const Laurent &b) {
  Laurent r;
  for (int i=0; i<=2*bound; ++i) if (a.c[i]!=0)
    for (int j=0; j<=2*bound; ++j) if (b.c[j]!=0) {
      assert(i+j>=bound && i+j<=3*bound);
      r.c[i+j-bound] += a.c[i]*b.c[j];
    }
  return r;
}
Laurent sq(const Laurent &a) { return a*a; }

// The two maps to cubics are (u,v) = (x+1/x, y(x+s)/x^2), s = +/-1.
// Compare norms of y-h(x) along the two routes through the square of
// degree-two maps to the u-line. Work coefficientwise, including at 0
// and infinity where the sections have different pole orders.
void run(int a, int s) {
  Laurent x;
  x.c[bound+1]=1;
  const auto t=x.reverse(), u=x+t;
  const auto f=x*(sq(sq(x))+a*sq(x)+1);
  const auto g=(u+2*s)*(sq(u)+a-2);
  const auto v=(x+s)*sq(t);  // coefficient of y
  assert(f*sq(v)==g);
  assert((x-s)*v==1-sq(t));
  assert(f.reverse()==f*sq(t*sq(t)));
  assert(s*t*sq(t)*v.reverse()==v);
  assert(!(-s*t*sq(t)*v.reverse()==v));
  assert(!(f*sq((x-s)*sq(t))==g));

  // f/x = x^4 + a x^2 + 1 is reciprocal. A repeated root of f
  // other than zero must satisfy 2x^2+a=0, hence a^2=4.
  if (a*a==4) {
    assert(a==-2);
    assert(f==x*sq(sq(x)-1));
    assert(g==sq(u+2*s)*(u-2*s));
    std::cout << "a=" << a << " s=" << s
              << " rejected, double roots in source and target\n";
    return;
  }
  int count=0, lost=0, wrongSign=0, drop=0;
  for (int b0=-2;b0<=2;++b0) for (int b1=-2;b1<=2;++b1)
    for (int b2=-2;b2<=2;++b2) for (int b3=-2;b3<=2;++b3) {
      const auto h=b0+x*(b1+x*(b2+b3*x));
      const auto P=sq(h)-f;
      const auto A=Laurent(b0*b0+b1*b1+b2*b2+b3*b3)
                 +(b0*b1+b1*b2+b2*b3)*u
                 +(b0*b2+b1*b3)*(sq(u)-2)
                 +b0*b3*(sq(u)*u-3*u)+s*(sq(u)+a-2);
      const auto B=(b0+s*b3)*(u-s)+(b1+s*b2);
      const auto trace=h.reverse()+s*h*sq(t)*t;
      // Product with the conjugate under (x,y) -> (1/x,s*y/x^3).
      // Its constant term and its y coefficient are checked separately.
      assert(A==h*h.reverse()+s*f*sq(t)*t);
      assert(v*B==trace);
      if (!(B==0)) {
        assert(!(0-v*B==trace));
        ++wrongSign;
      }
      const auto norm=sq(A)-g*sq(B);
      assert(norm==P*P.reverse());
      const int order=(b3 ? 6 : 5)-(b0==0);
      assert(norm.degree()==order);
      if (order<6) ++drop;
      if (b0==0) {
        assert(norm.degree()!=(b3 ? 6 : 5));
        ++lost;
      }
      ++count;
    }
  assert(count==625 && wrongSign==600 && drop==225 && lost==125);
  std::cout << "a=" << a << " s=" << s << " norms=" << count
            << " lower orders=" << drop << " sign errors=" << wrongSign
            << " missed zeros=" << lost << '\n';
}
} // namespace

int main() {
  for (int a: {-1,3,-2}) for (int s: {-1,1}) run(a,s);
}
