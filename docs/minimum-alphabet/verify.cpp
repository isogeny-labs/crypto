// g++ -std=c++17 -O2 -Wall -Wextra -pedantic -fsanitize=undefined -fno-sanitize-recover=all verify.cpp -o verify
#include <algorithm>
#include <array>
#include <iostream>
#include <numeric>
#include <set>
#include <stdexcept>
#include <vector>
using namespace std;

using Z = long long;
using Form = array<Z,5>; // x, y, t, p, q-p
using Row = array<Form,3>;
using Cone = vector<Form>;
const Row w{Form{0,0,0,1,0},Form{0,0,0,1,1},Form{0,0,0,-2,-1}};

Z at(const Form& f,const Form& r) {
    return inner_product(f.begin(),f.end(),r.begin(),0LL);
}
Row plus_row(Row a,const Row& b,int scale=1) {
    for(int j=0;j<3;++j) for(int l=0;l<5;++l) a[j][l]+=scale*b[j][l];
    return a;
}

// Intersect a nonnegative span with a homogeneous equality.
void impose(Cone& c,const Form& f) {
    Cone next;
    for(auto& r:c) {
        Z a=at(f,r);
        if(!a) next.push_back(r);
        if(a<=0) continue;
        for(auto& s:c) {
            Z b=at(f,s);
            if(b>=0) continue;
            Form v{};
            Z g=0;
            for(int j=0;j<5;++j) {
                v[j]=a*s[j]-b*r[j];
                g=gcd(g,v[j]);
            }
            for(auto& x:v) x/=g;
            next.push_back(v);
        }
    }
    sort(next.begin(),next.end());
    next.erase(unique(next.begin(),next.end()),next.end());
    c.swap(next);
}

bool zero(const Cone& c,const Row& a) {
    for(auto& r:c) if(at(a[0],r)||at(a[1],r)) return false;
    return true;
}

bool parallel(const Cone& c,const Row& v) {
    for(auto& r:c) for(auto& s:c) {
        Form t{};
        for(int j=0;j<5;++j) t[j]=r[j]+s[j];
        if(at(w[0],t)*at(v[1],t)!=at(w[1],t)*at(v[0],t)) return false;
    }
    return true;
}

bool nonnegative(const Cone& c,const Row& row) {
    for(auto& r:c) for(auto& f:row) if(at(f,r)<0) return false;
    return true;
}

struct Search {
    int k, length;
    bool three;
    Row source{}, target[10]{};
    long long visits=0, forced=0, unresolved=0;

    // Coordinates relative to the first target and the basis w,v.
    bool extra(const Cone& c,const Row& v,int h) {
        for(int j=-3;j<=3;++j) for(int i=-2*k;i<=2*k;++i) {
            Row offset=plus_row(plus_row({},w,i),v,j);
            if(!(j==0 && i>=0 && i<k) && nonnegative(c,plus_row(source,offset)))
                return true;
            bool known=(j==0 && i>=0 && i<length) ||
                       (j==1 && i>=0 && i<(three?1:k-length)) ||
                       (three && j==-1 && i==h);
            if(!known && nonnegative(c,plus_row(target[0],offset))) return true;
        }
        return false;
    }

    void visit(int pos,int used,const Cone& parent) {
        for(int i=0;i<k;++i) if(!(used & (1<<i))) {
            Row original=plus_row(source,w,i);
            array<int,3> p{0,1,2};
            while(next_permutation(p.begin(),p.end())) {
                ++visits;
                Row& b=target[pos];
                for(int j=0;j<3;++j) b[j]=original[p[j]];
                bool last=three && pos==k-1;
                int bound=last ? 4*k-3 : 0;
                for(int h=-bound;h<=bound;++h) {
                    Cone c=parent;
                    if(pos!=0 && pos!=length) {
                        Row e=last ? plus_row(plus_row(b,target[length]),target[0],-2)
                                   : plus_row(b,target[pos-1],-1);
                        e=plus_row(e,w,last?-h:-1);
                        impose(c,e[0]);
                        impose(c,e[1]);
                    }
                    if(zero(c,w)) continue;
                    Row pw{w[p[0]],w[p[1]],w[p[2]]};
                    if(parallel(c,pw)) continue;
                    if(zero(c,plus_row(b,original,-1))) continue;
                    if(pos+1<k) {
                        visit(pos+1,used|(1<<i),c);
                        continue;
                    }
                    Row v=plus_row(target[length],target[0],-1);
                    if(parallel(c,v)) continue;
                    if(extra(c,v,h)) ++forced;
                    else ++unresolved;
                }
            }
        }
    }

    void run() {
        source={Form{1,0,0,0,0},Form{0,1,0,0,0},Form{0,0,1,2*(k-1),k-1}};
        Cone c(5);
        for(int i=0;i<5;++i) c[i][i]=1;
        for(length=three?k-2:(k+1)/2;length<=(three?k-2:k-1);++length)
            visit(0,0,c);
        cout<<k<<" "<<(three?3:2)<<" "<<visits<<" "<<forced<<" "<<unresolved<<endl;
    }
};

// Enumerate ordered words independently of the count-vector proof.
void witness() {
    using Counts=array<int,4>;
    const Counts letters{0,1,2,7};
    array<set<Counts>,16> fibers;
    for(int code=0;code<256;++code) {
        Counts row{};
        int sum=0, n=code;
        for(int j=0;j<4;++j) {
            ++row[n%4];
            sum+=letters[n%4];
            n/=4;
        }
        fibers[sum%16].insert(row);
    }
    set<Counts> left{{4,0,0,0},{1,0,1,2},{0,2,0,2}};
    set<Counts> right{{0,4,0,0},{1,2,1,0},{2,0,2,0}};
    if(fibers[0]!=left || fibers[4]!=right) throw logic_error("wrong witness");
}

int main(){
    witness();
    cout<<"rows levels attempts forced unresolved\n";
    for(int k=3;k<=10;++k) for(bool three:{false,true}) {
        Search search{k,0,three};
        search.run();
        if(search.unresolved) throw logic_error("unresolved configuration");
    }
}
