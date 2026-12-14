#include <algorithm>
#include <array>
#include <iostream>
#include <numeric>
#include <sstream>
#include <stdexcept>
#include <string>
#include <vector>
using namespace std;
using Row=vector<long long>;
int dimension(vector<Row> a) {
    int r=0;
    if(a.empty())return 0;
    for(int c=0;c<int(a[0].size());++c){
        int j=r;
        while(j<int(a.size()) && !a[j][c])++j;
        if(j==int(a.size()))continue;
        swap(a[r],a[j]);
        for(int i=r+1;i<int(a.size());++i) if(a[i][c]){
            long long x=a[r][c],y=a[i][c],g=0;
            for(int h=c;h<int(a[i].size());++h){
                a[i][h]=x*a[i][h]-y*a[r][h];
                g=gcd(g,a[i][h]);
            }
            if(g)for(auto& v:a[i])v/=g;
        }
        ++r;
    }
    return r;
}
struct Group {
    int n=1;
    int sum[32][32]{};
    explicit Group(string code) {
        vector<int> factors;
        if(stoi(code)<=15) factors.push_back(stoi(code));
        else for(char d:code) factors.push_back(d-'0');
        for(int d:factors) n*=d;
        if(n<1 || n>32) throw logic_error("order");
        for(int i=0;i<n;++i) for(int j=0;j<n;++j){
            int stride=1;
            for(int d:factors){
                sum[i][j]+=stride*((i/stride+j/stride)%d);
                stride*=d;
            }
        }
    }
    void check(const vector<int>& a,int x=-1,int y=-1) const {
        int k=int(a.size());
        vector<vector<Row>> fibers(n);
        vector<array<int,3>> shape(n);
        for(int i=0;i<k;++i) for(int j=i;j<k;++j) for(int h=j;h<k;++h){
            int t=sum[sum[a[i]][a[j]]][a[h]];
            Row row(k);
            ++row[i]; ++row[j]; ++row[h];
            fibers[t].push_back(row);
            ++shape[t][(i==j)+(j==h)];
        }
        if(x>=0) {
            if(x>=n || y<0 || y>=n || shape[x]!=shape[y]) throw logic_error("profile");
            int r=dimension(fibers[x]),s=dimension(fibers[y]);
            if(r==s) throw logic_error("no gap");
            cout<<" ranks "<<r<<" "<<s<<" shape";
            for(int v:shape[x]) cout<<" "<<v;
            cout<<'\n';
            return;
        }
        vector<int> rank(n,-1);
        for(int i=0;i<n;++i) for(int j=0;j<i;++j) if(shape[i]==shape[j]){
            for(int t:{i,j}) if(rank[t]<0) rank[t]=dimension(fibers[t]);
            if(rank[i]!=rank[j]) throw logic_error("unexpected gap");
        }
    }
};
int main() {
    string line;
    int no=0,yes=0;
    while(getline(cin,line)){
        istringstream in(line);
        string code;
        in>>code;
        Group g(code);
        int x,y,v;
        cout<<code;
        if(in>>x>>y){
            ++yes;
            vector<int> a;
            while(in>>v) {
                if(v<0 || v>=g.n || (!a.empty() && a.back()>=v)) throw logic_error("alphabet");
                a.push_back(v);
            }
            g.check(a,x,y);
        } else {
            ++no;
            if(g.n>16) throw logic_error("census range");
            int count=1<<(g.n-1);
            for(int mask=0;mask<count;++mask){
                vector<int> a{0};
                for(int j=1;j<g.n;++j) if(mask>>(j-1)&1) a.push_back(j);
                g.check(a);
            }
            cout<<" excluded "<<count<<'\n';
        }
    }
    if(no!=13 || yes!=16) throw logic_error("case count");
}
