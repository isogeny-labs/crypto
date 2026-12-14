// Exact linear reduction of five-row matchings. No floating point.
#include <algorithm>
#include <array>
#include <iostream>
#include <numeric>
#include <set>
#include <stdexcept>
#include <vector>
using namespace std;

using Row = array<int,3>;
using Form = array<int,4>; // X, Y, p, q
using System = array<Form,4>;
using Word = array<int,5>;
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

int minor3(const System& m, int skip, int col) {
    int a[9], k=0;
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
        if (inner_product(m[i].begin(),m[i].end(),v.begin(),0)) return {};
        int d=0;
        for (int x:v) d=gcd(d,x);
        if (v[3]<0) d=-d;
        for (int& x:v) x/=d;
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
    throw logic_error("uncertified lower rank");
}

int main() {
    Row perm{0,1,2};
    while (next_permutation(perm.begin(),perm.end())) permutations.push_back(perm);
    set<Form> rays;
    int maximum=0;
    for (int distinct=3;distinct<=5;++distinct) {
        int words=0,systems=0,valid=0;
        for (int code=0;code<3125;++code) {
            Word word{};
            int n=code;
            bool spaced=true;
            for (int i=0;i<5;++i) {
                word[i]=n%5;
                n/=5;
                for (int j=max(0,i-2);j<i;++j) if (word[j]==word[i]) spaced=false;
            }
            if (!spaced || int(set<int>(word.begin(),word.end()).size())!=distinct) continue;
            ++words;
            for (int u=0;u<25;++u) for (int v=u+1;v<25;++v) {
                int a=u/5,b=u%5,c=v/5,d=v%5;
                if (a==b || c==d || a==c || b==d || (a==d && b==c)) continue;
                ++systems;
                Form r=direction({equation(word,a,b,0),equation(word,a,b,1),
                                  equation(word,c,d,0),equation(word,c,d,1)});
                auto [x,y,p,q]=r;
                if (!q || p<0 || p>q) continue;
                ++valid;
                rays.insert(r);
                maximum=max(maximum,x+y-3*min({x,y,-4*(p+q)}));
            }
        }
        cout << distinct << " labels: " << words << " words, " << systems
             << " systems, " << valid << " admissible directions with repetition\n";
    }
    cout << rays.size() << " unique directions, maximum mass " << maximum << '\n';
    if (maximum>36) throw logic_error("mass bound exceeded");
}
