// Exact linear reduction of five-row matchings. No floating point.
#include <algorithm>
#include <array>
#include <iostream>
#include <numeric>
#include <set>
#include <stdexcept>
#include <vector>
using namespace std;

using Row = array<long long,3>;
using Form = array<long long,4>; // X, Y, p, q
using System = array<Form,4>;
using Word = array<int,4>;
vector<Row> permutations;
const Form start[3] = {{1,0,0,0},{0,1,0,0},{0,0,0,0}};
const Form step[3] = {{0,0,1,0},{0,0,0,1},{0,0,-1,-1}};

Form equation(const Word& word, int i, int j, int c) {
    int a=permutations[word[i]][c], b=permutations[word[j]][c];
    Form f{};
    for (int h=0; h<4; ++h)
        f[h]=start[b][h]+j*step[b][h]-start[a][h]-i*step[a][h]-step[c][h];
    return f;
}

long long minor3(const System& m, int skip, int col) {
    long long a[9]; int k=0;
    for (int i=0;i<4;++i) if (i!=skip)
        for (int j=0;j<4;++j) if (j!=col) a[k++]=m[i][j];
    return a[0]*(a[4]*a[8]-a[5]*a[7])-a[1]*(a[3]*a[8]-a[5]*a[6])
           +a[2]*(a[3]*a[7]-a[4]*a[6]);
}

// A nonzero last cofactor fixes a unique direction with q nonzero.
// Otherwise certify that q=0 is forced by a rank increase after appending the last column.
Form direction(const System& m) {
    for (int i=0;i<4;++i) if (minor3(m,i,3)) {
        Form v{};
        for (int j=0;j<4;++j) v[j]=(j%2 ? 1 : -1)*minor3(m,i,j);
        if (inner_product(m[i].begin(),m[i].end(),v.begin(),0LL)) return {};
        long long d=0;
        for (auto x:v) d=gcd(d,x);
        if (v[3]<0) d=-d;
        for (auto& x:v) x/=d;
        return v;
    }
    for (int i=0;i<4;++i) for (int j=0;j<3;++j)
        if (minor3(m,i,j)) return {};
    for (auto a:m) {
        if (!a[0] && !a[1] && !a[2] && a[3]) return {};
        for (auto b:m) for (int j=0;j<3;++j) {
            if (a[j]*b[3]==b[j]*a[3]) continue;
            bool same=true;
            for (int k=0;k<3;++k) if (a[j]*b[k]!=b[j]*a[k]) same=false;
            if (same) return {};
        }
    }
    return {0,0,0,-1};
}

Form second(Word l,int a,int b,int c,int h,int j){
    Form v=equation(l,b,a,j),u=equation(l,b,c,j);
    for(int t=0;t<4;++t)v[t]+=u[t]+(2-h)*step[j][t];
    return v;
}
// Every solution must satisfy all pairwise eliminations of X or Y.
bool impossible_slope(const System& m, Word l) {
    for(auto a:m) for(auto b:m) for(int j=0;j<2;++j) {
        Form f=a;
        if(a[j]) for(int k=0;k<4;++k) f[k]=b[j]*a[k]-a[j]*b[k];
        if(f[0] || f[1] || !f[2]) continue;
        long long p=-f[3], q=f[2];
        if(q<0){p=-p;q=-q;}
        if(p<0 || p>q) return true;
        for(int u:l) {
            Row w{p,q,-p-q}, r=permutations[u];
            if(p*w[r[1]]==q*w[r[0]]) return true;
        }
    }
    return false;
}

// Find a nonnegative extra row uniformly on the cone 0 <= p <= q.
bool extra_row(const System& m, Word l) {
    if(l!=Word{2,3,2,3} && l!=Word{3,2,3,2}) return false;
    if(abs(m[0][1])!=1 || m[0][0] || abs(m[1][0])!=1 || m[1][1]) return false;
    for(int k:{3,4}) for(int j=0;j<3;++j) {
        bool good=true;
        for(int p:{0,1}) {
            Row w{p,1,-1-p};
            Row z{-(m[1][2]*p+m[1][3])/m[1][0],
                  -(m[0][2]*p+m[0][3])/m[0][1],0};
            long long bound=j==2 ? 3*w[2] : z[j];
            for(int i=0;i<3;++i)
                if(z[i]+k*w[i]+2*w[(i+1)%3]<bound) good=false;
        }
        if(good) return true;
    }
    return false;
}
int main(){
    Row perm{0,1,2};
    while(next_permutation(perm.begin(),perm.end()))permutations.push_back(perm);
    for(int levels:{2,3}){
        int systems=0,low=0,extra=0,rays=0; long long mass=0;
        set<Form> unique;
        for(int code=0;code<625;++code){
            Word l{};
            int t=code;
            for(auto& u:l){u=t%5;t/=5;}
            if(adjacent_find(l.begin(),l.end())!=l.end())continue;
            Word order{0,1,2,3};
            do{
                auto [a,b,c,d]=order;
                for(int h=(levels==2?0:-13);h<=(levels==2?1:13);++h){
                    System m{};
                    for(int j=0;j<2;++j){
                        m[j]=equation(l,a,b,j);
                        m[2+j]=levels==2?equation(l,h?b:c,h?c:d,j):second(l,c,a,d,h,j);
                    }
                    ++systems;
                    auto v=direction(m);
                    auto [x,y,p,q]=v;
                    if(q<0){
                        if(impossible_slope(m,l)) ++low;
                        else if(extra_row(m,l)) ++extra;
                        else throw logic_error("unresolved family");
                        continue;
                    }
                    if(q<=0||p<0||p>q)continue;
                    ++rays;
                    long long width=0;
                    for(int i=0;i<4;++i) for(int j=0;j<4;++j){
                        auto e=equation(l,i,j,0),f=equation(l,i,j,1);
                        width=max(width,p*inner_product(f.begin(),f.end(),v.begin(),0LL)-q*inner_product(e.begin(),e.end(),v.begin(),0LL));
                    }
                    long long s=p+q, length=x+y-3*min({x,y,-3*s});
                    if ((levels==2?2:1)*width<=(length-s)*s) continue;
                    unique.insert(v);
                    mass=max(mass,x+y-3*min({x,y,-3*(p+q)}));
                }
            }while(next_permutation(order.begin(),order.end()));
        }
        cout<<levels<<" "<<systems<<" "<<low<<" "<<extra<<" "<<rays<<" "<<unique.size()<<" "<<mass<<endl;
        if(mass>21) throw logic_error("audit bound exceeded");
    }
}
