#pragma once
// Sparse source-span certificates for the two fixed graph panels.
// Based on research/macaulay_provenance_20261115/{produce,verify}.cpp.
// Packed exponent bytes, highest byte first under lex. No external inputs.
#include <gmpxx.h>
#include <openssl/ec.h>
#include <openssl/obj_mac.h>
#include <algorithm>
#include <array>
#include <cstdint>
#include <iostream>
#include <map>
#include <memory>
#include <set>
#include <stdexcept>
#include <string>
#include <vector>

namespace graph {
using Z=mpz_class;
using M=std::uint64_t;
using List=std::vector<struct Poly>;
inline Z p;
inline void check(bool ok,const char* s) {
    if (!ok) throw std::runtime_error(s);
}
inline Z mod(Z z) {
    mpz_mod(z.get_mpz_t(),z.get_mpz_t(),p.get_mpz_t());
    return z;
}
inline Z inv(const Z& z) {
    Z r;
    check(mpz_invert(r.get_mpz_t(),z.get_mpz_t(),p.get_mpz_t()),"zero inverse");
    return r;
}
inline unsigned deg(M m) {
    unsigned n=0;
    for (;m;m>>=8) n+=m&255;
    return n;
}
inline M join(M a,M b) {
    M c=0;
    for (int i=0;i<6;++i) {
        const M mask=M(255)<<(8*i);
        c|=std::max(a&mask,b&mask);
    }
    return c;
}
inline M product(M a,M b) {
    check(deg(a)+deg(b)<256,"packed exponent limit");
    return a+b;
}

struct Poly {
    std::map<M,Z,std::greater<M>> t;
    Poly()=default;
    Poly(int c):Poly(Z(c)) {}
    Poly(const Z& c) { add(0,c); }
    bool empty() const { return t.empty(); }
    M lm() const { return t.begin()->first; }
    const Z& lc() const { return t.begin()->second; }
    unsigned degree() const {
        unsigned d=0;
        for (auto& [m,c]:t) d=std::max(d,deg(m));
        return d;
    }
    void add(M m,const Z& c) {
        auto& z=t[m];
        z+=c;
        mpz_mod(z.get_mpz_t(),z.get_mpz_t(),p.get_mpz_t());
        if (z==0) t.erase(m);
    }
    void axpy(const Poly& f,const Z& k,M shift=0) {
        for (const auto& [m,c]:f.t) add(product(m,shift),k*c);
    }
    void normalize() {
        if (lc()==1) return;
        Z a=inv(lc());
        for (auto& [m,c]:t) c=mod(c*a);
    }
};
inline Poly operator+(Poly a,const Poly& b) { a.axpy(b,1); return a; }
inline Poly operator-(Poly a,const Poly& b) { a.axpy(b,-1); return a; }
inline Poly operator*(const Poly& a,const Poly& b) {
    Poly out;
    for (const auto& [m,c]:a.t) out.axpy(b,c,m);
    return out;
}
inline Poly var(int i) {
    check(i>=0 && i<6,"variable");
    Poly f; f.add(M(1)<<(8*i),1); return f;
}

// Division by monic polynomials. This is separate from matrix elimination.
inline Poly normal(Poly f,const List& basis) {
    Poly r;
    unsigned steps=0;
    while (!f.empty()) {
        check(++steps<=100000,"division cap");
        M m=f.lm();
        Z c=f.lc();
        bool reduced=false;
        for (const auto& g:basis) if (join(g.lm(),m)==m) {
            f.axpy(g,-c,m-g.lm());
            reduced=true;
            break;
        }
        if (!reduced) { r.add(m,c); f.t.erase(m); }
    }
    return r;
}
inline bool complete(const List& basis,const List& source) {
    for (const auto& f:source) if (!normal(f,basis).empty()) return false;
    for (size_t i=0;i<basis.size();++i) for (size_t j=0;j<i;++j) {
        const auto &a=basis[i], &b=basis[j];
        const M both=join(a.lm(),b.lm());
        Poly s;
        s.axpy(a,1,both-a.lm());
        s.axpy(b,-1,both-b.lm());
        if (!normal(s,basis).empty()) return false;
    }
    return true;
}
inline List reduced(const List& basis) {
    List out;
    for (const auto& g:basis) {
        Poly tail=g;
        tail.t.erase(g.lm());
        Poly h=normal(tail,basis);
        h.add(g.lm(),1);
        out.push_back(std::move(h));
    }
    return out;
}

struct Stats {
    uint64_t rows=0, raw_terms=0, rank=0, cancellations=0, updates=0, stored=0;
};
struct Result {
    Stats cost;
    unsigned sd=0, previous_rank=0, basis_degree=0;
    M missing=0;
    List basis;
};
inline uint64_t choose(unsigned n,unsigned k) {
    uint64_t a=1;
    for (unsigned i=1;i<=k;++i) a=a*(n-i+1)/i;
    return a;
}

struct Pivot { Poly row; unsigned born; };
struct Matrix {
    const List& F;
    unsigned vars;
    std::map<M,Pivot> pivots;
    Stats cost;
    Matrix(const List& f,unsigned n):F(f),vars(n) {}

    template<class Callback>
    void multiples(unsigned d,Callback emit) const {
        for (auto& f:F) if (f.degree()<=d) {
            auto visit=[&](auto&& self,unsigned i,unsigned left,M m)->void {
                if (i==0) { emit(f,m+left); return; }
                for (unsigned j=0;j<=left;++j) self(self,i-1,left-j,m+(M(j)<<(8*i)));
            };
            visit(visit,vars-1,d-f.degree(),0);
        }
    }
    void insert(const Poly& f,M m,unsigned d) {
        Poly row;
        row.axpy(f,1,m);
        ++cost.rows;
        cost.raw_terms+=row.t.size();
        // Check the triangular source identity independently, back to front.
        std::vector<std::pair<const Poly*,Z>> trace;
        while (!row.empty()) {
            auto it=pivots.find(row.lm());
            if (it==pivots.end()) break;
            const Poly& pivot=it->second.row;
            trace.emplace_back(&pivot,row.lc());
            ++cost.cancellations;
            cost.updates+=pivot.t.size();
            row.axpy(pivot,-trace.back().second);
        }
        Poly recovery=row;
        for (auto i=trace.rbegin();i!=trace.rend();++i) recovery.axpy(*i->first,i->second);
        recovery.axpy(f,-1,m);
        check(recovery.empty(),"source identity");
        if (row.empty()) return;
        const M lead=row.lm();
        const Z scale=row.lc();
        const Poly before=row;
        row.normalize();
        check(row.lc()==1 && (Poly(scale)*row).t==before.t,"normalization");
        cost.stored+=row.t.size();
        ++cost.rank;
        pivots.emplace(lead,Pivot{std::move(row),d});
    }
    List minimal() const {
        List b;
        // Every proper divisor is earlier in this ascending map.
        for (const auto& [m,q]:pivots) {
            bool redundant=false;
            for (const auto& g:b) if (join(m,g.lm())==m) { redundant=true; break; }
            if (!redundant) b.push_back(q.row);
        }
        return b;
    }
    void obstruction(unsigned d,M missing) const {
        // L(missing)=1 and L vanishes on all smaller columns. Solve pivots
        // in ascending order so L annihilates the entire degree-(d-1) span.
        std::map<M,Z> L{{missing,1}};
        auto dot=[&](const Poly& f,M shift) {
            Z sum=0;
            for (const auto& [m,c]:f.t) {
                auto z=L.find(product(m,shift));
                if (z!=L.end()) sum+=z->second*c;
            }
            return mod(sum);
        };
        for (const auto& [m,q]:pivots) if (q.born<d) {
            check(m!=missing,"prior pivot");
            Z z=dot(q.row,0);
            if (z!=0) { check(m>missing,"functional support"); L[m]=p-z; }
        }
        for (unsigned j=0;j<d;++j) multiples(j,[&](const Poly& f,M m){
            check(dot(f,m)==0,"lower-bound annihilator");
        });
    }
    Result solve() {
        std::array<Stats,13> levels{};
        unsigned start=0;
        for (auto& f:F) start=std::max(start,f.degree());
        for (unsigned d=1;d<=12;++d) {
            uint64_t want=0;
            for (auto& f:F) if (f.degree()<=d) want+=choose(d-f.degree()+vars,vars);
            if (want>100000) break;
            multiples(d,[&](const Poly& f,M m){insert(f,m,d);});
            check(cost.rows==want,"source count");
            levels[d]=cost;
            if (d<start) continue;
            List b=minimal();
            if (!complete(b,F)) continue;
            Result out;
            for (const auto& g:b) {
                const unsigned at=pivots.at(g.lm()).born;
                if (at>out.sd) { out.sd=at; out.missing=g.lm(); }
            }
            check(out.sd>0,"empty basis");
            out.cost=levels[out.sd];
            out.previous_rank=levels[out.sd-1].rank;
            obstruction(out.sd,out.missing);
            out.basis=reduced(b);
            check(complete(out.basis,F),"reduced basis");
            for (const auto& g:out.basis) out.basis_degree=std::max(out.basis_degree,g.degree());
            return out;
        }
        Result unknown; unknown.cost=cost; return unknown;
    }
};

using Num=std::unique_ptr<BIGNUM,decltype(&BN_free)>;
using Point=std::unique_ptr<EC_POINT,decltype(&EC_POINT_free)>;
inline Z integer(const BIGNUM* n) {
    unsigned char buf[66];
    check(BN_bn2binpad(n,buf,66)==66,"encoding");
    Z out;
    mpz_import(out.get_mpz_t(),66,1,1,1,0,buf);
    return out;
}
struct Curve {
    const char* name;
    std::unique_ptr<EC_GROUP,decltype(&EC_GROUP_free)> e;
    Z a,b;
    Curve(int nid,const char* label):name(label),e(EC_GROUP_new_by_curve_name(nid),EC_GROUP_free) {
        Num h(BN_new(),BN_free),j(BN_new(),BN_free),k(BN_new(),BN_free);
        check(e && h && j && k && EC_GROUP_get_curve(e.get(),h.get(),j.get(),k.get(),nullptr),"curve");
        p=integer(h.get()); a=integer(j.get()); b=integer(k.get());
    }
};
template<class Fn> void panel(Fn fn) {
    fn(Curve(NID_secp224r1,"P-224"));
    fn(Curve(NID_X9_62_prime256v1,"P-256"));
    fn(Curve(NID_secp384r1,"P-384"));
    fn(Curve(NID_secp521r1,"P-521"));
    fn(Curve(NID_secp256k1,"secp256k1"));
}
inline const char* forms[]={"homogeneous","jacobian","triangular","inline","slope"};
// Variables are in increasing lex priority.
struct Chart {
    unsigned n;
    Poly x,y,u,v,w,m;
    Chart(bool slope,bool section,bool output):n(5+slope-section),x(var(0)) {
        if (output) {
            check(!section,"section order");
            w=var(1); y=var(2); u=var(n-2); v=var(n-1);
            if (slope) m=var(3);
        } else {
            if (!section) y=var(1);
            u=var(2-section); v=var(3-section); w=var(4-section);
            if (slope) m=var(5-section);
        }
    }
    List equations(const Curve& c,int form,bool dbl=true,Poly r={},Poly s={}) const {
        Poly N=dbl ? 3*x*x+Poly(c.a) : s-y;
        Poly D=dbl ? 2*y : r-x;
        Poly L=dbl ? 2*x : x+r;
        Poly U=(u+L)*D*D-N*N;
        Poly T=(v+y)*D-N*(x-u);
        Poly V=D*D*T-N*U;
        List F{x*x*x+Poly(c.a)*x+Poly(c.b)-y*y,w*D-1};
        switch(form) {
            case 0: F.insert(F.end(),{D*U,V}); break;
            case 1: F.insert(F.end(),{U,V}); break;
            case 2: F.insert(F.end(),{U,T}); break;
            case 3: F.insert(F.end(),{u+L-w*N*w*N,v+y-w*N*(x-u)}); break;
            case 4: F.insert(F.end(),{m*D-N,u+L-m*m,v+y-m*(x-u)}); break;
            default: throw std::runtime_error("form");
        }
        return F;
    }
};
inline void header() {
    std::cout<<"curve,case,operation,order,form,source,vars,input_degree,sd,gb_degree,basis_size,prior_rank,rank,rows,columns,raw_terms,subtractions,updates,pivot_terms,witness_hex\n";
}
inline void record(const Curve& c,int id,const char* op,const char* order,int form,
                   int rev,const Chart& chart,const List& F,const Result& r) {
    unsigned top=0;
    for (const auto& f:F) top=std::max(top,f.degree());
    const auto& t=r.cost;
    std::cout<<c.name<<','<<id<<','<<op<<','<<order<<','<<forms[form]<<','
             <<(rev?"reverse":"forward")<<','<<chart.n<<','<<top<<',';
    if (r.sd) std::cout<<r.sd<<','<<r.basis_degree<<','<<r.basis.size()<<','
                       <<r.previous_rank<<','<<t.rank<<','<<t.rows<<','<<choose(chart.n+r.sd,chart.n);
    else std::cout<<"unknown,,,,,"<<t.rows<<",";
    std::cout<<','<<t.raw_terms<<','<<t.cancellations<<','<<t.updates<<','<<t.stored
             <<','<<std::hex<<r.missing<<std::dec<<std::endl;
}
inline void agree(const List& a,const List& b) {
    check(a.size()==b.size(),"basis cardinality");
    for (size_t i=0;i<a.size();++i) check(a[i].t==b[i].t,"basis mismatch");
}
} // namespace graph
