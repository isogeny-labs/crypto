#include <algorithm>
#include <array>
#include <iostream>
#include <map>
#include <sstream>
#include <stdexcept>
#include <vector>
using namespace std;
using Point=vector<int>;
using Family=vector<string>;
using Pair=pair<Family,Family>;
using Row=array<long long,6>;
map<Pair,int> types;
struct Case {
    Point mod;
    vector<Point> letters;
    Point x,y;
    Pair lists;
} cases[20];

Point read_point(istringstream& in) {
    string s;
    in>>s;
    if(s.empty() || s.front()!='(' || s.back()!=')') throw logic_error("point");
    replace(s.begin(),s.end(),',',' ');
    istringstream data(s.substr(1,s.size()-2));
    Point v;
    for(int x;data>>x;) v.push_back(x);
    return v;
}
void read_cases() {
    string line;
    getline(cin,line);
    for(int i=1;i<=19;++i) {
        auto& c=cases[i];
        getline(cin,line);
        istringstream rows(line);
        int lo,hi;
        rows>>lo>>hi;
        string s;
        while(rows>>s && s!="|") c.lists.first.push_back(s);
        while(rows>>s && s!="dim") c.lists.second.push_back(s);
        getline(cin,line);
        istringstream data(line);
        int id=0;
        data>>s>>id>>s;
        if(id!=i) throw logic_error("id");
        c.mod=read_point(data);
        data>>s;
        for(int j=0;j<6;++j) c.letters.push_back(read_point(data));
        data>>s;
        c.x=read_point(data);c.y=read_point(data);
        string p="012345";
        do {
            Pair pair=c.lists;
            for(auto f:{&pair.first,&pair.second}) {
                for(auto& word:*f) {
                    for(char& ch:word) ch=p[ch-'0'];
                    sort(word.begin(),word.end());
                }
                sort(f->begin(),f->end());
            }
            if(types.emplace(pair,i).first->second!=i) throw logic_error("two labels");
        } while(next_permutation(p.begin(),p.end()));
    }
}
struct Fiber {
    Family words;
    array<int,3> profile{};
    Row basis[6]{};
    int rank=0;
    void add(int a,int b,int c) {
        words.push_back(to_string(a)+to_string(b)+to_string(c));
        ++profile[(a==b)+(b==c)];
        Row r{};
        ++r[a];++r[b];++r[c];
        for(int i=0;i<6;++i) if(r[i]) {
            if(!basis[i][i]) {basis[i]=r;++rank;return;}
            long long v=r[i];
            for(int j=i;j<6;++j) r[j]=(r[j]*basis[i][i]-v*basis[i][j])%2147483647;
        }
    }
};
int residue(int x,int n) {return (x%n+n)%n;}
// m=0 retains the free coordinate, slope=0 retains the full finite group.
void inspect(int id,int m=0,int t=0,int slope=0) {
    const auto& c=cases[id];
    auto reduce=[&](Point v) {
        if(m) {
            int y=residue(v.back(),m);
            if(t) v[0]+=t*((v.back()-y)/m);
            v.back()=y;
        }
        if(slope) {v[1]-=slope*v[0];v[0]=0;}
        for(size_t i=0;i<v.size();++i) if(c.mod[i]) v[i]=residue(v[i],c.mod[i]);
        return v;
    };
    map<Point,Fiber> fibers;
    for(int a=0;a<6;++a) for(int b=a;b<6;++b) for(int h=b;h<6;++h) {
        Point v=c.letters[a];
        for(size_t i=0;i<v.size();++i) v[i]+=c.letters[b][i]+c.letters[h][i];
        fibers[reduce(v)].add(a,b,h);
    }
    if(fibers.at(reduce(c.x)).words!=c.lists.first || fibers.at(reduce(c.y)).words!=c.lists.second)
        throw logic_error("root");
    vector<int> labels;
    for(auto& [x,f]:fibers) for(auto& [y,g]:fibers)
        if(f.rank<g.rank && f.profile==g.profile) labels.push_back(types.at({f.words,g.words}));
    sort(labels.begin(),labels.end());
    if(!binary_search(labels.begin(),labels.end(),id)) throw logic_error("missing root");
    cout<<id;
    if(slope) cout<<" line "<<slope;
    if(c.mod.back()==0) cout<<" m "<<m<<" t "<<t;
    cout<<" |";
    for(int x:labels) cout<<" "<<x;
    cout<<"\n";
}
int main() {
    read_cases();
    for(int i=1;i<=19;++i) {
        inspect(i);
        if(i==18) {inspect(i,0,0,1);inspect(i,0,0,2);}
        auto& c=cases[i];
        if(c.mod.back()) continue;
        int lo=0,hi=0;
        for(auto& x:c.letters) {lo=min(lo,x.back());hi=max(hi,x.back());}
        int p=c.mod.size()==1?1:c.mod[0];
        for(int m=1;m<=3*(hi-lo);++m) for(int t=0;t<p;++t) {
            bool ok=i==1?(m>=5 || (m==4 && !t)):
                    i==10?(m>=4 || (m==2 && t==3) || (m==3 && t>=1 && t<=5)):
                    i==11?(m>=13 && m!=15):
                    (m>=16 && m!=18 && m!=21);
            if(ok) inspect(i,m,t);
        }
    }
}
