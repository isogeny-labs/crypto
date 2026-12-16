// Exact stage-by-stage elimination on three ordered images.
// The independent point oracle never supplies the next system's coordinates.
Z value_at(const Poly& f,const Poly& x,const Z& z) {
    Poly r=normal(f,{x-Poly(z)});
    check(r.degree()==0,"nonconstant specialization");
    return r.empty() ? Z(0) : r.lc();
}
void stages(const Geometry& geo,const Curve& c,int id,
            const Point& P,const Point& Q,const Point& R) {
    const std::array<const Point*,3> initial{&P,&Q,&R};
    for (int form=0;form<5;++form) for (int rev=0;rev<2;++rev) {
        std::array<Point,3> refs{geo.point(),geo.point(),geo.point()};
        Triple X,Y;
        for (int j=0;j<3;++j) {
            check(EC_POINT_copy(refs[j].get(),initial[j]->get()),"initialization");
            const auto a=geo.read(refs[j]);
            X[j]=a.x; Y[j]=a.y;
        }
        for (int k=1;k<=8;++k) {
            Chart chart(form==4,true,false);
            const auto& x=chart.x;
            chart.y=interpolate(x,X,Y);
            check(chart.y.degree()==1,"lost line section");
            auto F=chart.equations(c,form);
            const Poly g=(x-Poly(X[0]))*(x-Poly(X[1]))*(x-Poly(X[2]));
            check(normal(F.front(),{g}).empty(),"section membership");
            F.front()=g;
            if (rev) std::reverse(F.begin(),F.end());
            const auto answer=Matrix(F,chart.n).solve();
            std::cout<<k<<',';
            record(c,id,"double","aux",form,rev,chart,F,answer);
            if (answer.sd==0) break;
            check(answer.basis.size()==chart.n && answer.basis.front().t==g.t,"shape");
            const auto U=normal(chart.u,answer.basis), V=normal(chart.v,answer.basis);
            for (int j=0;j<3;++j) {
                const auto old=X[j];
                X[j]=value_at(U,x,old);
                Y[j]=value_at(V,x,old);
                auto* z=refs[j].get();
                check(EC_POINT_dbl(geo.e,z,z,nullptr),"stage double");
                const auto expected=geo.read(refs[j]);
                check(expected.x==X[j] && expected.y==Y[j],"stage mismatch");
            }
        }
    }
}
