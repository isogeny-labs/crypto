// Exact finite comparison and rational endpoints for the infinite tail.
#include "../color-limits/limits.hpp"
#include <iostream>
#include <string>
using namespace limits;
using Q=mpq_class;

Q ratio(Z a,Z b) {
    Q value(a,b);
    value.canonicalize();
    return value;
}
void require(bool ok) {
    if(!ok) throw std::logic_error("certificate failed");
}

// Bounds of #8190, evaluated with common denominator h^5, in units of 1/k!.
Q tail(int k,int p,int h,bool marked) {
    Z num=0;
    auto add=[&](int type,int gaps,Z coeff,int degree) {
        num+=planes(k,type)*(marked ? gaps : 1)*coeff*power(h,5-degree);
    };
    if(p==3) {
        for(int t:{0,1}) add(t,1,choose(k-3,3),3);
        add(2,1,choose(k-4,2),2);
    } else {
        add(244,4*k,2*choose(k-5,4),5);
        add(244,1,6*choose(k-5,3),4);
        add(246,4*k,choose(k-6,4),5);
        add(444,8,3*choose(k-6,2),4);
        for(int l:{3,4}) {
            int type=l==3 ? 446 : 448;
            add(type,4*l,2,2);
            add(type,4*l,2*l*choose(k-5,3),4);
        }
    }
    return ratio(num,power(h,5));
}
struct Ranking {
    std::map<Q,std::string,std::greater<Q>> scores;
    void add(Q value,std::string label) {
        scores[value]+=" "+label;
    }
    Q second() const {
        return scores.size()<2 ? Q(0) : std::next(scores.begin())->first;
    }
    void report(int k,bool marked) const {
        auto first=scores.begin(), next=std::next(first);
        require(first->second==" 2/2/2/1/1" && next->first>0);
        Q fraction=next->first/first->first;
        require(fraction<=(marked ? Q(40,81) : Q(4,5)));
        Q score=next->first/planes(k,448);
        std::cout<<next->second<<" scaled "<<score<<" ratio "<<fraction;
    }
};
Q automatic(int h,bool marked,int x);
// Independent walk expressions for both leading families.
Q walk(int e,int h,int d) {
    Z total=0;
    for(int i=0;2*i+d<=e;i++)
        total+=choose(e,i)*choose(e-i,i+d)*power(h-2,e-2*i-d);
    return ratio(total,power(h,e));
}
void check_formulas(int k) {
    int n=k-7;
    for(int h:{2,3}) {
        Group g{h,h==2 ? 2 : 1,h==3 ? 3 : 1,1};
        auto tables=g.calculate(k,2);
        Z den=power(h,k-3);
        for(bool marked:{false,true}) {
            Z num=0;
            for(auto& [j,v]:combine(k,tables)) num+=(marked ? j : 1)*v;
            if(h==2) {
                Q F=automatic(2,marked,0);
                F+=ratio(6,n)*(marked ? 3 : 1);
                if(marked) F+=3*walk(k-8,2,4)+ratio(36,n)*walk(k-7,2,3);
                F+=ratio(24,n*(n+1))*(Q(3,8)*(marked ? 8 : 1)*walk(k-6,2,2)
                    +Q(1,8)*(marked ? 2*k : 1)*walk(k-6,2,6));
                F+=ratio(48,n*(n+1)*(n+2))*walk(k-5,2,5)*(marked ? ratio(3*k,2) : Q(1));
                require(F==ratio(num,den*planes(k,448)));
            } else {
                Z block=0;
                for(auto& [j,v]:tables[448]) block+=(marked ? j : 1)*v;
                Q F=automatic(3,marked,0)+Q(4,243)*(
                    (marked ? 112 : 16)*walk(k-8,3,3)+(marked ? 16 : 4)*walk(k-8,3,6));
                require(F==ratio(block,den));
            }
        }
    }
}
void finite(int k) {
    check_formulas(k);
    Ranking a,w;
    std::cout<<"k "<<k<<" cutoffs";
    for(int p:{2,3}) {
        int h=2;
        while(tail(k,p,h,false)>=a.second() || tail(k,p,h,true)>=w.second()) {
            for(int b=h%2 ? 1 : 2;h%b==0;b*=2)
                for(int c=h%3 ? 1 : 3;h%c==0;c*=3)
                    for(int d=(h/b)%2 ? 1 : 2; d<=b && (h/b)%d==0;d*=2) {
                        Group g{h,b,c,d};
                        Z A=0,W=0;
                        for(auto& [j,x]:combine(k,g.calculate(k,p))) {
                            A+=x; W+=j*x;
                        }
                        std::string label=std::to_string(p);
                        for(int v:{h,b,c,d}) label+="/"+std::to_string(v);
                        Z den=power(h,k-3);
                        a.add(ratio(A,den),label);
                        w.add(ratio(W,den),label);
                    }
            h++;
        }
        std::cout<<" "<<h;
    }
    std::cout<<" A";
    a.report(k,false);
    std::cout<<" W";
    w.report(k,true);
    std::cout<<std::endl;
}
// Lower bound from automatic matches only. x = 26/(k-7).
Q automatic(int h,bool marked,int x) {
    Q base=ratio(marked ? 32*(h*h-1) : 2*(h-1)*(4*h-2),power(h,5));
    return base+ratio(16*x,26)*ratio(6*(h-1)*(marked ? 3 : 1),power(h,4));
}
// h=3 exactly, or envelope for all h>=4. x is 0 or 1.
Q upper(int h,bool marked,int x) {
    Q m=h==3 ? Q(1,135) : Q(27,3200);
    Q edge=h==3 ? Q(2,135) : Q(13,500);
    Q pair=h==3 ? Q(0) : 3*m;
    Q small=ratio(h-1,h*h);
    Q result=automatic(h,marked,x)+(8+ratio(96*x,26))*m*(marked ? 4 : 1);
    result+=ratio(24*x,26*27)*(pair*(marked ? 8 : 1)+edge*(marked ? 66 : 1));
    Q first=h==3 ? Q(1,10) : Q(1);
    result+=ratio(96*x,26*27*28)*small*(6+first*(marked ? 132 : 2));
    result.canonicalize();
    return result;
}
void endpoints() {
    std::vector<Z> coeff{1};
    for(int i=0;i<25;i++) {
        std::vector<Z> next(coeff.size()+2);
        for(size_t j=0;j<coeff.size();j++)
            for(int d=0;d<3;d++) next[j+d]+=coeff[j];
        coeff.swap(next);
    }
    Z peak=*std::max_element(coeff.begin(),coeff.end());
    require(10*peak<power(3,25));
    std::cout<<"ternary walk peak "<<peak<<"/"<<power(3,25)<<'\n';
    for(int x:{0,1}) for(bool marked:{false,true}) {
        Q limit=marked ? Q(40,81) : Q(4,5);
        Q u3=upper(3,marked,x),u4=upper(4,marked,x);
        require(u3<limit*automatic(2,marked,x));
        require(u4<automatic(3,marked,x));
        Q ternary=ratio(32,26*27)+ratio(288,26*27*28)+ratio(576,26*27*28*29);
        require(ternary<automatic(3,marked,0));
        std::cout<<"x "<<x<<(marked ? " W" : " A")<<" U3 "<<u3<<" U4 "<<u4<<'\n';
    }
}
int main() {
    endpoints();
    for(int k=8;k<=32;k++) finite(k);
}
