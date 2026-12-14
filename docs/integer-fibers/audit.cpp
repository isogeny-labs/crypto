// Enumerate ordered words and deduplicate their multiplicity vectors.
#include <algorithm>
#include <iostream>
#include <numeric>
#include <set>
#include <stdexcept>
#include <vector>
using namespace std;
using Row=vector<long long>;
using Rows=vector<Row>;

int dimension(Rows a){
    if(a.empty())return 0;
    size_t r=0;
    for(size_t j=0;j<a[0].size();++j){
        size_t i=r;
        while(i<a.size() && !a[i][j]) ++i;
        if(i==a.size())continue;
        swap(a[r],a[i]);
        for(i=r+1;i<a.size();++i){
            long long x=a[r][j],y=a[i][j],g=0;
            for(size_t k=j;k<a[i].size();++k){
                a[i][k]=x*a[i][k]-y*a[r][k];
                g=gcd(g,a[i][k]);
            }
            if(g)for(auto& v:a[i]) v/=g;
        }
        ++r;
    }
    return int(r);
}

vector<Rows> enumerate(Row letters,int m,int modulus){
    int n=int(letters.size()),words=1;
    for(int i=0;i<m;++i) words*=n;
    vector<set<Row>> buckets(modulus?modulus:m*letters.back()+1);
    for(int code=0;code<words;++code){
        Row r(n);
        int sum=0,t=code;
        for(int j=0;j<m;++j,t/=n){
            sum+=letters[t%n];
            ++r[t%n];
        }
        buckets[modulus?sum%modulus:sum].insert(r);
    }
    vector<Rows> out;
    for(auto& s:buckets)out.emplace_back(s.begin(),s.end());
    return out;
}

Rows shape(Rows a){
    for(auto& v:a)sort(v.begin(),v.end());
    sort(a.begin(),a.end());
    return a;
}

bool inspect(Row letters,int m,int modulus){
    auto fibers=enumerate(letters,m,modulus);
    bool found=false;
    for(int i=0;i<int(fibers.size());++i) for(int j=i+1;j<int(fibers.size());++j){
        if(fibers[i].size()!=fibers[j].size() || fibers[i].empty())continue;
        if(shape(fibers[i])!=shape(fibers[j]))continue;
        int a=dimension(fibers[i]), b=dimension(fibers[j]);
        if(a==b) continue;
        int bound=modulus ? modulus : int(1+max<long long>(j,m*letters.back()-i));
        if(!modulus && bound>16)continue;
        cout<<bound<<" "<<m<<" ";
        for(int x:letters)cout<<x<<",";
        cout<<" "<<i<<" "<<j<<" "<<a<<" "<<b<<'\n';
        if(modulus)return true;
        found=true;
    }
    return found;
}

int main(int argc,char**){
    if(argc==1){
        for(int m=3;m<=10;++m) for(int bits=1;bits<(1<<(30/m));++bits){
            Row a{0};
            for(int i=0;i<30/m;++i) if(bits>>i&1)a.push_back(i+1);
            if(a.size()>=4) inspect(a,m,0);
        }
        return 0;
    }
    for(int n=2;n<=15;++n){
        bool hit=false;
        for(int size=2;size<=n && !hit;++size)
            for(int bits=1;bits<(1<<(n-1)) && !hit;++bits){
                if(__builtin_popcount(unsigned(bits))!=size-1)continue;
                Row a{0};
                for(int i=0;i<n-1;++i) if(bits>>i&1)a.push_back(i+1);
                hit=inspect(a,3,n);
            }
        if(!hit)cout<<n<<" none\n";
    }
    Row a{0,1,2,3,4,7};
    auto f=enumerate(a,3,0);
    for(int n=8;n<=21;++n){
        auto g=enumerate(a,3,n);
        bool preserved=g[6%n]==f[6] && g[9%n]==f[9];
        if(preserved)cerr<<n<<" ";
    }
    cerr<<"preserve both integer fibers in [8,21]\n";
}
