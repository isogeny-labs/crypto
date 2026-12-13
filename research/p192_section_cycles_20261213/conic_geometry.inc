struct GeneralPoint {Z x,y;};
struct Conic {
    std::array<Z,6> c{}; // x^2, xy, y^2, x, y, 1
};
Z conic_dx(const Conic& q,const GeneralPoint& p){return Z(2)*q.c[0]*p.x+q.c[1]*p.y+q.c[3];}
Z conic_dy(const Conic& q,const GeneralPoint& p){return q.c[1]*p.x+Z(2)*q.c[2]*p.y+q.c[4];}
Z conic_det(const Conic& q){
    const Z& a=q.c[0];const Z& b=q.c[1];const Z& c=q.c[2];const Z& d=q.c[3];const Z& e=q.c[4];const Z& f=q.c[5];
    return Z(2)*a*(Z(4)*c*f-e*e)-b*(Z(2)*b*f-e*d)+d*(b*e-Z(2)*c*d);
}
std::string conic_text(const Conic& q){std::string out;for(size_t i=0;i<q.c.size();++i)out+=(i?",":"")+q.c[i].x.get_str();return out;}
struct Parametrization {
    int base_slot=-1;
    Poly<Z> denominator,x_numerator,y_numerator;
    std::array<Z,5> roots{};
};

Poly<Z> conic_restriction(const std::map<std::array<int,3>,Z>& terms,const Parametrization& p){
    Poly<Z> out;
    for(const auto& [e,c]:terms){require(e[0]+e[1]+e[2]==4,"homogeneous quartic term");out=out+(poly_power(p.x_numerator,e[0])*poly_power(p.y_numerator,e[1])*poly_power(p.denominator,e[2])).scale(c);}
    return out;
}
