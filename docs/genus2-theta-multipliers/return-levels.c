/* Independent integral model for the two directions of the return through
   the ordinary and two elliptic factors. Reductions are at each map. */
#include <assert.h>
#include <stdio.h>
typedef struct { int a,b,c,d,f,g,h,t; } Point;

static Point reduce(Point p, int m) {
#define R(x) (((x) % m + m) % m)
  return (Point){R(p.a),R(p.b),R(p.c),R(p.d),R(p.f),R(p.g),R(p.h),R(p.t)};
#undef R
}
static int same(Point x, Point y) {
  return x.a==y.a && x.b==y.b && x.c==y.c && x.d==y.d &&
         x.f==y.f && x.g==y.g && x.h==y.h && x.t==y.t;
}
static Point multiple(Point z, int n, int m) {
  return reduce((Point){n*z.a,n*z.b,n*z.c,n*z.d,n*z.f,n*z.g,n*z.h,n*z.t},m);
}
static Point transfer(Point z, int sign, int m, int omit) {
  /* back in product coordinates (k,i,j,l,x,y,u,v) */
  Point r=reduce((Point){z.a+z.c+z.f,z.b+z.d+z.g,z.h,3*z.t,
    2*z.f-z.a-z.c,2*z.g-z.b-z.d,z.f+z.a-2*z.c,z.g+z.b-2*z.d},m);
  /* Exchange j,l and shear both elliptic factors. Opposite sign inverts. */
  Point w=reduce((Point){r.a+sign*r.b,r.b,omit?0:r.d,r.c,
    r.f+sign*r.g,r.g,r.h+sign*r.t,r.t},m);
  /* theta */
  return reduce((Point){w.a-w.f+w.h,w.b-w.g+w.t,w.a-w.h,w.b-w.t,
    w.a+w.f,w.b+w.g,3*w.c,w.d},m);
}
static Point direct(Point z, int sign, int m) {
  return reduce((Point){3*(z.a+sign*z.b),3*z.b,3*(z.c+sign*z.d),3*z.d,
                        3*(z.f+sign*z.g),3*z.g,9*z.t,z.h},m);
}
static void test(int m, int sign) {
  Point zero={0};
  int total=0,exact=0,bad=0,miss=0;
  /* Count slots in coordinate pairs, including repeated one-axis inputs. */
  for (int i=0;i<8;i++) for (int j=i+1;j<8;j++) {
    for (int x=0;x<m;x++) for (int y=0;y<m;y++) {
      int a[8]={0}; a[i]=x; a[j]=y;
      Point z={a[0],a[1],a[2],a[3],a[4],a[5],a[6],a[7]};
      Point r=transfer(z,sign,m,0);
      Point nine=multiple(z,9,m);
      assert(same(r,direct(z,sign,m)));
      assert(same(transfer(r,-sign,m,0),nine));
      if (same(r,zero)) {
        assert(same(nine,zero));
        exact+=!same(multiple(z,3,m),zero);
      }
      Point v=transfer(z,sign,m,1);
      bad+=same(v,zero) && !same(nine,zero);
      for (int k=2;k<=3;k++) {
        if (same(multiple(r,k,m),zero)) {
          assert(same(multiple(z,9*k,m),zero));
          if (k==3) miss+=!same(nine,zero);
        }
      }
      total++;
    }
  }
  /* Order nine requires an order-nine t. Each of the six other shear
     coordinates has three choices, and h has one. With a lost projection
     every t outside the nine-torsion works. Tripling gives 18 choices
     of exact order 27, with nine choices per shear coordinate and three
     for h. */
  assert(total==28*m*m);
  assert(exact==6*(6*3+1));
  assert(bad==(m-9)*(6*3+1));
  assert(miss==18*(6*9+3));
  printf("level=%d direction=%d slots=%d order9=%d missing_projection=%d triple_extra=%d\n",
         m,sign,total,exact,bad,miss);
}
int main(void) {
  for (int sign=-1;sign<=1;sign+=2) {
    test(27,sign);
    test(81,sign);
  }
}
