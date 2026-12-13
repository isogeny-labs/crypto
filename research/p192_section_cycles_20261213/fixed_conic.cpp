#include "first_geometry.inc"
int main(int argc, char** argv) {
    try {
        require(argc == 2, "usage: fixed-conic output.json");
        const auto model = read_json("model.json");
        const auto backmap = read_json("backmap.json");
        const auto census = read_json("census.json");
        const auto accepted = read_json("accepted.json");
        const mpz_class order("6277101735386680763835789423176059013767194773182842284081");
        prime = mpz_class(model.at("p").scalar);
        variable = Poly<Z>{Z(0), Z(1)};
        one = Poly<Z>{Z(1)};
        modulus = variable;
        require(census.at("degree2").arr.size() == 115, "frozen census places");
        CBExtensionMap map(model,backmap);
        BRMap affine_map(model,backmap);
        QuarticKM km(model,accepted.at("pool"));

        std::vector<EC> columns;
        std::map<std::string,int> column_index;
        for (const auto& binding : accepted.at("projected_base").arr) {
            auto point = pc_read_point(binding);
            require(column_index.emplace(cb_image_key(point),int(columns.size())).second,
                    "unique baseline column");
            columns.push_back(point);
        }
        const int base_size = int(columns.size());
        require(base_size == 9977, "baseline width");
        auto label = [&](EC point) -> std::pair<int,int> {
            if (point.zero) return {-1,0};
            int sign = 1;
            if ((-scalar(point.y)).x < scalar(point.y).x) {
                point = point.neg();
                sign = -1;
            }
            auto [it, fresh] = column_index.emplace(cb_image_key(point),int(columns.size()));
            if (fresh) columns.push_back(point);
            return {it->second,sign};
        };
        auto generator = EC(
            F(Poly<Z>{Z(mpz_class("188DA80EB03090F67CBF20EB43A18800F4FF0AFD82FF1012",16))}),
            F(Poly<Z>{Z(mpz_class("07192B95FFC8DA78631011ED6B24CDD573F977A11E794811",16))}));
        const int generator_id = label(generator).first;
        int fixed_index = -1, target_id = -1;
        Place fixed;
        EC fixed_trace;
        for (const auto& item : census.at("degree2").arr) {
            ++fixed_index;
            auto place = cb_read_place(item);
            EC saved = pc_read_point(item.at("trace"));
            if (saved.zero || saved == generator || saved == generator.neg()) continue;
            auto canonical = (-scalar(saved.y)).x < scalar(saved.y).x ? saved.neg() : saved;
            if (column_index.count(cb_image_key(canonical))) continue;
            fixed = {place.u,variable,place.v};
            fixed_trace = trace_place(map,fixed,order);
            require(fixed_trace == saved, "frozen census trace replay");
            target_id = label(fixed_trace).first;
            break;
        }
        require(target_id >= 0, "fixed nonzero trace outside baseline");

        std::vector<std::pair<int,int>> old_labels;
        std::vector<GeneralPoint> points;
        for (size_t i = 0; i < km.points.size(); ++i) {
            const auto& point = km.points[i];
            points.push_back({Z(point.x),point.y});
            const auto& image = accepted.at("images").arr[i];
            old_labels.push_back({image.at("projected_index").integer(),image.at("sign").integer()});
        }
        std::set<int> checked_old_ids;
        auto checked_anchor_label = [&](int i) {
            const auto id = size_t(i);
            auto prior = old_labels.at(id);
            if (checked_old_ids.insert(i).second) {
                auto image = affine_map.image(points[id].x,points[id].y).point;
                require(label(image) == prior, "anchor actual back map and recorded sign");
            }
            return prior;
        };
        std::ofstream output(argv[1]);
        require(bool(output),"open result");
        output << "{\"fixed_index\":" << fixed_index << ",\"target_id\":" << target_id
               << ",\"generator_id\":" << generator_id << ",\"base_size\":" << base_size
               << ",\"fixed_trace\":";
        cb_emit_point(output,fixed_trace);
        output << ",\"reference\":[";
        for (size_t i=0;i<km.fibers[0].support.size();++i) {
            if (i) output << ',';
            output << km.fibers[0].support[i];
        }
        output << "],\"arms\":[";
        std::vector<int> bank;
        std::set<int> bank_x;
        for (size_t i=0; bank.size()<24 && i<km.points.size(); ++i) {
            size_t id=(i*1531+187)%km.points.size();
            if (bank_x.insert(km.points[id].x).second) bank.push_back(int(id));
        }
        require(bank.size()==24, "shared-anchor bank");
        for (int arm=0; arm<2; ++arm) {
            if (arm) output << ',';
            output << "{\"name\":\"" << (arm==0 ? "shared-anchor-grid" : "spread-anchor")
                   << "\",\"candidates\":[";
            std::set<std::string> seen;
            for (int j=0;j<512;++j) {
                if (j) output << ',';
                std::array<int,3> ids;
                if (arm==0) {
                    ids={bank[size_t(j%8)],bank[size_t(8+(j/8)%8)],bank[size_t(16+j/64)]};
                } else {
                    ids={j,(j+1997)%9978,(j+3991)%9978};
                }
                output << "{\"i\":" << j << ",\"anchors\":[" << ids[0] << ','
                       << ids[1] << ',' << ids[2] << ']';
                auto reject = [&](const char* why) {
                    output << ",\"status\":\"" << why << "\"}";
                };
                std::array<Place,3> anchors{rational(points.at(size_t(ids[0]))),
                                           rational(points.at(size_t(ids[1]))),
                                           rational(points.at(size_t(ids[2])))};
                Conic conic;
                if (!fit_conic({fixed,anchors[0],anchors[1],anchors[2]},conic)) { reject("rank");continue; }
                if (conic_det(conic)==Z(0)) { reject("singular");continue; }
                if (!seen.insert(conic_text(conic)).second) { reject("duplicate");continue; }
                Parametrization param;
                Poly<Z> known, restriction;
                for (size_t slot=0;slot<ids.size();++slot) {
                    const auto& base = points[size_t(ids[slot])];
                    if (conic_dy(conic,base)==Z(0)) continue;
                    auto quad = quadratic_slopes(fixed,base);
                    if (quad.degree()!=2) continue;
                    auto m = Poly<Z>{conic.c[0],conic.c[1],conic.c[2]};
                    auto l = Poly<Z>{conic_dx(conic,base),conic_dy(conic,base)};
                    auto tangent = -conic_dx(conic,base)/conic_dy(conic,base);
                    auto expected = quad * Poly<Z>{-tangent,Z(1)};
                    bool valid = true;
                    for (size_t other=0;other<ids.size();++other) {
                        if (slot==other) continue;
                        const auto& anchor = points[size_t(ids[other])];
                        if (anchor.x==base.x) { valid=false;break; }
                        auto slope = (anchor.y-base.y)/(anchor.x-base.x);
                        expected=expected*Poly<Z>{-slope,Z(1)};
                    }
                    if (!valid) continue;
                    param = {int(slot),m,m.scale(base.x)-l,
                             m.scale(base.y)-l*variable,{}};
                    auto candidate = conic_restriction(km.terms,param);
                    if (candidate.degree()!=8) continue;
                    if (std::get<0>(xgcd(candidate,cb_diff(candidate)))!=one) continue;
                    if (std::get<0>(xgcd(candidate,m))!=one) continue;
                    require((candidate % expected).degree()<0, "retained fixed-place and anchor incidence");
                    restriction=std::move(candidate);
                    known=std::move(expected);
                    break;
                }
                if (known.degree()!=5) { reject("chart_or_nonsimple");continue; }

                const auto residual = restriction.exact(known);
                require(residual.degree()==3 && known*residual==restriction,
                        "complete conic section factor product");
                auto factors = factor_cubic(residual);
                std::vector<Place> section{fixed,anchors[0],anchors[1],anchors[2]};
                std::vector<EC> residual_traces;
                for (const auto& factor : factors) {
                    Place place{factor,reduce_ratio(param.x_numerator,param.denominator,factor),
                                      reduce_ratio(param.y_numerator,param.denominator,factor)};
                    auto conic_value = (place.x*place.x).scale(conic.c[0]) +
                        (place.x*place.y).scale(conic.c[1]) + (place.y*place.y).scale(conic.c[2]) +
                        place.x.scale(conic.c[3]) + place.y.scale(conic.c[4]) + one.scale(conic.c[5]);
                    require((conic_value % factor).degree()<0, "residual conic incidence");
                    residual_traces.push_back(trace_place(map,place,order));
                    section.push_back(std::move(place));
                }
                require(km_section(km,section), "actual KM zero check");
                SparseRow row;
                auto add = [&](std::pair<int,int> at,int n) {
                    if (at.first>=0) row[at.first]+=n*at.second;
                };
                add(label(fixed_trace),1);
                for (int id:ids) add(checked_anchor_label(id),1);
                for (int ref:km.fibers[0].support) add(checked_anchor_label(ref),-2);
                std::vector<std::pair<int,int>> labels;
                for (const auto& trace:residual_traces) {
                    labels.push_back(label(trace));
                    add(labels.back(),1);
                }
                row_clean(row,order);
                EC sum;
                for (const auto& [id,n]:row) sum=sum.add(cb_scaled(columns[size_t(id)],n));
                require(sum.zero, "transported P192 conic relation");
                output << ",\"status\":\"admitted\",\"conic\":";
                cb_emit_poly(output,Poly<Z>(std::vector<Z>(conic.c.begin(),conic.c.end())));
                output << ",\"chart\":" << param.base_slot << ",\"restriction\":";
                cb_emit_poly(output,restriction);
                output << ",\"fixed_factors\":";
                cb_emit_poly(output,known);
                output << ",\"residuals\":[";
                for (size_t i=0;i<factors.size();++i) {
                    if (i) output << ',';
                    output << "{\"factor\":";
                    cb_emit_poly(output,factors[i]);
                    output << ",\"id\":" << labels[i].first << ",\"sign\":" << labels[i].second
                           << ",\"trace\":";
                    cb_emit_point(output,residual_traces[i]);
                    output << '}';
                }
                output << "],\"row\":";
                emit_sparse(output,row);
                output << '}';
                if (j%64==0) std::cerr << "arm=" << arm << " completed through candidate " << j << '\n';
            }
            output << "]}";
            output.flush();
        }
        output << "],\"columns\":[";
        for (size_t i=0;i<columns.size();++i) {
            if (i) output << ',';
            cb_emit_point(output,columns[i]);
        }
        output << "],\"unique_anchors_and_refs_replayed\":" << checked_old_ids.size() << "}\n";
        require(bool(output), "write result");
        return 0;
    } catch (const std::exception& error) {
        std::cerr << "REJECT " << error.what() << '\n';
        return 1;
    }
}
