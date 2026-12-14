#include <algorithm>
#include <array>
#include <iostream>
#include <map>
#include <vector>
using namespace std;
using Row=vector<int>;
using Rows=vector<Row>;
int rankQ(Rows m) {
    int r=0;
    const long long P=2147483647;
    for(int j=0;j<int(m.front().size());++j) {
        int t=r;
        while(t<int(m.size()) && !m[t][j]) ++t;
        if(t==int(m.size())) continue;
        swap(m[r],m[t]);
        for(int i=r+1;i<int(m.size());++i) if(m[i][j]){
            long long a=m[r][j], b=m[i][j];
            for(int k=j;k<int(m[i].size());++k) m[i][k]=(a*m[i][k]-b*m[r][k])%P;
        }
        ++r;
    }
    return r;
}
bool cyclic(const Row& letters,int n){
    int k=int(letters.size());
    vector<Rows> fibers(n);
    for(int a=0;a<k;++a)for(int b=a;b<k;++b)for(int c=b;c<k;++c){
        Row r(k);
        ++r[a];++r[b];++r[c];
        fibers[(letters[a]+letters[b]+letters[c])%n].push_back(r);
    }
    auto shapes=fibers;
    for(auto& f:shapes){
        for(auto& r:f)sort(r.begin(),r.end());
        sort(f.begin(),f.end());
    }
    for(int i=0;i<n;++i)for(int j=i+1;j<n;++j){
        if(fibers[i].empty() || shapes[i]!=shapes[j])continue;
        int a=rankQ(fibers[i]),b=rankQ(fibers[j]);
        if(a==b)continue;
        cout<<n<<" 3 ";
        for(int x:letters)cout<<x<<",";
        cout<<" "<<i<<" "<<j<<" "<<a<<" "<<b<<'\n';
        return true;
    }
    return false;
}
// Store the full shape multiset. Report every pair with threshold <= 16.
int main(int argc,char**){
    if(argc>1){
        for(int n=2;n<=15;++n){
            bool found=false;
            for(int size=2;size<=n && !found;++size)
                for(int mask=1;mask<(1<<(n-1)) && !found;++mask){
                    if(__builtin_popcount(unsigned(mask))!=size-1)continue;
                    Row letters{0};
                    for(int i=1;i<n;++i)if(mask>>(i-1)&1)letters.push_back(i);
                    found=cyclic(letters,n);
                }
            if(!found)cout<<n<<" none\n";
        }
        return 0;
    }
    int tested=0,hits=0;
    for(int width=3;width<=10;++width) for(int m=3;width*m<=30;++m) {
        int span=width*m;
        for(int mask=0;mask<(1<<(width-1));++mask) {
            if(__builtin_popcount(unsigned(mask))<2) continue;
            ++tested;
            Row letters{0};
            for(int j=1;j<width;++j) if(mask>>(j-1)&1) letters.push_back(j);
            letters.push_back(width);
            int n=int(letters.size());
            vector<Rows> fibers(span+1);
            Row r(n);
            auto visit=[&](auto& self,int j,int left,int sum)->void {
                if(j==n-1){
                    r[j]=left;
                    fibers[sum+width*left].push_back(r);
                    return;
                }
                for(int k=0;k<=left;++k){
                    r[j]=k;
                    self(self,j+1,left-k,sum+letters[j]*k);
                }
            };
            visit(visit,0,m,0);
            map<Rows,vector<pair<int,int>>> seen;
            for(int s=max(0,span-15);s<=min(span,15);++s) {
                if(fibers[s].size()<3) continue;
                auto f=fibers[s];
                for(auto& x:f) sort(x.begin(),x.end());
                sort(f.begin(),f.end());
                int rank=rankQ(fibers[s]);
                for(auto [t,old]:seen[f]) if(rank!=old) {
                    ++hits;
                    cout<<1+max(s,span-t)<<" "<<m<<" ";
                    for(int x:letters)cout<<x<<",";
                    cout<<" "<<t<<" "<<s<<" "<<old<<" "<<rank<<'\n';
                }
                seen[f].emplace_back(s,rank);
            }
        }
    }
    cerr<<tested<<" alphabet-length cases, "<<hits<<" hits\n";
}
