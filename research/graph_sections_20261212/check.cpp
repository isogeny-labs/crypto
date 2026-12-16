// The cubic section has exactly three distinct points.
// Check the Macaulay answer against the interpolants for all coordinates.
#include "../doubling_degree_20261212/degree.hpp"
using namespace graph;
namespace {
struct XY { Z x,y; };
struct Geometry {
    const EC_GROUP* e;
    explicit Geometry(const Curve& c):e(c.e.get()) {}
    Point point() const {
        Point q(EC_POINT_new(e),EC_POINT_free);
        check(bool(q),"allocation");
        return q;
    }
    XY read(const Point& q) const {
        Num x(BN_new(),BN_free),y(BN_new(),BN_free);
        check(x && y && EC_POINT_get_affine_coordinates(e,q.get(),x.get(),y.get(),nullptr),"finite");
        return {integer(x.get()),integer(y.get())};
    }
    Point add(const Point& a,const Point& b) const {
        auto q=point();
        check(EC_POINT_add(e,q.get(),a.get(),b.get(),nullptr),"addition");
        return q;
    }
};
using Triple=std::array<Z,3>;
Poly interpolate(const Poly& x,const Triple& abscissa,const Triple& value) {
    Poly out;
    for (size_t i=0;i<3;++i) {
        Poly term(value[i]);
        for (size_t j=0;j<3;++j) if (i!=j)
            term=term*(x-Poly(abscissa[j]))*Poly(inv(abscissa[i]-abscissa[j]));
        out=out+term;
    }
    return out;
}
#include "block.hpp"
#include "stages.hpp"
bool staged=false;
bool blocks_only=false;
void sections(const Curve& c) {
    const Geometry geo(c);
    std::vector<Point> multiples;
    multiples.push_back(geo.point());
    check(EC_POINT_set_to_infinity(geo.e,multiples[0].get()),"identity");
    for (int i=1;i<=128;++i) {
        auto q=geo.point();
        check(EC_POINT_add(geo.e,q.get(),multiples.back().get(),
                           EC_GROUP_get0_generator(geo.e),nullptr),"generator step");
        multiples.push_back(std::move(q));
    }
    const auto fixed=geo.read(multiples[128]);
    for (int i=1;i<=32;++i) {
        if (staged && i>8) break;
        const Point& P=multiples[i];
        const Point& Q=multiples[i+32];
        auto R=geo.add(P,Q);
        check(EC_POINT_invert(geo.e,R.get(),nullptr),"point inverse");
        if (staged) { stages(geo,c,i,P,Q,R); continue; }
        const auto A=geo.read(P), B=geo.read(Q);
        const Z slope=mod((B.y-A.y)*inv(B.x-A.x)), offset=mod(A.y-slope*A.x);
        if (blocks_only) {
            block_check(geo,c,i,Poly(slope)*var(0)+Poly(offset),P,Q,R);
            continue;
        }
        for (bool dbl:{true,false}) {
            Triple X,U,V,W,Mval;
            int j=0;
            for (const auto* q:std::array<const Point*,3>{&P,&Q,&R}) {
                const auto t=geo.read(*q);
                check(mod(slope*t.x+offset)==t.y,"line");
                const auto image=geo.read(geo.add(*q,dbl ? *q : multiples[128]));
                X[j]=t.x; U[j]=image.x; V[j]=image.y;
                if (dbl) {
                    W[j]=inv(2*t.y);
                    Mval[j]=mod(W[j]*(3*t.x*t.x+c.a));
                } else {
                    W[j]=inv(fixed.x-t.x);
                    Mval[j]=mod(W[j]*(fixed.y-t.y));
                }
                ++j;
            }
            for (int form=0;form<5;++form) {
                Chart chart(form==4,true,false);
                const auto& x=chart.x;
                chart.y=Poly(slope)*x+Poly(offset);
                auto F=chart.equations(c,form,dbl,Poly(fixed.x),Poly(fixed.y));
                List expected{(x-Poly(X[0]))*(x-Poly(X[1]))*(x-Poly(X[2])),
                              chart.u-interpolate(x,X,U),chart.v-interpolate(x,X,V),
                              chart.w-interpolate(x,X,W)};
                if (form==4) expected.push_back(chart.m-interpolate(x,X,Mval));
                check(expected.front().t==F.front().t,"section cubic");
                unsigned sd=0;
                for (int rev=0;rev<2;++rev) {
                    if (rev) std::reverse(F.begin(),F.end());
                    auto result=Matrix(F,chart.n).solve();
                    record(c,i,dbl?"double":"add","aux",form,rev,chart,F,result);
                    if (result.sd) agree(expected,result.basis);
                    if (rev) check(sd==result.sd,"changed threshold");
                    sd=result.sd;
                }
            }
        }
    }
}
}
int main(int argc,char** argv) {
    blocks_only=argc==2 && std::string(argv[1])=="--blocks";
    staged=argc==2 && std::string(argv[1])=="--stages";
    check(blocks_only || staged || argc==1,"usage: check [--blocks|--stages]");
    if (staged) std::cout<<"stage,";
    if (blocks_only) std::cout<<"curve,case,k,x_degree,y_degree,deg_I,deg_H_mod_g,sd,derived_rows,derived_columns,check\n";
    else header();
    panel(sections);
}
