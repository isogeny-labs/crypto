#include <algorithm>
#include <iostream>
#include <map>
#include <numeric>
#include <set>
#include <stdexcept>
#include <vector>
using namespace std;
using I=long long;
void check(bool b){if(!b)throw runtime_error("arithmetic check failed");}
bool prime(int n){for(int i=2;i*i<=n;i++)if(n%i==0)return false;return n>=2;}
int p;
int mod(I x){return (x%p+p)%p;}
struct Z{int u,v;};
using Counts=map<int,int>;
// Histogram of multiplicities of the traces after cubing. No field arithmetic.
Counts predict(int n,int d,int k) {
 int h=n/d,g=gcd(3,d),s=d/g,H=h*g,j=3*k%H;
 bool stable=2*k%h==0, image=2*j%H==0;
 int fixed=(j==0)+(j==(n/2)%H);
 Counts r;
 if(!image)r[g]=s;
 else{
   if(fixed)r[stable?(g+1)/2:g]+=fixed;
   if(s>fixed)r[stable?g:2*g]+=(s-fixed)/2;
 }
 return r;
}
// Traverse ordered factorizations and compare as functions on Fp.
I towers(int d,int left,vector<int> const& in,vector<vector<int>> const& D){
 if(left==1){check(in==D[d]);return 1;}
 I count=0;
 for(int a=2;a<=left;a++)if(left%a==0){
   vector<int> next;
   for(int x:in)next.push_back(D[a][x]);
   count+=towers(d,left/a,next,D);
 }
 return count;
}
void panel(){
 int n=p+1;
 vector<int> roots(p);
 for(int y=0;y<p;y++)roots[mod(y*y)]++;
 int nu=2;while(roots[nu])nu++;
 vector<int> trace;
 for(int a=0;a<p && trace.empty();a++)for(int b=1;b<p;b++){
   if(mod(a*a-nu*b*b)!=1)continue;
   Z z{1,0};vector<int> t;
   do{
     t.push_back(mod(2*z.u));z={mod(a*z.u+nu*b*z.v),mod(a*z.v+b*z.u)};
     check(t.size()<=size_t(n));
   }while(z.u!=1||z.v!=0);
   if(int(t.size())==n){trace=t;break;}
 }
 check(int(trace.size())==n);
 vector<vector<int>> D(n+1,vector<int>(p));
 for(int x=0;x<p;x++){
   D[0][x]=2;D[1][x]=x;
   for(int d=2;d<=n;d++)D[d][x]=mod(x*D[d-1][x]-D[d-2][x]);
 }
 I ntypes=0,nfib=0,nb=0;
 for(int d=1;d<=n;d++)if(n%d==0){
   ntypes+=towers(d,d,D[1],D);
   int h=n/d;
   map<int,set<int>> direct;
   for(int x=0;x<p;x++)if(roots[mod(x*x-4)]<2)direct[D[d][x]].insert(x);
   check(int(direct.size())==h/2+1);
   for(int k=0;k<=h/2;k++){
     int c=trace[d*k%n];set<int> fibre;
     for(int i=k;i<n;i+=h)fibre.insert(trace[i]);
     check(fibre==direct.at(c));direct.erase(c);
     I size=fibre.size(),fixed=(k==0)+(k==(n/2)%h);
     bool stable=2*k%h==0;
     check(size==(stable?(d+fixed)/2:d));
     Counts hits,observed;
     vector<int> points(p);
     for(int x:fibre){
       int f=mod(x*x*x-3*x);check(f==D[3][x]);hits[f]++;
       for(int b=0;b<p;b++)points[b]+=roots[(f+b)%p];
     }
     for(auto [f,m]:hits)observed[m]++;
     Counts model=predict(n,d,k);check(model==observed);
     I mass=0,C=0;
     for(auto [m,a]:model){mass+=m*a; C+=m*m*a;}
     check(mass==size);
     I sum=0,ss=0,regular=0,rss=0;
     for(int b=0;b<p;b++){
       I z=points[b]-size;sum+=z;ss+=z*z;
       if(b!=2&&b!=p-2){regular+=z;rss+=z*z;}
     }
     // Direct singular corrections by the factorizations (x ± 2)(x ∓ 1)^2.
     I plus=0,minus=0;
     for(int x:fibre){
       if(x!=1)plus+=roots[mod(x+2)]-1;
       if(x!=p-1)minus+=roots[mod(x-2)]-1;
     }
     check(sum==0&&ss==p*C-size*size);
     check(regular== -plus-minus && rss==p*C-size*size-plus*plus-minus*minus);
     cout<<p<<','<<d<<','<<k<<','<<c<<','<<stable<<','<<size<<','<<hits.size()<<','<<C
         <<','<<model[1]<<','<<model[2]<<','<<model[3]<<','<<ss<<','<<regular<<','<<rss<<'\n';
     nfib++;nb+=p;
   }
   check(direct.empty());
 }
 cerr<<p<<','<<ntypes<<','<<ntypes*p<<','<<nfib<<','<<nb<<'\n';
}
int main(){
 cout<<"p,d,k,c,stable,size,images,C,singletons,doubles,triples,sumZ2,smoothSumZ,smoothSumZ2\n";
 cerr<<"p,radices,values,fibres,b_cases\n";
 for(p=5;p<=257;p++)if(prime(p))panel();
}
