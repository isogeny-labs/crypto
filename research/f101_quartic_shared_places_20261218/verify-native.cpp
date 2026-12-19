#include "point_arithmetic.hpp"

static Poly<Z> poly(const Json& item) {
    std::vector<Z> coefficients;
    for (const auto& value : item.arr) {
        const auto integer = value.integer();
        require(0 <= integer && integer < 101, "coefficient range");
        coefficients.emplace_back(integer);
    }
    return Poly<Z>(coefficients);
}

static EC read_trace(const Json& item) {
    if (item.scalar == "null") return {};
    require(item.arr.size() == 2, "trace coordinate count");
    return {F(item.arr[0].integer()), F(item.arr[1].integer())};
}

static std::pair<size_t,size_t> anchor_indices(const std::string& label) {
    const auto pos = label.find('-');
    require(pos != std::string::npos, "pair label");
    size_t i = std::stoul(label.substr(0,pos));
    size_t j = std::stoul(label.substr(pos+1));
    require(i<j && j<32 && label==std::to_string(i)+"-"+std::to_string(j),"pair indices");
    return {i,j};
}

int main(int argc, char** argv) {
    try {
        require(argc == 3, "usage: verify-native ledger.json anchor_offset");
        prime=101;
        size_t offset=std::stoul(argv[2]);
        auto archive=read_json(argv[1]);
        const Poly<Z> t{Z(0),Z(1)};
        const Poly<Z> cubic{Z(1),Z(-3),Z(0),Z(1)};
        require(std::get<0>(xgcd(cubic,Poly<Z>{Z(-3),Z(0),Z(3)})).degree()==0,
                "squarefree Weierstrass cubic");
        std::vector<std::pair<int,int>> anchors;
        for(int x=1;x<101;++x) for(int w=0;w<101;++w) {
            if(Z(w*w*w*w-x*x*x+3*x-1)==Z(0)) anchors.emplace_back(x,w);
        }
        require(offset+32<=anchors.size(),"anchor range");
        std::set<std::string> conics;
        size_t total_places=0;
        for(const auto& entry:archive.at("ledger").arr) {
            const auto& coefficients=entry.at("conic").arr;
            require(coefficients.size()==6,"quadratic form width");
            auto first=std::find_if(coefficients.begin(),coefficients.end(),
                                    [](const Json& v) {return v.integer()!=0;});
            require(first!=coefficients.end() && first->integer()==1,"normalized quadratic form");
            std::vector<Z> q;
            std::string key;
            for(const auto& coefficient:coefficients) {
                const int n=coefficient.integer();
                require(0<=n&&n<101,"quadratic coefficient range");
                q.emplace_back(n);
                key+=":"+std::to_string(n);
            }
            require(conics.insert(key).second,"duplicate conic");
            auto a=q[0],b=q[1],c=q[2],d=q[3],e=q[4],f=q[5];
            auto determinant=Z(2)*a*(Z(4)*c*f-e*e)-
                b*(Z(2)*b*f-d*e)+d*(b*e-Z(2)*c*d);
            require(determinant!=Z(0),"singular conic");
            auto [i,j]=anchor_indices(entry.at("id").scalar);
            const std::vector<std::pair<int,int>> marked{{0,1},anchors[offset+i],anchors[offset+j]};
            const auto& places=entry.at("places").arr;
            const auto& traces=entry.at("traces").arr;
            require(places.size()==traces.size() && places.size()>=5,"places and traces");
            const Poly<Z> den{a,b,c};
            const Poly<Z> linear{b+d,Z(2)*c+e};
            const auto chart_x=-linear;
            const auto chart_w=den-t*linear;
            require(linear.degree()==1,"finite slope at base");
            auto chart_x2=chart_x*chart_x, den2=den*den, chart_w2=chart_w*chart_w;
            const auto restriction=chart_w2*chart_w2-chart_x2*chart_x*den+
                (chart_x*den2*den).scale(Z(3))-den2*den2;
            require(restriction.degree()==8,"full degree-eight restriction");
            auto product=Poly<Z>{restriction.at(8)};
            EC sum;
            std::map<int,int> row;
            std::set<std::string> place_keys;
            for(size_t k=0;k<places.size();++k) {
                const auto& place=places[k];
                modulus=poly(place.at("factor"));
                int n=modulus.degree();
                require(1<=n && n<=3 && modulus.at(n)==Z(1),"factor degree and monicity");
                if(n>1) {
                    require(std::get<0>(xgcd(modulus,powmod(t,prime,modulus)-t)).degree()==0,
                            "unexpected linear factor");
                }
                require(std::get<0>(xgcd(product,modulus)).degree()==0,"duplicate factor");
                product=product*modulus;
                const F x(poly(place.at("x"))), w(poly(place.at("w")));
                const F z(den);
                require(z!=F(0) && z*x==F(chart_x) && z*w==F(chart_w),"chart coordinates");
                const F y=w*w;
                require(y*y==x*x*x-F(3)*x+F(1),"quartic incidence");
                auto normal=F(a.x.get_si())*x*x+F(b.x.get_si())*x*w+F(c.x.get_si())*w*w+
                    F(d.x.get_si())*x+F(e.x.get_si())*w+F(f.x.get_si());
                require(normal==F(0),"conic incidence");
                if(k==0) require(n==2 && x*x+F(79)*x+F(46)==F(0) && w==x*x+F(3),"fixed place");
                if(k>=1 && k<=3) {
                    const auto [u,v]=marked[k-1];
                    require(n==1 && x==F(u) && w==F(v),"scheduled rational anchor");
                }
                const auto name=place.at("key").scalar;
                require(place_keys.insert(name).second,"duplicate actual place");
                auto canonical=Parser{name}.value();
                bool use_x=n==1 || x.a.degree()>0;
                require(canonical.arr.size()==3 && canonical.arr[0].scalar==(use_x?"x":"w"),
                        "canonical primitive coordinate");
                const F theta=use_x?x:w, other=use_x?w:x;
                const auto minimal=poly(canonical.arr.at(1)), expression=poly(canonical.arr.at(2));
                require(minimal.degree()==n && minimal.at(n)==Z(1) && expression.degree()<n,
                        "canonical coordinate degrees");
                auto evaluate=[&](const Poly<Z>& polynomial) {
                    F value;
                    for(auto it=polynomial.c.rbegin();it!=polynomial.c.rend();++it)
                        value=value*theta+F(it->x.get_si());
                    return value;
                };
                require(evaluate(minimal)==F(0) && evaluate(expression)==other,"canonical place coordinates");
                EC trace, image(x,y);
                for(int j=0;j<n;++j) {
                    trace=trace.add(image);
                    image=EC(image.x.power(prime),image.y.power(prime));
                }
                require(trace.zero||(trace.x.a.degree()<=0 && trace.y.a.degree()<=0),"rational trace");
                modulus=t;
                require(trace==read_trace(traces[k]),"recorded Frobenius trace");
                sum=sum.add(trace);
                if(!trace.zero) {
                    int u=trace.x.a.at(0).x.get_si(),v=trace.y.a.at(0).x.get_si();
                    row[u]+=v<=50?1:-1;
                }
                ++total_places;
            }
            require(product==restriction,"complete factor product");
            require(sum.zero,"transported conic sum");
            for(auto it=row.begin();it!=row.end();) {
                if(!it->second) it=row.erase(it); else ++it;
            }
            for(const auto& item:entry.at("row").arr) {
                int x=item.arr.at(0).integer(), sign=item.arr.at(1).integer();
                require(row.count(x)==1 && row.at(x)==sign,"signed elliptic column");
                row.erase(x);
            }
            require(row.empty(),"complete signed row");
        }
        require(conics.size()==size_t(archive.at("summary").at("admitted").integer()),"admitted count");
        std::cout<<"{\"conics\":"<<conics.size()<<",\"places\":"<<total_places<<"}\n";
    } catch(const std::exception& e) {
        std::cerr<<"FAIL "<<e.what()<<'\n';
        return 1;
    }
}
