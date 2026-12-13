#include "first_geometry.inc"

struct Anchor {
    Place place;
    EC trace;
    int parent;
    int column;
    int sign;
};

Poly<Z> conic_at(const Conic& q, const Poly<Z>& x, const Poly<Z>& y) {
    return (x*x).scale(q.c[0]) + (x*y).scale(q.c[1]) + (y*y).scale(q.c[2]) +
           x.scale(q.c[3]) + y.scale(q.c[4]) + one.scale(q.c[5]);
}

Parametrization chart(const Conic& q, const GeneralPoint& base) {
    Poly<Z> m{q.c[0],q.c[1],q.c[2]};
    Poly<Z> l{conic_dx(q,base),conic_dy(q,base)};
    return {-1,m,m.scale(base.x)-l,m.scale(base.y)-l*variable,{}};
}

Poly<Z> slope_factor(const Place& point, const GeneralPoint& base) {
    auto den = point.x - Poly<Z>{base.x};
    if (std::get<0>(xgcd(den,point.field)) != one) return {};
    auto slope = reduce_ratio(point.y - Poly<Z>{base.y},den,point.field);
    if (point.field.degree()==1) return variable-Poly<Z>{cb_coefficient(slope,0)};
    const int d = point.field.degree();
    std::vector<Poly<Z>> coefficients{one};
    auto conjugate=slope;
    for (int i=0; i<d; ++i) {
        std::vector<Poly<Z>> updated(coefficients.size()+1);
        for (size_t j=0;j<coefficients.size();++j) {
            updated[j] = (updated[j]-coefficients[j]*conjugate)%point.field;
            updated[j+1] = (updated[j+1]+coefficients[j])%point.field;
        }
        coefficients=std::move(updated);
        if (i+1<d) conjugate=powmod(conjugate,prime,point.field);
    }
    std::vector<Z> base_coefficients;
    for (const auto& coefficient:coefficients) {
        require(coefficient.degree()<=0,"slope factor descends");
        base_coefficients.push_back(cb_coefficient(coefficient,0));
    }
    return Poly<Z>(std::move(base_coefficients));
}

void emit_places(std::ostream& out,const std::vector<Poly<Z>>& factors) {
    out << '[';
    for (size_t i=0;i<factors.size();++i) {
        if (i) out << ',';
        cb_emit_poly(out,factors[i]);
    }
    out << ']';
}

int main(int argc,char** argv) {
    try {
        require(argc==4,"usage: second output.json begin end");
        const auto model=read_json("model.json"), backmap=read_json("backmap.json"),
                   census=read_json("census.json"), accepted=read_json("accepted.json"),
                   previous=read_json("first.json");
        const mpz_class order("6277101735386680763835789423176059013767194773182842284081");
        prime=mpz_class(model.at("p").scalar);
        variable=Poly<Z>{Z(0),Z(1)}; one=Poly<Z>{Z(1)}; modulus=variable;
        require(mpz_fdiv_ui(prime.get_mpz_t(),4)==3,"square root field");
        const mpz_class sqrt_exp=(prime+1)/4;
        CBExtensionMap map(model,backmap);
        QuarticKM km(model,accepted.at("pool"));
        std::vector<EC> columns;
        std::map<std::string,int> labels;
        for (const auto& value:previous.at("columns").arr) {
            auto point=pc_read_point(value);
            require(labels.emplace(cb_image_key(point),int(columns.size())).second,"old column distinctness");
            columns.push_back(point);
        }
        auto label=[&](EC point)->std::pair<int,int> {
            if (point.zero) return {-1,0};
            int sign=1;
            if ((-scalar(point.y)).x<scalar(point.y).x) { point=point.neg();sign=-1; }
            auto [it,fresh]=labels.emplace(cb_image_key(point),int(columns.size()));
            if (fresh) columns.push_back(point);
            return {it->second,sign};
        };
        auto fixed_index=previous.at("fixed_index").integer();
        auto q=cb_read_place(census.at("degree2").arr.at(size_t(fixed_index)));
        Anchor fixed{{q.u,variable,q.v},pc_read_point(previous.at("fixed_trace")),-1,
                     previous.at("target_id").integer(),0};
        require(trace_place(map,fixed.place,order)==fixed.trace,"fixed trace replay");
        auto [fixed_id,fixed_sign]=label(fixed.trace);
        require(fixed_id==fixed.column,"fixed signed label");
        fixed.sign=fixed_sign;

        std::array<std::vector<Anchor>,4> degree;
        std::set<std::string> seen;
        int parent=0;
        for (const auto& arm:previous.at("arms").arr) {
            for (const auto& previous_row:arm.at("candidates").arr) {
                require(previous_row.at("status").scalar=="admitted","frozen first rows");
                Conic conic;
                auto coeff=base_poly(previous_row.at("conic"));
                for (int i=0;i<6;++i) conic.c[size_t(i)]=coeff.at(i);
                seen.insert(conic_text(conic));
                auto old_id=previous_row.at("anchors").arr.at(
                    size_t(previous_row.at("chart").integer())).integer();
                const auto& point=km.points.at(size_t(old_id));
                auto param=chart(conic,{Z(point.x),point.y});
                for (const auto& value:previous_row.at("residuals").arr) {
                    const auto factor=base_poly(value.at("factor"));
                    Place place{factor,reduce_ratio(param.x_numerator,param.denominator,factor),
                                      reduce_ratio(param.y_numerator,param.denominator,factor)};
                    auto trace=pc_read_point(value.at("trace"));
                    auto [id,sign]=label(trace);
                    require(id==value.at("id").integer() && sign==value.at("sign").integer(),
                            "first residual signed column");
                    require((conic_at(conic,place.x,place.y)%factor).degree()<0,
                            "first residual on parent conic");
                    degree[size_t(factor.degree())].push_back({std::move(place),trace,parent,id,sign});
                }
                ++parent;
            }
        }
        require(parent==1024 && degree[1].size()==1067 && degree[2].size()==539 &&
                degree[3].size()==309,"frozen first residual counts");
        using Group=std::vector<const Anchor*>;
        std::vector<Group> groups;
        std::vector<bool> used(degree[1].size());
        size_t cursor=0;
        for (const auto& quadratic:degree[2]) {
            size_t slot=cursor;
            while (used[slot] || degree[1][slot].parent==quadratic.parent)
                slot=(slot+1)%degree[1].size();
            used[slot]=true;
            cursor=(slot+1)%degree[1].size();
            groups.push_back({&fixed,&quadratic,&degree[1][slot]});
        }
        std::vector<const Anchor*> unused;
        for (size_t i=0;i<used.size();++i) if (!used[i]) unused.push_back(&degree[1][i]);
        require(unused.size()==528,"frozen rational remainder");
        for (size_t i=0;i<176;++i) {
            groups.push_back({&fixed,unused[i],unused[i+176],unused[i+352]});
        }
        for (size_t i=0;i<degree[3].size();++i) {
            const auto& cubic=degree[3][i];
            size_t a=(3*i+127)%degree[1].size();
            while (degree[1][a].parent==cubic.parent) a=(a+1)%degree[1].size();
            size_t b=(a+503)%degree[1].size();
            while (degree[1][b].parent==cubic.parent || degree[1][b].parent==degree[1][a].parent)
                b=(b+1)%degree[1].size();
            groups.push_back({&cubic,&degree[1][a],&degree[1][b]});
        }
        require(groups.size()==1024,"frozen trial count");
        int begin=std::stoi(argv[2]),end=std::stoi(argv[3]);
        require(begin>=0 && begin<end && end<=int(groups.size()),"valid shard bounds");
        std::ofstream output(argv[1]);
        require(bool(output),"open output");
        std::map<int,EC> checked;
        for (int j=begin;j<end;++j) {
            const auto& group=groups[size_t(j)];
            output << "{\"i\":" << j << ",\"anchors\":[";
            for (size_t i=0;i<group.size();++i) {
                if (i) output << ',';
                output << group[i]->column;
            }
            output << ']';
            auto reject=[&](const char* why) {output << ",\"status\":\"" << why << "\"}\n";};
            Conic conic;
            std::vector<Place> fit_places;
            int fitted_degree=0;
            for (const auto* anchor:group) {
                fit_places.push_back(anchor->place);
                fitted_degree+=anchor->place.field.degree();
            }
            require(fitted_degree==5,"degree five interpolation");
            if (!fit_conic(fit_places,conic)) {
                reject("rank");continue;
            }
            if (conic_det(conic)==Z(0)) { reject("singular");continue; }
            if (!seen.insert(conic_text(conic)).second) { reject("duplicate");continue; }
            GeneralPoint base;
            Parametrization param;
            Poly<Z> restriction, known;
            std::vector<Poly<Z>> anchor_factors;
            const Z a=conic.c[0],b=conic.c[1],c=conic.c[2],d=conic.c[3],e=conic.c[4],f=conic.c[5];
            if (c==Z(0)) { reject("linear_y_chart");continue; }
            for (int attempt=0;attempt<64;++attempt) {
                Z bx(attempt), linear=b*bx+e, constant=a*bx*bx+d*bx+f;
                Z disc=linear*linear-Z(4)*c*constant;
                mpz_class root;
                mpz_powm(root.get_mpz_t(),disc.x.get_mpz_t(),sqrt_exp.get_mpz_t(),prime.get_mpz_t());
                Z square_root(root);
                if (square_root*square_root!=disc || square_root==Z(0)) continue;
                base={bx,(-linear+square_root)/(Z(2)*c)};
                require(conic_at(conic,{base.x},{base.y}).degree()<0,"conic chart base incidence");
                param=chart(conic,base);
                auto candidate=conic_restriction(km.terms,param);
                if (candidate.degree()!=8 ||
                    std::get<0>(xgcd(candidate,cb_diff(candidate)))!=one ||
                    std::get<0>(xgcd(candidate,param.denominator))!=one) continue;
                Poly<Z> product=one;
                std::vector<Poly<Z>> slopes;
                for (auto* anchor:group) {
                    auto factor=slope_factor(anchor->place,base);
                    if (factor.degree()!=anchor->place.field.degree()) break;
                    slopes.push_back(factor);
                    product=product*factor;
                }
                if (slopes.size()!=group.size() || product.degree()!=5 ||
                    (candidate%product).degree()>=0) continue;
                restriction=std::move(candidate);
                known=std::move(product);
                anchor_factors=std::move(slopes);
                break;
            }
            if (known.degree()!=5) {reject("chart_or_nonsimple");continue;}
            std::vector<Place> section;
            for (auto* anchor:group) {
                const auto& place=anchor->place;
                require((conic_at(conic,place.x,place.y)%place.field).degree()<0,
                        "second conic anchor incidence");
                auto [it,fresh]=checked.emplace(anchor->column,anchor->trace);
                if (fresh) require(trace_place(map,place,order)==it->second,"promoted trace replay");
                section.push_back(place);
            }
            auto residual=restriction.exact(known);
            require(residual.degree()==3 && known*residual==restriction,"complete section");
            auto factors=factor_cubic(residual);
            std::vector<EC> traces;
            for (const auto& factor:factors) {
                Place place{factor,reduce_ratio(param.x_numerator,param.denominator,factor),
                                  reduce_ratio(param.y_numerator,param.denominator,factor)};
                require((conic_at(conic,place.x,place.y)%factor).degree()<0,"residual incidence");
                traces.push_back(trace_place(map,place,order));
                section.push_back(std::move(place));
            }
            require(km_section(km,section),"second pass actual KM zero");
            SparseRow row;
            for (const auto* anchor:group) row[anchor->column]+=anchor->sign;
            for (const auto& ref:previous.at("reference").arr) {
                const auto& image=accepted.at("images").arr.at(size_t(ref.integer()));
                const int id=image.at("projected_index").integer();
                if (id>=0) row[id]-=2*image.at("sign").integer();
            }
            for (const auto& trace:traces) {
                auto [id,sign]=label(trace);
                if (id>=0) row[id]+=sign;
            }
            row_clean(row,order);
            EC sum;
            for (const auto& [id,weight]:row) sum=sum.add(cb_scaled(columns[size_t(id)],weight));
            require(sum.zero,"second pass P192 zero sum");
            output << ",\"status\":\"admitted\",\"conic\":";
            cb_emit_poly(output,Poly<Z>(std::vector<Z>(conic.c.begin(),conic.c.end())));
            output << ",\"chart\":[\"" << base.x.x << "\",\"" << base.y.x << "\"],\"restriction\":";
            cb_emit_poly(output,restriction);
            output << ",\"anchor_factors\":";
            emit_places(output,anchor_factors);
            output << ",\"residuals\":[";
            for (size_t i=0;i<factors.size();++i) {
                if (i) output << ',';
                output << "{\"factor\":";
                cb_emit_poly(output,factors[i]);
                output << ",\"trace\":";
                cb_emit_point(output,traces[i]);
                output << '}';
            }
            output << "]}\n";
            if (j%64==0) { output.flush(); std::cerr << "candidate " << j << '\n'; }
        }
        require(bool(output),"second result write");
        return 0;
    } catch (const std::exception& error) {
        std::cerr << "REJECT " << error.what() << '\n';return 1;
    }
}
