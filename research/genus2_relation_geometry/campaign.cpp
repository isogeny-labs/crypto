// Compile as one translation unit to reuse the original field checks.
#pragma GCC diagnostic push
#pragma GCC diagnostic ignored "-Wreturn-type"
#define main previous_replay
#include "fibers.cpp"
#undef main
#pragma GCC diagnostic pop
#include <map>
#include <set>
#include <utility>

using I = long long;
int P;
int red(I x) { return (x%P+P)%P; }
int val(Poly f,int x) {
    int y=0;
    for(auto i=f.rbegin();i!=f.rend();++i) y=red(y*x+*i);
    return y;
}
Poly divrem(Poly& f,const Poly& u) {
    assert(u.back()==1);
    Poly q;
    while(f.size()>=u.size()) {
        int c=f.back();
        q.push_back(c);
        for(size_t i=0;i<u.size();i++)
            f[f.size()-u.size()+i]=red(f[f.size()-u.size()+i]-c*u[i]);
        f.pop_back();
    }
    trim(f);
    reverse(q.begin(),q.end());
    return q;
}
Poly minus_square(Poly f,const Poly& h) {
    for(size_t i=0;i<h.size();i++)
        for(size_t j=0;j<h.size();j++) f[i+j]=red(f[i+j]-h[i]*h[j]);
    return f;
}
I choose(I n,int k) {
    I r=1;
    for(int i=1;i<=k;i++) r=r*(n+1-i)/i;
    return r;
}
#include <cmath>
#include <fstream>
ofstream profiles;
int inverse(int a) {
    for(int b=1;b<P;b++) if(red(a*b)==1) return b;
    abort();
}
int chi(int x) {
    x=red(x);
    if(!x) return 0;
    int y=1;
    for(int i=1;i<=(P-1)/2;i++) y=red(y*x);
    return y==1?1:-1;
}
Poly derivative(const Poly& f) {
    Poly g;
    for(size_t i=1;i<f.size();i++) g.push_back(red(i*f[i]));
    trim(g);
    return g;
}
int common_degree(Poly f,Poly g) {
    while(!g.empty()) {
        int m=inverse(g.back());
        for(int& x:g) x=red(x*m);
        divrem(f,g);
        swap(f,g);
    }
    return int(f.size())-1;
}
int discriminant(Poly q) {
    q.resize(4);
    I a=q[3],b=q[2],c=q[1],d=q[0];
    return red(b*b*c*c-4*a*c*c*c-4*b*b*b*d-27*a*a*d*d+18*a*b*c*d);
}
// Newton interpolation on 0,...,8. All other evaluations are controls.
Poly interpolate(const vector<int>& values) {
    Poly f(9),basis{1};
    for(int i=0;i<=8;i++) {
        int m=red((values[i]-val(f,i))*inverse(val(basis,i)));
        for(int j=0;j<=i;j++) f[j]=red(f[j]+m*basis[j]);
        basis.push_back(0);
        for(int j=i+1;j>=0;j--) basis[j]=red((j?basis[j-1]:0)-i*basis[j]);
    }
    trim(f);
    return f;
}
// Independent extension count. Encode x+y sqrt(nonresidue) by x+p*y.
int nr;
struct F {
    int x,y;
    F(int a=0):x(a%P),y(a/P) {}
    F(int a,int b):x(red(a)),y(red(b)) {}
    F operator+(F b) const { return F(x+b.x,y+b.y); }
    F operator*(F b) const { return F(x*b.x+nr*y*b.y,x*b.y+y*b.x); }
    bool zero() const {return !x && !y;}
};
F eval2(const Poly& f,F x) {
    F r;
    for(auto i=f.rbegin();i!=f.rend();i++) r=r*x+F(*i);
    return r;
}
int character(F z) { return chi(z.x*z.x-nr*z.y*z.y); }
// All q_i(t) are quadratic at most. Visit conjugate parameter pairs once.
array<int,3> extension(const vector<Poly>& forms,const Poly& f,int n2,int t) {
    nr=2;
    while(chi(nr)==1) nr++;
    Poly g=derivative(f);
    int B=0,R=0,total=0,k=0;
    for(int j=0;j<=P*P;j++) {
        if(j/P>P/2 && j!=P*P) continue;
        bool inf=j==P*P;
        F z(inf?0:j);
        int mult=z.y?2:1;
        F c[4];
        for(int l=0;l<4;l++) {
            auto at=[&](int i){return int(forms[i].size())>l?forms[i][l]:0;};
            int quad=red((at(2)-2*at(1)+at(0))*inverse(2));
            int lin=red(at(1)-at(0)-quad);
            c[l]=inf?F(at(P)):F(at(0))+z*(F(lin)+z*F(quad));
        }
        int r=c[3].zero();
        for(int x=0;x<P*P;x++) {
            F a(x);
            r+=(((c[3]*a+c[2])*a+c[1])*a+c[0]).zero();
        }
        total+=mult*r;
        F disc=inf?F(f.size()==9?f[8]:0):eval2(f,z);
        if(!disc.zero()) {
            int s=character(disc);
            assert((r==1 && s==-1) || ((r==0 || r==3) && s==1));
            B-=mult*s;
            if(r==3) {R+=6*mult; k+=mult;}
        } else if(inf?f.size()==7:eval2(g,z).zero()) {
            assert(r==1);
            R+=2*mult;
            B-=mult;
        } else {
            assert(r==2);
            R+=3*mult;
        }
    }
    assert(total==n2 && R==P*P+1-2*(P*P+1-n2)-B);
    if(t==4) assert(B==-(P*P+1));
    return {k,B,R};
}
struct Profile {
    vector<int> delta, roots;
    vector<Poly> forms;
    void add(const Poly& q) {
        forms.push_back(q);
        int r=q.size()<4;
        for(int x=0;x<P;x++) r+=val(q,x)==0;
        roots.push_back(r);
        delta.push_back(discriminant(q));
    }
    array<int,5> check(int n) {
        Poly f=interpolate(delta),g=derivative(f),h=derivative(g);
        assert(f.size()>=7 && f.size()<=9 && red(delta[P])==(f.size()==9?f[8]:0));
        int t=common_degree(f,g)+(f.size()==7);
        assert(t>=0 && t<=4);
        int k=0,d=0,tr=0,B=0;
        for(int i=0;i<=P;i++) {
            bool inf=i==P;
            int z=inf?delta[i]:val(f,i);
            assert(z==delta[i]);
            if(z) {
                int s=chi(z);
                assert((roots[i]==1 && s==-1) || ((roots[i]==0 || roots[i]==3) && s==1));
                B-=s;
                k+=roots[i]==3;
            } else if(inf?f.size()==7:!val(g,i)) {
                assert(roots[i]==1);
                int c=inf?f[6]:red(val(h,i)*inverse(2));
                assert(chi(c)==chi(-3));
                B-=chi(c);
                tr++;
            } else {
                assert(roots[i]==2);
                d++;
            }
        }
        int total=0;
        for(int r:roots) total+=r;
        assert(total==n && tr<=t && d<=8-2*t);
        int R=6*k+3*d+(1+chi(-3))*tr;
        assert(R==P+1-2*(P+1-n)-B);
        if(t<4) {
            assert(B*B<=4*(3-t)*(3-t)*P);
            assert((R-P-1)*(R-P-1)<=4*(7-t)*(7-t)*P);
        } else assert(abs(B)==P+1);
        return {t,k,d,tr,B};
    }
};
using Hist=map<int,int>;
#include <tuple>
// Degree four: index D by the residual effective divisor 3K-D.
// Key = infinity sign (0 if absent), monic u, then v mod u.
using Key=tuple<int,Poly,Poly>;
using Point=pair<int,int>;
ofstream strata;
Poly times_linear(const Poly& f,int x) {
    Poly r(f.size()+1);
    for(size_t i=0;i<f.size();i++) {
        r[i]=red(r[i]-x*f[i]);
        r[i+1]=f[i];
    }
    return r;
}
// Interpolation at distinct projective coordinates, infinity last.
pair<Poly,Poly> graph(const vector<Point>& pts) {
    Poly h(4),u{1};
    for(auto [x,y]:pts) {
        int m=x==P?y:red((y-val(h,x))*inverse(val(u,x)));
        for(size_t j=0;j<u.size();j++) h[j]=red(h[j]+m*u[j]);
        if(x!=P) u=times_linear(u,x);
    }
    return {u,h};
}
Key residual(vector<Point> pts,const Poly& f) {
    for(int i=1;i<4;i++) if(pts[i].first==pts[i-1].first) {
        pts.erase(pts.begin()+i-1,pts.begin()+i+1);
        if(pts[0].first==pts[1].first) return {0,{},{}};
        for(auto& point:pts) point.second=red(-point.second);
        // A finite linear interpolant suffices. Keep infinity separately.
        int sign=pts.back().first==P?pts.back().second:0;
        if(sign) pts.pop_back();
        auto [u,h]=graph(pts);
        divrem(h,u);
        return {sign,u,h};
    }
    auto [u,h]=graph(pts);
    Poly diff=minus_square(f,h);
    Poly q=divrem(diff,u);
    trim(q);
    assert(diff.empty() && !q.empty() && q.size()<=3);
    int sign=q.size()<3?h[3]:0;
    int scale=inverse(q.back());
    for(int& x:q) x=red(x*scale);
    divrem(h,q);
    return {sign,q,h};
}
void strata_test(int a,const Poly& f,int n,int J,int w,I orbits,I support,I four) {
    vector<Point> pts;
    for(int x=0;x<=P;x++) for(int y=0;y<P;y++)
        if(!red(y*y-(x==P?1:val(f,x)))) pts.emplace_back(x,y);
    assert(int(pts.size())==n);
    map<Key,int> fibers;
    set<array<int,6>> signs;
    map<pair<int,int>,int> theta;
    for(int i=0;i<n;i++) for(int j=0;j<n;j++) {
        pair<int,int> key=minmax(i,j);
        if(pts[i].first==pts[j].first && red(pts[i].second+pts[j].second)==0)
            theta[{-1,-1}]++;
        else theta[key]++;
    }
    int single=0,two=0;
    for(auto entry:theta) {
        int r=entry.second;
        if(r==1) single++;
        else if(r==2) two++;
        else assert(r==n);
    }
    assert(single==n-w && single+two+1==support);
    for(int i=0;i<n;i++) for(int j=0;j<i;j++) for(int k=0;k<j;k++) {
        auto [x,y]=pts[k];
        auto [s,t]=pts[j];
        auto [u,v]=pts[i];
        if(x!=s && s!=u) {
            array<int,6> pos{x,s,u,y,t,v},neg{x,s,u,red(-y),red(-t),red(-v)};
            signs.insert(min(pos,neg));
        }
        for(int l=0;l<k;l++) fibers[residual({pts[l],pts[k],pts[j],pts[i]},f)]++;
    }
    assert(I(signs.size())==orbits);
    assert(fibers.at(Key{0,{},{}})==four);
    Hist h;
    if(J>int(fibers.size())) h[0]=J-int(fibers.size());
    assert(J>=int(fibers.size()));
    I total=0;
    for(auto& item:fibers) {
        h[item.second]++;
        total+=item.second;
    }
    assert(total==choose(n,4));
    assert(h.rbegin()->first==four && h.rbegin()->second==1);
    strata<<P<<" "<<a<<" "<<single<<" "<<two<<" "<<signs.size()<<" "<<four;
    for(auto [k,m]:h) strata<<" "<<k<<":"<<m;
    strata<<"\n";
}
void histogram(const Hist& h) {
    for(auto [k,v]:h) cout<<" "<<k<<":"<<v;
    cout<<"\n";
}

// Index |O+E| by the finite part u of E and y=v modulo u.
// Missing degree is multiplicity at O. Exclude the canonical class
// and E containing the opposite infinity, handled as fixed pencils.
ofstream exceptional;
void census(int a,int b) {
    int n=count_points(P,a,b,false), n2=count_points(P,a,b,true);
    int J=(n*n+n2)/2-P;
    Poly f{1,a,b,0,0,0,1};
    int w=0;
    for(int x=0;x<P;x++) w+=val(f,x)==0;
    int pairs=(n-w)/2;
    Hist fixed,free;
    map<array<int,5>,int> profile;
    fixed[pairs]+=w;
    fixed[pairs-1]+=n-w;
    if(!w) fixed.erase(pairs);
    int classes=0;
    for(int d=0;d<=2;d++) {
        int bound=d==2?P*P:d==1?P:1;
        for(int i=0;i<bound;i++) {
            Poly u(d+1);
            u[d]=1;
            if(d) u[0]=i%P;
            if(d==2) u[1]=i/P;
            Poly rem=f;
            divrem(rem,u);
            for(int j=0;j<bound;j++) {
                Poly v(d);
                if(d) v[0]=j%P;
                if(d==2) v[1]=j/P;
                Poly sq=minus_square(Poly(4),v);
                divrem(sq,u);
                sq.resize(2);
                rem.resize(2);
                if(red(rem[0]+sq[0]) || red(rem[1]+sq[1])) continue;
                classes++;
                // Special member O+E. All others are residual to
                // bar(O)+bar(E) in the graph of a binary cubic.
                Profile row;
                Poly high{0,0,0,P-1};
                divrem(high,u);
                high.resize(4);
                high[3]=P-1;
                for(int t=0;t<P;t++) {
                    Poly h{0,0,0,P-1};
                    for(int l=0;l<=d;l++)
                        h[l]=red(t*u[l]-(l<d?v[l]+high[l]:0));
                    Poly diff=minus_square(f,h);
                    Poly q=divrem(diff,u);
                    assert(diff.empty());
                    trim(q);
                    assert(!q.empty() && q.size()<=4);
                    row.add(q);
                }
                row.add(u);
                auto stats=row.check(n);
                auto ext=extension(row.forms,interpolate(row.delta),n2,stats[0]);
                if(stats[0]>=3 || !stats[1]) {
                    exceptional<<P<<" "<<a<<" "<<d<<" "<<i<<" "<<j;
                    for(int z:stats) exceptional<<" "<<z;
                    for(int z:ext) exceptional<<" "<<z;
                    exceptional<<"\n";
                }
                profile[stats]++;
                free[stats[1]]++;
            }
        }
    }
    assert(classes+n==J);
    for(auto [key,m]:profile) {
        profiles<<P<<" "<<a;
        for(int x:key) profiles<<" "<<x;
        profiles<<" "<<m<<"\n";
    }
    I sum=0;
    for(auto h:{fixed,free}) for(auto [k,c]:h) sum+=k*c;
    assert(sum==choose(n,3));
    // Count distinct x-triples with all signed points rational.
    // For each triple with j branch coordinates there are
    // 2^(3-j) signed triples and half as many global sign orbits (unless j=3).
    I signed_count=0,orbits=0;
    for(int j=0;j<=3;j++) {
        I m=choose(w,j)*choose(pairs,3-j);
        signed_count+=m*(1<<(3-j));
        orbits+=m*(1<<max(0,2-j));
    }
    assert(signed_count+pairs*(n-2)==sum);
    // Degree-two sums: K has pairs+w rational unordered presentations.
    // Count distinct supports and collisions for the remaining classes.
    I two=choose(n+1,2), support=two-(pairs+w)+1;
    I closed=(n2-n)/2;
    assert(support+closed-(P+1-pairs-w)==J);
    // A reduced divisor in |2K| uses two different unbranched rational
    // split fibers if all four points are rational.
    I four=0;
    for(int x=0;x<=P;x++) for(int z=x+1;z<=P;z++) {
        int m=0,l=0;
        for(int y=0;y<P;y++) {
            m+=red(y*y-(x==P?1:val(f,x)))==0;
            l+=red(y*y-(z==P?1:val(f,z)))==0;
        }
        four+=(m==2 && l==2);
    }
    assert(four==choose(pairs,2));
    strata_test(a,f,n,J,w,orbits,support,four);
    cout<<P<<" "<<a<<" "<<n<<" "<<J<<" "<<w<<" "<<sum<<" "<<orbits<<" "
        <<support<<" "<<choose(n,4)<<" "<<four<<" fixed";
    for(auto [k,v]:fixed) cout<<" "<<k<<":"<<v;
    cout<<" free";
    histogram(free);
}
// Large-field continuation: one fixed degree-three map per curve.
void sample(int a,int b,int n,int n2,int A,int B) {
    Profile row;
    for(int t=0;t<P;t++) {
        Poly q{red(t*t-1),red(-a),red(-b),red(2*t)};
        trim(q);
        row.add(q);
    }
    row.add(Poly{1});
    auto stats=row.check(n);
    cout<<P<<" "<<a<<" "<<b<<" "<<n<<" "<<n2<<" "<<A<<" "<<B;
    for(int x:stats) cout<<" "<<x;
    cout<<"\n";
}
void ladder() {
    for(int p:{43,127,251,509}) {
        P=p;
        for(int b:{1,2}) {
            if(!smooth(p,0,b)) continue;
            bool done=false;
            for(int a=0;a<p;a++) {
                if(!smooth(p,a,b)) continue;
                int n=count_points(p,a,b,false), n2=count_points(p,a,b,true);
                int A=p+1-n,B=(A*A+n2-p*p-1)/2;
                if(a && !absolute(p,A,B)) continue;
                sample(a,b,n,n2,A,B);
                if(a) {done=true; break;}
            }
            assert(done);
        }
    }
}
int main(int argc,char**) {
    if(argc>1) {ladder(); return 0;}
    strata.open("strata.txt");
    profiles.open("profiles.txt");
    exceptional.open("exceptional.txt");
    assert(strata && profiles && exceptional);
    for(auto [p,a]:vector<pair<int,int>>{{11,3},{13,2},{17,4},{19,1},{23,1},{29,1}}) {
        P=p;
        census(0,1);
        census(a,1);
    }
}
