#include <array>
#include <cstdint>
#include <iostream>
#include <set>
#include <string>
using namespace std;
using Counts=array<int,25>;
int fact(int n){return n<2?1:n*fact(n-1);}
Counts formula(int t){
    Counts out{};
    for(int a=0;a<=t;a++)for(int b=0;b<=t-a;b++)for(int c=0;c<=t-a-b;c++){
        int z=t-a-b-c;
        if(z==t)continue;
        int weight=fact(t)/(fact(a)*fact(b)*fact(c)*fact(z));
        for(int i=0;i<t-z;i++)weight*=6;
        int lo=a+2*b+3*c,hi=6*t-lo;
        for(int m=lo;m<=hi;m++){
            if(!a && (z ? (m==lo+1||m==hi-1) : ((m-lo)%2!=0)))continue;
            out[m]+=weight;
        }
    }
    return out;
}
// Independent direct arm. Every coordinate lies in [-2,2], so base five
// with digit offset two encodes all vectors without collisions.
Counts direct(int t,bool reverse){
    const int x[]={1,-1,0,0,1,-1}, y[]={0,0,1,-1,1,-1};
    array<int,24> label{};
    int place=1;
    for(int i=0;i<t;i++){
        for(int j=0;j<6;j++)label[6*i+j]=(x[j]+5*y[j])*place;
        place*=25;
    }
    const int origin=(place-1)/2;
    array<set<int>,25> hits;
    auto visit=[&](auto&& self,int i,int m,int v)->void{
        if(i==6*t){if(v!=origin)hits[m].insert(v);return;}
        self(self,i+1,m,v);
        self(self,i+1,m+1,v+label[reverse?6*t-1-i:i]);
    };
    visit(visit,0,0,origin);
    Counts result{};
    for(int m=0;m<=6*t;m++)result[m]=static_cast<int>(hits[m].size());
    return result;
}
int main(){
    cout<<"run_id,arm,instance_id,replicate,total";
    for(int m=0;m<=24;m++)cout<<",h"<<m;
    cout<<'\n';
    for(int t=1;t<=4;t++)for(string arm:{"formula","direct","reverse"}){
        auto v=arm=="formula"?formula(t):direct(t,arm=="reverse");
        int total=0;
        for(int m=0;m<=6*t;m++)total+=v[m];
        cout<<arm<<"-t"<<t<<','<<arm<<",t"<<t<<",0,"<<total;
        for(int m=0;m<=24;m++){cout<<',';if(m<=6*t)cout<<v[m];}
        cout<<endl;
    }
}
