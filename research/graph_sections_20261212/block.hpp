// Reduced single-block section. Coefficient arithmetic takes place in K[x]/g.
// The three section roots implement an independent interpolation isomorphism.
void block_check(const Geometry& geo,const Curve& c,int id,const Poly& line,
                 const Point& p1,const Point& p2,const Point& p3) {
    std::array<Point,3> points{geo.point(),geo.point(),geo.point()};
    const auto x=var(0), u=var(1), v=var(2);
    const auto f=x*x*x+Poly(c.a)*x+Poly(c.b);
    const Poly g=f-line*line;
    auto rem=[&](const Poly& a){return normal(a,{g});};
    Triple X{};
    int j=0;
    for (const auto* point:{&p1,&p2,&p3}) {
        X[j]=geo.read(*point).x;
        check(EC_POINT_copy(points[j].get(),point->get()),"block copy");
        ++j;
    }
    auto reciprocal=[&](const Poly& a){
        Triple values;
        for (int i=0;i<3;++i) {
            Poly z=normal(a,{x-Poly(X[i])});
            check(z.degree()==0 && !z.empty(),"block pole");
            values[i]=inv(z.lc());
        }
        Poly b=interpolate(x,X,values);
        check((rem(a*b)-1).empty(),"reciprocal");
        return b;
    };
    Poly A=x,B=1,C,D;
    for (unsigned k=1;k<=8;++k) {
        const Poly Y2=k==1 ? f : rem(C*C);
        const Poly M=3*A*A+Poly(c.a)*B*B;
        const Poly T=4*A*Y2;
        const Poly a=M*M-2*T, h=M*(T-a)-8*Y2*Y2;
        D=k==1 ? Poly(2) : rem(2*C*D);
        A=rem(a); C=rem(h); B=rem(f*D*D);
        const Poly H=rem(f*B*D);
        Triple actual_x,actual_y;
        for (int i=0;i<3;++i) {
            auto* q=points[i].get();
            check(EC_POINT_dbl(geo.e,q,q,nullptr),"block double");
            auto r=geo.read(points[i]);
            actual_x[i]=r.x; actual_y[i]=r.y;
        }
        const Poly I=interpolate(x,X,actual_x), J=interpolate(x,X,actual_y);
        check(rem(B*I-A).empty() && rem(H*J-line*C).empty(),"block image");
        check(I.degree()==2 && H.degree()>0,"nondegeneracy");
        const Poly R=reciprocal(H), S=reciprocal(B);
        const Poly gamma(mod((R.degree()==2 ? R.lc() : Z(0))*inv(I.lc())));
        const Poly L=R-gamma*I+gamma*u;
        check(L.degree()<=1,"linear lift");
        const Poly K=rem(gamma*H*S), correction=K*v-rem(K*J);
        const Poly r=u*B-A, s=v*H-line*C;
        check(rem(S*r-u+I).empty(),"x certificate");
        check(rem(L*s-correction*r-v+J).empty(),"y certificate");
        const unsigned d=1U<<(2*k), e=3*d/2+1, sd=e+1;
        check(d+correction.degree()<=sd && d+S.degree()<=sd,"multiplier degrees");
        if (k==1) {
            // Use unreduced sources here, including the true degree-seven row.
            const Poly rawB=4*f, rawH=8*f*f;
            List F{g,u*rawB-a,v*rawH-line*h};
            const auto full=Matrix(F,3).solve();
            check(full.sd==sd,"explicit block degree");
            agree({g,u-I,v-J},full.basis);
        }
        const auto rows=choose(sd,3)+choose(sd-d+3,3)+choose(sd-e+3,3);
        std::cout<<c.name<<','<<id<<','<<k<<','<<d<<','<<e<<','<<I.degree()
                 <<','<<H.degree()<<','<<sd<<','<<rows<<','<<choose(sd+3,3)
                 <<','<<(k==1?"explicit+quotient":"quotient")<<'\n';
    }
}
