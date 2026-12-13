// Aggregate finite sumset experiment. Only the synthetic family specified in FOLLOWUP.md.
#include <algorithm>
#include <array>
#include <cstdint>
#include <cstdlib>
#include <iostream>
#include <map>
#include <numeric>
#include <stdexcept>
#include <vector>
using namespace std;
using I=long long;
using V=vector<int>;
using A=array<int,3>;
void check(bool pass){if(!pass)throw runtime_error("failed control");}
int p;
int mod(int x){return (x%p+p)%p;}
int f(int x){return mod(x*x*x-3*x);}
bool prime(int n){for(int i=2;i*i<=n;i++)if(n%i==0)return false;return n>=2;}
uint64_t state;
uint64_t next64(){
 uint64_t z=(state+=0x9e3779b97f4a7c15ULL);
 z=(z^(z>>30))*0xbf58476d1ce4e5b9ULL;
 z=(z^(z>>27))*0x94d049bb133111ebULL;
 return z^(z>>31);
}
V sample(vector<V> const& blocks,int k){
 check(k<=int(blocks.size()));
 V perm(blocks.size()),out; iota(perm.begin(),perm.end(),0);
 for(int i=0;i<k;++i){
   uint64_t m=blocks.size()-i,r;
   do{r=next64();}while(r<(-m)%m);
   swap(perm[i],perm[i+r%m]);auto const& b=blocks[perm[i]];
   out.insert(out.end(),b.begin(),b.end());
 }
 return out;
}
struct Point{int x,y;};
struct Curve {
 vector<Point> pts={{-1,-1}};
 V index;
 vector<V> add,pairs,triples;
 explicit Curve(int b,V const& root,V const& inv):index(p,0){
   map<int,V> levels;
   for(int x=0;x<p;x++){
     int y=root[mod(f(x)+b)];if(y<0) continue;
     check(y>0);int i=pts.size();index[x]=i;
     pts.push_back({x,y});pts.push_back({x,p-y});
     pairs.push_back({i});levels[f(x)].push_back(i);
   }
   int n=pts.size();add.assign(n,V(n));
   for(int i=1;i<n;i++){
     add[i][0]=add[0][i]=i;
     auto [x,y]=pts[i];
     for(int j=1;j<=i;j++){
       auto [u,v]=pts[j];
       if(x==u&&i!=j) continue;
       int slope=i==j?mod(mod(3*x*x-3)*inv[mod(2*y)]):mod((y-v)*inv[mod(x-u)]);
       int a=mod(slope*slope-x-u),c=mod(slope*(x-a)-y);
       int ix=index[a];check(ix>0);ix+=pts[ix].y!=c;check(pts[ix].y==c);
       add[i][j]=add[j][i]=ix;
     }
   }
   for(auto const& [level,L]:levels)if(L.size()==3){
     check(add[add[L[0]][L[1]]][L[2]]==0);
     triples.push_back(L);
   }
 }
 A cover(V const& indices,bool verify=false) const{
   V list;
   for(int i:indices){list.push_back(i);list.push_back(i+1);}
   int n=list.size(),N=pts.size();
   vector<unsigned char> masks(N);masks[0]=7;
   A ans{};
   auto mark=[&](int s,int j){if(!(masks[s]&(1<<j))){masks[s]|=1<<j;++ans[j];}};
   for(int i=0;i<n;i++)for(int j=0;j<i;j++){
     int a=add[list[i]][list[j]];mark(a,0);
     for(int k=0;k<j;k++){
       int b=add[a][list[k]];mark(b,1);
       for(int l=0;l<k;l++)mark(add[b][list[l]],2);
     }
   }
   if(verify){
     // A second computation adds one element at a time, by subset size.
     vector<V> sets(5);sets[0]={0};vector<V> seen(5,V(N));
     for(int i:list)for(int m=4;m>=1;m--)for(int j:sets[m-1]){
       int t=add[j][i];if(!seen[m][t]){sets[m].push_back(t);seen[m][t]=1;}
     }
     for(int m=2;m<=4;m++)for(int j=1;j<N;j++)check(seen[m][j]==((masks[j]>>(m-2))&1));
   }
   return ans;
 }
};
struct Fibre{int d,c;V xs;};
void field(){
 V root(p,-1),inv(p);
 for(int i=0;i<=p/2;i++)root[mod(i*i)]=i;
 inv[1]=1;for(int i=2;i<p;i++)inv[i]=mod(-(p/i)*inv[p%i]);
 vector<Fibre> fibres;
 for(int d:{8,12,24})if((p+1)%d==0){
   map<int,V> groups;
   for(int x=0;x<p;x++)if(root[mod(x*x-4)]<0){
     int prev=2,t=x;
     for(int j=2;j<=d;j++){int u=mod(x*t-prev);prev=t;t=u;}
     if(t!=2&&t!=p-2)groups[t].push_back(x);
   }
   for(auto const& [c,X]:groups){check(int(X.size())==d);fibres.push_back({d,c,X});}
 }
 for(int b=0;b<p;b++){
   if(b==2||b==p-2)continue;
   int N=1;
   for(int x=0;x<p;x++){int r=root[mod(f(x)+b)];N+=(r>=0)+(r>0);}
   if(!prime(N)||N==p)continue;
   Curve E(b,root,inv);check(int(E.pts.size())==N);
   for(auto const& [d,c,X]:fibres){
     V pairs;map<int,int> levels;
     for(int x:X)if(E.index[x]){pairs.push_back(E.index[x]);levels[f(x)]++;}
     int q=pairs.size(),t=0;
     for(auto [e,m]:levels)t+=m==3;
     bool triple=d%3==0,special=!triple&&(c==1||c==p-1);
     check(!triple||3*t==q);
     A base=E.cover(pairs,true);
     // Signed sums with three distinct x's give at most 8*C(q,3)-2t nonzero sums.
     check(base[1]<=8*q*(q-1)*(q-2)/6-2*t+(q>=2?2*q:0));
     check(base[0]<=2*q*(q-1));
     int forced=2*t*max(0,2*q-6);
     check(base[2]<=16*q*(q-1)*(q-2)*(q-3)/24+(q>=3?2*q*(q-1):0)-max(0,forced-2*q));
     cout<<p<<','<<b<<','<<N<<','<<d<<','<<c<<','<<(triple?"triple":special?"special":"plain")<<','<<q<<','<<t<<','<<E.triples.size();
     auto emit=[](A r){for(int a:r)cout<<','<<a;};
     emit(base);
     for(int i=0;i<24;i++)emit(E.cover(sample(E.pairs,q)));
     for(int i=0;i<24;i++)emit(triple?E.cover(sample(E.triples,t)):A{-1,-1,-1});
     cout<<'\n';
   }
 }
}
int main(int argc,char**argv){
 check(argc==2);state=strtoull(argv[1],nullptr,10);
 cout<<"p,b,N,d,c,class,q,t,pool,s2,s3,s4";
 for(auto label:{"pair","triple"})for(int i=0;i<24;i++)for(int m=2;m<=4;m++)cout<<','<<label<<i<<"_s"<<m;
 cout<<'\n';
 for(p=149;p<=1000;p++)if((p%24==23||p%24==7)&&prime(p))field();
}
