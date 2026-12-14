// Independent exact audit: all alphabets containing zero, no automorphisms.
#include <algorithm>
#include <array>
#include <iostream>
#include <numeric>
#include <stdexcept>
#include <vector>
using namespace std;
using Row=array<long long,16>;
using Shape=array<int,12>;
int add(int n,int x,int y) {
    if(n==16) return x^y;
    if(n==12) return ((x^y)&1)+2*((x/2+y/2)%6);
    return (x+y)%3+3*((x/3+y/3)%3);
}

struct Span {
    Row basis[16]{};
    int rank=0;
    void insert(Row x,int n) {
        if(rank==n) return;
        for(int j=0;j<n;++j) if(x[j]) {
            Row& y=basis[j];
            if(!y[j]) { y=x; ++rank; return; }
            long long a=x[j], b=y[j], g=0;
            for(int h=j;h<n;++h) {
                x[h]=b*x[h]-a*y[h];
                g=gcd(g,x[h]);
            }
            if(!g) return;
            for(int h=j;h<n;++h) x[h]/=g;
        }
    }
};

void audit(int n,int limit) {
    long long lengths=0, ties=0, comparisons=0, nonempty=0;
    for(int mask=1;mask<(1<<n);mask+=2) {
        vector<int> letters;
        for(int i=0;i<n;++i) if(mask>>i&1) letters.push_back(i);
        int k=int(letters.size());
        array<long long,16> count{};
        count[0]=1;
        for(int m=1;m<=limit;++m) {
            array<long long,16> next{};
            for(int i=0;i<n;++i) for(int a:letters) next[add(n,i,a)]+=count[i];
            count=next;
            if(m<3) continue;
            ++lengths;
            bool needed[16]{};
            for(int i=0;i<n;++i) if(count[i])
                for(int j=0;j<i;++j) if(count[i]==count[j]) {
                    needed[i]=needed[j]=true;
                    ++ties;
                }
            if(none_of(needed,needed+n,[](bool v){return v;})) continue;
            ++nonempty;
            Span spans[16];
            vector<Shape> profiles[16];
            Row r{};
            auto generate=[&](auto& self,int first,int left,int sum)->void {
                if(!left) {
                    if(!needed[sum]) return;
                    spans[sum].insert(r,k);
                    Shape shape{};
                    for(int j=0;j<k;++j) ++shape[r[j]];
                    profiles[sum].push_back(shape);
                    return;
                }
                for(int j=first;j<k;++j) {
                    ++r[j];
                    self(self,j,left-1,add(n,sum,letters[j]));
                    --r[j];
                }
            };
            generate(generate,0,m,0);
            for(int i=0;i<n;++i) if(needed[i]) {
                sort(profiles[i].begin(),profiles[i].end());
                for(int j=0;j<i;++j) if(count[i]==count[j] && profiles[i]==profiles[j]) {
                    ++comparisons;
                    if(spans[i].rank!=spans[j].rank) throw logic_error("gap");
                }
            }
        }
    }
    cout<<n<<" "<<lengths<<" "<<nonempty<<" "<<ties<<" "<<comparisons<<"\n";
}

int main(){
    cout<<"order alphabet_lengths expanded word_ties profile_ties\n";
    audit(9,6); audit(12,11); audit(16,5);
}
