#ifdef NDEBUG
#error "Assertions must be enabled"
#endif
#include <array>
#include <cassert>
#include <gmpxx.h>
#include <iostream>
#include <vector>

// Exact specialization of H^0(dW-P-Q) over Q. Work with jets of
// sections in a local frame, including at the ramification points.
namespace {
using Q = mpq_class;
using Poly = std::vector<Q>;
using Jet = std::array<Q,3>;
using Roots = std::array<int,5>;

Poly multiply(const Poly &f, const Poly &g) {
  Poly h(f.size()+g.size()-1);
  for (size_t i=0;i<f.size();++i) for (size_t j=0;j<g.size();++j)
    h[i+j]+=f[i]*g[j];
  return h;
}
bool smooth(Poly f) {
  Poly g(f.size()-1);
  for (size_t k=1;k<f.size();++k) g[k-1]=k*f[k];
  while (!g.empty()) {
    while (f.size()>=g.size()) {
      Q r=f.back()/g.back();
      for (size_t k=0;k<g.size();++k) f[f.size()-g.size()+k]-=r*g[k];
      while (!f.empty() && f.back()==0) f.pop_back();
    }
    std::swap(f,g);
  }
  return f.size()==1;
}
Jet prod(Jet a, Jet b) {
  return {a[0]*b[0],a[0]*b[1]+a[1]*b[0],a[0]*b[2]+a[1]*b[1]+a[2]*b[0]};
}
Jet eval(const Poly &f, Jet x) {
  Jet y{};
  for (auto i=f.rbegin();i!=f.rend();++i) {
    y=prod(y,x);
    y[0]+=*i;
  }
  return y;
}

struct Point { int x,y; bool W; };
std::vector<Jet> sections(const Poly &f, Point p, int d) {
  Jet x{p.x,1,0},y{p.y,0,0};
  if (!p.W) {
    Jet g=eval(f,x);
    if (!p.y) {
      assert(g[1]!=0);
      x={0,0,1/g[1]};
      y[1]=1;
    } else {
      y[1]=g[1]/(2*p.y);
      y[2]=(g[2]-y[1]*y[1])/(2*p.y);
    }
    assert(eval(f,x)==prod(y,y));
  }
  std::vector<Jet> rows;
  for (int k : {0,5}) {
    Jet v=k==0 ? Jet{1,0,0} : y;
    for (int m=k;m<=d;m+=2) {
      if (p.W) {
        // X=t^-2, t^5 Y=1+f_4 t^2/2+O(t^4).
        Jet b{};
        if (d-m<=2) b[d-m]=1;
        if (k==5 && m==d) b[2]=f[4]/2;
        rows.push_back(b);
      } else {
        rows.push_back(v);
        v=prod(x,v);
      }
    }
  }
  return rows;
}
Q det(const std::vector<Jet> &m, int i, int j, int k) {
  return m[i][0]*m[j][k]-m[j][0]*m[i][k];
}
int rank(const std::vector<Jet> &m) {
  int r=0;
  for (int i=0;i<int(m.size());++i) {
    if (m[i][0]!=0 || m[i][1]!=0) r=1;
    for (int j=0;j<i;++j) if (det(m,i,j,1)!=0) return 2;
  }
  return r;
}
struct Totals { int dims=0, trivial=0, jumps=0, lifts=0, lost=0, bad=0; };

// At a collision the two equations are the value and the divided
// difference. To first order the latter is row 1 plus t times row 2.
// Cofactors lift a basis without choosing any roots of a polynomial.
void lift(const std::vector<Jet> &m, Totals &r) {
  const int n=m.size();
  for (int i=0;i<n;++i) for (int j=0;j<i;++j) if (det(m,i,j,1)!=0) {
    for (int k=0;k<n;++k) if (k!=i && k!=j) {
      Q a=0,b=0,c=0,d=0,e=0;
      std::array<int,3> cols{i,j,k};
      for (int z=0;z<3;++z) {
        int x=cols[z], y=cols[(z+1)%3], w=cols[(z+2)%3];
        const Q u=det(m,y,w,1),v=det(m,y,w,2);
        a+=u*m[x][0]; b+=v*m[x][0]; c+=u*m[x][1];
        d+=v*m[x][1]; e+=u*m[x][2];
      }
      assert(a==0 && b==0 && c==0 && d+e==0);
      if (e!=0) {
        assert(d-e!=0);
        ++r.bad;
      }
      ++r.lifts;
    }
    return;
  }
  assert(false);
}

int dim(int d) { return d<0 ? 0 : 1+d/2; }

void run(const Roots &roots, int y) {
  Poly f{1};
  std::vector<Point> pts{{0,0,true},{0,0,false}};
  for (int x: roots) {
    f=multiply(f,Poly{-x,1});
    for (int s: {-1,1}) pts.push_back({x,s*y,false});
  }
  f[0]+=y*y;
  assert(f[0]==0 && smooth(f));
  Totals r;
  for (int d=0;d<=10;++d) for (Point p: pts) for (Point q: pts) {
    auto m=sections(f,p,d);
    const auto w=sections(f,q,d);
    const bool same=p.W==q.W && p.x==q.x && p.y==q.y;
    const bool opposite=p.W==q.W && p.x==q.x && p.y==-q.y;
    if (!same) for (size_t i=0;i<m.size();++i) m[i][1]=w[i][0];
    const int weight=opposite ? 0 : 2-int(p.W)-int(q.W);
    const int h=int(m.size())-rank(m);
    assert(h==dim(d-2-weight)+dim(d-2+weight-5));
    if (d==2) { assert((h>0)==opposite); r.trivial+=h; }
    if (d==4) { assert((h==2)==opposite); r.jumps+=int(h==2); }
    if (d>=5) assert(h==d-3);
    if (same && d>=5) {
      lift(m,r);
      for (auto &v:m) v[1]=v[0];
      assert(int(m.size())-rank(m)!=h);
      ++r.lost;
    }
    ++r.dims;
  }
  assert(r.dims==1584 && r.trivial==12 && r.jumps==12);
  assert(r.lifts==324 && r.lost==72 && r.bad>0);
  std::cout << "y=" << y << " dimensions=" << r.dims << " trivial=" << r.trivial
            << " jumps=" << r.jumps << " lifts=" << r.lifts << " omitted rows="
            << r.lost << " reversed corrections=" << r.bad << '\n';
}
}

int main() {
  run({-2,-1,1,2,4},4);
  run({-3,-1,1,3,4},6);
  Poly f{0,0,1};
  for (int x : {1,2,3}) f=multiply(f,Poly{-x,1});
  assert(!smooth(f) && eval(f,Jet{0,1,0})[1]==0);
  std::cout << "node rejected, branch parameter has no inverse derivative\n";
}
