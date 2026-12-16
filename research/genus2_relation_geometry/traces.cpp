// Standalone audit of profiles.txt using the branch sextic and census.txt.
#include <algorithm>
#include <array>
#include <cassert>
#include <cmath>
#include <fstream>
#include <iomanip>
#include <iostream>
#include <map>
#include <sstream>
#include <vector>
using namespace std;
using I=long long;
using Cubic=array<int,4>;
using Key=array<int,5>; // geometric triples, split, simple, triple, trace
using Rows=map<Key,int>;
int p;
int mod(I x) { return (x%p+p)%p; }
int chi(int x) {
    if(!mod(x)) return 0;
    for(int i=1;i<p;i++) if(mod(i*i-x)==0) return 1;
    return -1;
}
int value(Cubic c,int x) {
    int v=0;
    for(int i=3;i>=0;i--) v=mod(v*x+c[i]);
    return v;
}
Cubic combine(Cubic u,int s,Cubic v,int t) {
    Cubic r{};
    for(int i=0;i<4;i++) r[i]=mod(u[i]*s+v[i]*t);
    return r;
}
int disc(Cubic f) {
    I a=f[3],b=f[2],c=f[1],d=f[0];
    return mod(b*b*c*c-4*a*c*c*c-4*b*b*b*d-27*a*a*d*d+18*a*b*c*d);
}
using Poly=vector<int>;
void trim(Poly& f) {while(!f.empty() && !f.back()) f.pop_back();}
int gcd_degree(Poly a,Poly b) {
    while(!b.empty()) {
        while(a.size()>=b.size()) {
            int top=a.back();
            for(int& x:a) x=mod(x*b.back());
            for(size_t j=0;j<b.size();j++) {
                int& x=a[a.size()-b.size()+j];
                x=mod(x-top*b[j]);
            }
            trim(a);
        }
        swap(a,b);
    }
    return int(a.size())-1;
}
// Critical points of U/V. Each double critical point lifts twice.
int triples(Cubic u,Cubic v) {
    Poly w(5);
    for(int i=0;i<=3;i++) for(int j=0;j<=3;j++) if(i!=j)
        w[i+j-1]=mod(w[i+j-1]+(i-j)*u[i]*v[j]);
    trim(w);
    assert(w.size()>=3);
    Poly dw;
    for(size_t i=1;i<w.size();i++) dw.push_back(mod(i*w[i]));
    trim(dw);
    return 2*(gcd_degree(w,dw)+(w.size()==3));
}
Key classify(Cubic u,Cubic v,int twist,int n) {
    int k=0,d=0,h=0,B=0,total=0;
    for(int s=0;s<=p;s++) {
        Cubic q;
        if(!twist) q=s==p?u:combine(u,s*s,v,-1);
        else q=s==p?v:combine(u,2*s,v,s*s+twist);
        int roots=q[3]==0;
        for(int x=0;x<p;x++) roots+=!value(q,x);
        total+=roots;
        int sign=chi(disc(q));
        if(sign) {
            k+=roots==3;
            B-=sign;
        } else if(roots==2) d++;
        else {assert(roots==1); h++; B-=chi(-3);}
    }
    assert(total==n && 6*k+3*d+(1+chi(-3))*h+B==2*n-p-1);
    return {triples(u,v),k,d,h,B};
}
bool matches(Cubic u,Cubic v,int twist,int a) {
    for(int k=0;k<6;k++) {
        int c=0;
        for(int i=max(0,k-3);i<=min(3,k);i++) {
            int j=k-i;
            c+=twist?u[i]*u[j]-twist*v[i]*v[j]:u[i]*v[j];
        }
        if(mod(c)!=(k==0||k==2?1:k==1?a:0)) return false;
    }
    return true;
}
Rows invariant_rows(int a,int n) {
    Rows r;
    int e=2;
    while(chi(e)!=-1) e++;
    for(int x=0;x<p;x++) for(int y=0;y<p;y++) for(int z=0;z<p;z++) {
        // Match coefficients of x^5, x^4 and x^3 first.
        Cubic u{z,y,x,1};
        int b=mod(x*x-y);
        Cubic v{mod(-z+x*y-x*b),b,mod(-x),1};
        if(u<v && matches(u,v,0,a)) r[classify(u,v,0,n)]++;
        Cubic im{z,y,x,0},neg{mod(-z),mod(-y),mod(-x),0};
        if(im>=neg) continue;
        Cubic re{mod(e*x*y),mod(e*x*x*((p+1)/2)),0,1};
        if(matches(re,im,e,a)) r[classify(re,im,e,n)]++;
    }
    return r;
}
// Independent Burnside check from degrees of irreducible factors.
// For a preserved half choose whole cycles of total length three.
// For exchanged halves every cycle is even and choices alternate.
int partitions(int a) {
    Poly f{1,a,1,0,0,0,1},x{0,1};
    int cycles[7]{},sub[4]{1},swap_count=1;
    for(int d=1;d<=6;d++) {
        Poly r{1};
        for(int j=0;j<p;j++) {
            Poly q(r.size()+x.size()-1);
            for(size_t k=0;k<x.size();k++) for(size_t i=0;i<r.size();i++)
                q[k+i]=mod(q[k+i]+r[i]*x[k]);
            while(q.size()>6) {
                int lead=q.back();
                for(size_t i=0;i<6;i++) q[q.size()-7+i]=mod(q[q.size()-7+i]-lead*f[i]);
                q.pop_back();
            }
            r=q;
        }
        x=r;
        r.resize(6);
        r[1]=mod(r[1]-1);
        trim(r);
        int roots=gcd_degree(f,r);
        for(int i=1;i<d;i++) if(d%i==0) roots-=i*cycles[i];
        assert(roots>=0 && roots%d==0);
        cycles[d]=roots/d;
        for(int i=0;i<cycles[d];i++) {
            for(int j=3;j>=d;j--) sub[j]+=sub[j-d];
            swap_count*=d%2?0:2;
        }
    }
    return (sub[3]+swap_count)/2;
}
struct Moments {
    I m=0,sum=0,sq=0;
    void add(int b,int count) {m+=count; sum+=count*b; sq+=count*b*b;}
    double variance() const {return double(sq*m-sum*sum)/(m*m);}
};
int main() {
    ifstream prof("profiles.txt"),census("census.txt");
    assert(prof && census);
    map<pair<int,int>,Rows> data;
    int a,t,k,d,h,B,c;
    while(prof>>p>>a>>t>>k>>d>>h>>B>>c) data[{p,a}][{t,k,d,h,B}]+=c;
    cout<<"p a free fixed orbits sumB S3_var/p orbit_var/p within_fraction\n";
    string line;
    while(getline(census,line)) {
        int n,J,w;
        istringstream input(line);
        if(!(input>>p>>a>>n>>J>>w)) return 1;
        Rows f=invariant_rows(a,n);
        Moments all,s3,orb;
        map<array<int,3>,Moments> groups;
        int nf=0,D=0,H=0;
        for(auto [key,m]:data.at({p,a})) {
            auto [g,s,r,l,b]=key;
            int u=f[key];
            assert(u<=m && (m-u)%2==0);
            nf+=u;
            f.erase(key);
            all.add(b,m);
            D+=r*m;
            H+=l*m;
            if(g==4) continue;
            s3.add(b,m);
            orb.add(b,(m+u)/2);
            groups[{g,r,l}].add(b,(m+u)/2);
        }
        assert(f.empty() && nf==partitions(a) && all.m==J-n);
        assert(D==(n-w)*(n-2) && H==n-w);
        assert(all.sum==I(J-n)*(2*n-p-1)-I(n)*(n-1)*(n-2)-(1+chi(-3))*(n-w));
        double within=0;
        for(auto [key,m]:groups) within+=m.m*m.variance();
        cout<<p<<" "<<a<<" "<<all.m<<" "<<nf<<" "<<(all.m+nf)/2<<" "<<all.sum
            <<fixed<<setprecision(6)<<" "<<s3.variance()/p<<" "<<orb.variance()/p
            <<" "<<within/(orb.m*orb.variance())<<"\n";
        data.erase({p,a});
    }
    assert(data.empty() && prof.eof() && census.eof());
}
