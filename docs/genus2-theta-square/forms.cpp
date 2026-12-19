#ifdef NDEBUG
#error "Assertions must be enabled"
#endif
#include <array>
#include <cassert>
#include <gmpxx.h>
#include <iostream>

// Work in exact rational power series. With s^2=d, the input records
// Y=s*b. All differential coefficients compared below are scaled by s.
namespace {
using Q = mpq_class;
constexpr int n = 14;
struct Series {
  std::array<Q,n> c{};
  Series(int r = 0) { c[0] = r; }
};
Series operator+(Series a, const Series &b) {
  for (int i=0; i<n; ++i) a.c[i] += b.c[i];
  return a;
}
Series operator-(Series a, const Series &b) {
  for (int i=0; i<n; ++i) a.c[i] -= b.c[i];
  return a;
}
Series operator*(const Series &a, const Series &b) {
  Series r;
  for (int i=0; i<n; ++i) if (a.c[i] != 0)
    for (int j=0; i+j<n; ++j) r.c[i+j] += a.c[i]*b.c[j];
  return r;
}
Series operator/(const Series &a, const Series &b) {
  assert(b.c[0] != 0);
  Series r;
  for (int i=0; i<n; ++i) {
    Q v = a.c[i];
    for (int j=1; j<=i; ++j) v -= b.c[j]*r.c[i-j];
    r.c[i] = v / b.c[0];
  }
  return r;
}
Series deriv(const Series &a) {
  Series b;
  for (int i=1; i<n; ++i) b.c[i-1] = i*a.c[i];
  return b;
}
int order(const Series &a) {
  for (int i=0; i<n; ++i) if (a.c[i]!=0) return i;
  return n;
}
void equal(const Series &a, const Series &b) {
  // Differentiation loses the last coefficient.
  assert(order(a-b) >= n-1);
}
struct Curve {
  int leading;
  std::array<int,5> roots;
  // g(u)=u^6 f(1/u) on the second chart. Compute f and its
  // polynomial derivative by multiplying the linear factors.
  std::pair<Series,Series> eval(const Series &x, bool back) const {
    Series p=leading, dp=0;
    if (back) { p=p*x; dp=leading; }
    for (int a : roots) {
      Series term=back ? 1-a*x : x-a;
      dp=dp*term + p*(back ? -a : 1);
      p=p*term;
    }
    return {p,dp};
  }
};
Series root(const Series &f, int sign) {
  assert(f.c[0]!=0 && (sign==1 || sign==-1));
  Series b=sign;
  for (int i=1; i<n; ++i)
    b.c[i]=(f.c[i]/f.c[0]-(b*b).c[i])/(2*sign);
  Series d;
  d.c[0]=f.c[0];
  assert(order(d*b*b-f)==n);
  return b;
}
Series solve(const Curve &f, int center, const Series &y, bool back) {
  Series x=center;
  auto [value,slope]=f.eval(x,back);
  assert(order(y)==1 && order(value)==n && order(slope)==0);
  for (int i=1; i<n; ++i)
    x.c[i]=(y*y-f.eval(x,back).first).c[i]/slope.c[0];
  assert(order(y*y-f.eval(x,back).first)==n);
  assert(order(x-center)==2);
  return x;
}
Series coefficient(const Curve &f, const Series &x, const Series &b,
                   const Series &d, bool back) {
  auto [value,slope]=f.eval(x,back);
  assert(order(value-d*b*b)==n);
  // Select an invertible denominator. Verify both equalities, including
  // the one with a vanishing multiplier at a ramification point.
  Series w=order(b)==0 ? deriv(x)/(2*b) : d*deriv(b)/slope;
  assert(order(w)==0);
  equal(deriv(x),2*b*w);
  equal(d*deriv(b),slope*w);
  // Compare ordinary series differentiation of a quotient against
  // the result from its two partial derivatives in this chart.
  Series center;
  center.c[0]=x.c[0];
  Series num=x*x*x+b*x+2*b*b, den=1+(x-center)*(x-center);
  Series nx=3*x*x+b, nb=x+4*b;
  Series dx=2*(x-center);
  Series a=((nx*den-num*dx)*(2*b)+nb*den*slope/d)/(den*den);
  equal(deriv(num/den),a*w);
  return w;
}
void check(const char *name, const Curve &f) {
  int affine=0, branch=0, overlap=0, infinity=0;
  for (int k : {-3,-2,-1,1,2,3}) {
    Series t;
    t.c[1]=k;
    t.c[2]=k+1;
    t.c[3]=-3;
    auto finite=[&](const Series &x,const Series &b,const Series &d) {
      Series w=coefficient(f,x,b,d,false);
      if (order(x)==0) {
        Series u=1/x, v=b*u*u*u;
        Series eta=coefficient(f,u,v,d,true);
        equal(w,(0-u)*eta);
        assert(order(w-u*eta)==0);
        ++overlap;
      }
    };
    for (int x0 : {-5,-4,5,6,8,9}) {
      Series x=x0+t, value=f.eval(x,false).first, d;
      d.c[0]=value.c[0];
      for (int sign : {-1,1}) {
        finite(x,root(value,sign),d);
        ++affine;
      }
    }
    for (int a : f.roots) {
      Series x=solve(f,a,t,false);
      finite(x,t,1);
      ++branch;
    }
    Series u=solve(f,0,t,true);
    Series eta=coefficient(f,u,t,1,true);
    // X=1/U and Y=V/U^3. Clearing the pole factors gives
    // 2V*w = -U*U' and 2V*X*w = -U'.
    Series w=(0-u)*eta, xw=0-eta;
    equal(2*t*w,(0-u)*deriv(u));
    equal(2*t*xw,0-deriv(u));
    assert(order(w)==2 && order(xw)==0);
    assert(order(2*t*u*u*eta+u*deriv(u))==3);
    // The coefficient of X^2*w would be xw/u, with a double pole.
    assert(order(xw)-order(u)==-2);
    ++infinity;
  }
  std::cout << name << " ordinary=" << affine << " branch=" << branch
            << " W=" << infinity << " reversed-sign-rejected=" << overlap
            << " wrong-twist-rejected=" << infinity << '\n';
}
void singular() {
  Curve f{1,{0,0,1,2,3}};
  auto [value,slope]=f.eval(0,false);
  assert(order(value)==n && order(slope)==n);
  Series t;
  t.c[1]=1;
  Series h=(t-1)*(t-2)*(t-3);
  Series d;
  d.c[0]=h.c[0];
  for (int sign : {-1,1}) {
    Series y=t*root(h,sign);
    equal(d*y*y,f.eval(t,false).first);
    assert(order(deriv(t))-order(2*y)==-1);
  }
  std::cout << "node both partial derivatives vanish, simple pole on both branches\n";
}
}
int main() {
  check("A",{1,{-2,-1,0,1,2}});
  check("4B",{4,{0,1,3,4,7}});
  singular();
}
