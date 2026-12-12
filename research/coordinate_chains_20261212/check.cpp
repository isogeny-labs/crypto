// Exact coefficient checks in F_p[x]. One field context is active at a time.
#include <openssl/ec.h>
#include <openssl/evp.h>
#include <openssl/obj_mac.h>
#include <flint/fmpz.h>
#include <flint/fmpz_mod.h>
#include <flint/fmpz_mod_poly.h>
#include <array>
#include <iostream>
#include <memory>
#include <stdexcept>
#include <string>
#include <utility>

void require(bool ok,const char *why) {
    if (!ok) throw std::runtime_error(why);
}
struct Integer {
    fmpz_t v;
    Integer() { fmpz_init(v); }
    Integer(const Integer&)=delete;
    ~Integer() { fmpz_clear(v); }
    void read(const BIGNUM *b) {
        char *s=BN_bn2hex(b);
        require(s && fmpz_set_str(v,s,16)==0,"parameter encoding");
        OPENSSL_free(s);
    }
};
fmpz_mod_ctx_t field;
struct Poly {
    fmpz_mod_poly_t v;
    Poly() { fmpz_mod_poly_init(v,field); }
    Poly(const Integer& z):Poly() { fmpz_mod_poly_set_fmpz(v,z.v,field); }
    Poly(int z):Poly() { Integer n; fmpz_set_si(n.v,z); fmpz_mod_poly_set_fmpz(v,n.v,field); }
    ~Poly() { fmpz_mod_poly_clear(v,field); }
    Poly(const Poly& z):Poly() { fmpz_mod_poly_set(v,z.v,field); }
    Poly(Poly&& z) noexcept:Poly() { fmpz_mod_poly_swap(v,z.v,field); }
    Poly& operator=(Poly z) { fmpz_mod_poly_swap(v,z.v,field); return *this; }
    long degree() const { return fmpz_mod_poly_degree(v,field); }
    int support() const {
        int n=0;
        for (long i=0;i<=degree();++i) n+=!fmpz_is_zero(v->coeffs+i);
        return n;
    }
    Poly derivative() const {
        Poly out;
        fmpz_mod_poly_derivative(out.v,v,field);
        return out;
    }
    bool operator==(const Poly& z) const { return fmpz_mod_poly_equal(v,z.v,field); }
    Poly operator()(const Integer& x) const {
        Integer r;
        fmpz_mod_poly_evaluate_fmpz(r.v,v,x.v,field);
        return Poly(r);
    }
};
Poly operator+(const Poly& x,const Poly& y) {
    Poly out;
    fmpz_mod_poly_add(out.v,x.v,y.v,field);
    return out;
}
Poly operator-(const Poly& x,const Poly& y) {
    Poly out;
    fmpz_mod_poly_sub(out.v,x.v,y.v,field);
    return out;
}
Poly operator*(const Poly& x,const Poly& y) {
    Poly out;
    fmpz_mod_poly_mul(out.v,x.v,y.v,field);
    return out;
}
Poly sq(const Poly& x) { return x*x; }

// Hash every coefficient, including zeros, as lowercase hexadecimal with LF.
std::string fingerprint(std::array<const Poly*,4> list) {
    std::unique_ptr<EVP_MD_CTX,decltype(&EVP_MD_CTX_free)> md(EVP_MD_CTX_new(),EVP_MD_CTX_free);
    require(md && EVP_DigestInit_ex(md.get(),EVP_sha256(),nullptr),"SHA init");
    for (auto *poly:list) {
        for (long i=0;i<=poly->degree();++i) {
            char *s=fmpz_get_str(nullptr,16,poly->v->coeffs+i);
            require(s && EVP_DigestUpdate(md.get(),s,std::char_traits<char>::length(s)),"SHA");
            flint_free(s);
            require(EVP_DigestUpdate(md.get(),"\n",1),"newline");
        }
        require(EVP_DigestUpdate(md.get(),"\n",1),"separator");
    }
    unsigned char hash[32];
    require(EVP_DigestFinal_ex(md.get(),hash,nullptr),"SHA final");
    const char* alphabet="0123456789abcdef";
    std::string out;
    for (auto c:hash) { out+=alphabet[c>>4]; out+=alphabet[c&15]; }
    return out;
}
// Sum per-equation supports across equal-width blocks of eight doublings.
// stdout carries coefficient fingerprints. stderr carries this separate CSV.
void blocks(const char *name,int k,int d,const std::array<int,4>& count,bool zero_a) {
    if (8%k!=0) return;
    for (int g:{0,1}) {
        const char *guard=g ? "explicit" : "implied";
        const int steps=8/k, eq=steps*(2+g);
        const int terms=steps*(count[0]+count[1]+count[2]+count[3]+g*(1+count[1]));
        std::cerr << name << ",reduced," << k << ',' << guard << ',' << eq+2
                  << ',' << eq << ',' << 3*d/2+1 << ',' << terms << '\n';
        if (k==1) {
            const int local=8*(3+g);
            std::cerr << name << ",slope,1," << guard << ',' << local+2
                      << ',' << local << ",2," << 8*((zero_a?9:10)+2*g) << '\n';
        }
    }
}
void verify(const EC_GROUP *e,const char *name,const Poly& a,const Poly& b) {
    using Num=std::unique_ptr<BIGNUM,decltype(&BN_free)>;
    Num xx(BN_new(),BN_free), yy(BN_new(),BN_free);
    const auto *g=EC_GROUP_get0_generator(e);
    std::unique_ptr<EC_POINT,decltype(&EC_POINT_free)> q(EC_POINT_dup(g,e),EC_POINT_free);
    require(q && xx && yy && EC_POINT_get_affine_coordinates(e,g,xx.get(),yy.get(),nullptr),"G");
    Integer gx,gy;
    gx.read(xx.get()); gy.read(yy.get());
    Poly x;
    fmpz_mod_poly_set_coeff_ui(x.v,1,1,field);
    const Poly f=x*x*x+a*x+b;
    Poly A=x, B=1, C, D;
    for (int k=1;k<=8;++k) {
        // Initially Y=y. Thereafter X=A, Y=C, Z=yD and B=Z^2.
        const Poly Y2=k==1 ? f : sq(C);
        const Poly M=3*sq(A)+a*sq(B);
        const Poly T=4*A*Y2;
        const Poly nextA=sq(M)-2*T;
        const Poly nextC=M*(T-nextA)-8*sq(Y2);
        const Poly nextD=k==1 ? Poly(2) : 2*C*D;
        const Poly nextB=f*sq(nextD);
        require(nextA==sq(sq(A)-a*sq(B))-8*b*A*sq(B)*B,"x numerator");
        require(nextB==4*B*(A*sq(A)+a*A*sq(B)+b*B*sq(B)),"x denominator");
        A=nextA; B=nextB; C=nextC; D=nextD;
        require(sq(C)==A*sq(A)+a*A*sq(B)+b*B*sq(B),"curve identity");
        require(A.derivative()*B-A*B.derivative()==(1<<k)*C*D,"differential");
        const Poly H=f*B*D; // normalized second coordinate is y C/H
        const std::array<int,4> count{A.support(),B.support(),C.support(),H.support()};
        const int d=1<<(2*k);
        require(A.degree()==d && B.degree()==d-1 && C.degree()==3*d/2 &&
                H.degree()==3*d/2 && D.degree()==d/2-2,"degree");
        require(EC_POINT_dbl(e,q.get(),q.get(),nullptr) &&
                EC_POINT_get_affine_coordinates(e,q.get(),xx.get(),yy.get(),nullptr),"double");
        Integer u,v;
        u.read(xx.get()); v.read(yy.get());
        require(B(gx).degree()==0 && H(gx).degree()==0,"pole");
        require(A(gx)==Poly(u)*B(gx) && Poly(gy)*C(gx)==Poly(v)*H(gx),"reference");
        blocks(name,k,d,count,a.degree()<0);
        std::cout << name << ',' << k;
        for (auto *poly:std::array<const Poly*,4>{&A,&B,&C,&H})
            std::cout << ',' << poly->degree() << ',' << poly->support();
        std::cout << ',' << D.degree() << ',' << fingerprint({&A,&B,&C,&H}) << std::endl;
    }
}
void check(int nid,const char *name) {
    std::unique_ptr<EC_GROUP,decltype(&EC_GROUP_free)> e(EC_GROUP_new_by_curve_name(nid),EC_GROUP_free);
    using Num=std::unique_ptr<BIGNUM,decltype(&BN_free)>;
    Num p(BN_new(),BN_free),a(BN_new(),BN_free),b(BN_new(),BN_free);
    require(e && p && a && b && EC_GROUP_get_curve(e.get(),p.get(),a.get(),b.get(),nullptr),"curve");
    Integer prime,alpha,beta;
    prime.read(p.get()); alpha.read(a.get()); beta.read(b.get());
    fmpz_mod_ctx_init(field,prime.v);
    verify(e.get(),name,Poly(alpha),Poly(beta));
    fmpz_mod_ctx_clear(field);
}
int main() {
    std::cerr << "curve,form,width,guard,variables,equations,max_degree,total_terms\n";
    std::cout << "curve,k,deg_A,n_A,deg_B,n_B,deg_C,n_C,deg_H,n_H,deg_D,sha256\n";
    check(NID_secp224r1,"P-224");
    check(NID_X9_62_prime256v1,"P-256");
    check(NID_secp384r1,"P-384");
    check(NID_secp521r1,"P-521");
    check(NID_secp256k1,"secp256k1");
    flint_cleanup();
}
