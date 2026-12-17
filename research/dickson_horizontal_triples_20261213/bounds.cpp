// Independent integer-vector enumeration, with and without the horizontal equation.
#include <array>
#include <iostream>
#include <set>
#include <vector>
#include <stdexcept>
using namespace std;
using Vec=array<int,24>;
int choose(int n,int m){
 int c=1;for(int i=1;i<=m;i++)c=c*(n+1-i)/i;return c;
}
array<int,5> formal(int t,bool horizontal){
 vector<Vec> labels;
 for(int i=0;i<3*t;i++){
   Vec v{};
   if(horizontal&&i%3==2)v[i-1]=v[i-2]=-1;
   else v[i]=1;
   labels.push_back(v);
   for(int& a:v)a=-a;
   labels.push_back(v);
 }
 array<set<Vec>,5> reachable;
 reachable[0].insert(Vec{});
 for(const auto& v:labels)for(int m=4;m>0;m--)for(auto u:reachable[m-1]){
   for(int i=0;i<3*t;i++)u[i]+=v[i];
   reachable[m].insert(u);
 }
 array<int,5> out{};
 for(int m=2;m<=4;m++){reachable[m].erase(Vec{});out[m]=reachable[m].size();}
 return out;
}
int main(){
 cout<<"t,m,signed,horizontal\n";
 for(int t=0;t<=8;t++){
   auto S=formal(t,false),H=formal(t,true);
   int q=3*t;
   int a[]={0,0,4*choose(q,2),8*choose(q,3)+2*q,16*choose(q,4)+4*choose(q,2)};
   int h[]={0,0,12*t+36*choose(t,2),12*t+108*choose(t,2)+216*choose(t,3),
              12*t+216*choose(t,2)+864*choose(t,3)+1296*choose(t,4)};
   for(int m=2;m<=4;m++){
     if(S[m]!=a[m]||H[m]!=h[m])throw runtime_error("formula mismatch");
     cout<<t<<','<<m<<','<<S[m]<<','<<H[m]<<'\n';
   }
 }
}
