// Independent binary64 interval enclosure. Each real operation takes
// one step outwards. An inconclusive box must pass both children.
#include <algorithm>
#include <cassert>
#include <cmath>
#include <cfenv>
#include <iostream>
#include <limits>
using namespace std;
#ifdef NDEBUG
#error assertions required
#endif
double dn(double x){assert(isfinite(x));return nextafter(x,-INFINITY);}
double up(double x){assert(isfinite(x));return nextafter(x,INFINITY);}
struct I {
    double l,h;
    I(double x):l(x),h(x){}
    I(double x,double y):l(x),h(y){assert(l<=h);}
};
I operator+(I a,I b){return {dn(a.l+b.l),up(a.h+b.h)};}
I operator-(I a,I b){return {dn(a.l-b.h),up(a.h-b.l)};}
I operator*(I a,I b){
    if(a.l>=0&&b.l>=0)return {dn(a.l*b.l),up(a.h*b.h)};
    initializer_list<double> p={a.l*b.l,a.l*b.h,a.h*b.l,a.h*b.h};
    return {dn(min(p)),up(max(p))};
}
I operator/(I a,I b){
    assert(b.l>0);
    return a*I(dn(1/b.h),up(1/b.l));
}
I sq(I a){return a*a;}
I pos(I a){return {max(0.,a.l),max(0.,a.h)};}
I root(I a){assert(a.h>=0);return up(sqrt(a.h));}
I low(I x){return x.l;}
I high(I x){return x.h;}
I lesser(I a,I b){return {min(a.l,b.l),min(a.h,b.h)};}
I circle(I x,I z,I f,int count){
    I den=1-(sq(x)+sq(z)+sq(f)/count)/8;
    if(den.h<=0)return 3;
    return low(x/den.h);
}
const I n[]={2,I(109)/50,I(12)/5,3}, norm[]={2,I(5081)/2500,I(54)/25,3};
const int slope[]={63,662,1261,2813}, fixedTerm[]={62,49,91,647};
long leaves;
bool discard(double b,double B,double r,double R,int mode,double l,double u,double dl,double dh){
    if((5*I(B)).h<l||(2*I(b)+l).l>1||2*dl>u)return true;
    I a=low(1-I(B)-u),A=high(1-I(b)-l),S=high(1-2*I(b)*r-2*dl),T=high(I(B)*R+dh),L=high(I(u)-2*dl);
    I N=n[mode],m=norm[mode],t=root(u);
    if(S.h<=0)return true;
    I k=low(pos(1-(I(B)*R+L)/a)/S),j=low(pos(1-R*I(1)-L/b)/S);
    I x=low(sq(k)*S);
    I y=low(sq(pos(1-I(R)-lesser(L/b,root(lesser(2*u,2*sq(u)/b)))))/S);
    I z=max((pos(I(r)-root(R*lesser(u,sq(u)/(2*b))))/A).l,(b*sq(r)/(A*T)).l);
    I cap=high(2-z);
    if((4*sq(dl)-cap*T*lesser(sq(u),2*I(B)*u)).l>0)return true;
    if((y+z).l>2)return true;
    if(b<.1){
        I e=root((2-y-z)*lesser(u,sq(u)/b));
        y=max(y.l,(sq(pos(1-I(R)-e))/S).l);
    }
    I gain=0;
    I p=k/a-sq(k),q=j/b-sq(j);
    if(b>=.1&&p.l>=0&&q.l>=0){
        x=low(sq(k)*(S+2*L));
        y=low(sq(j)*(S+2*L));
        gain=low(2*L*lesser(p+q,lesser(p+sq(j),q+sq(k))));
    }
    I D=low(a*x+I(b)*y+lesser(a,b)*gain+(1-I(u))*z+(N-2));
    I err=12,f=0,g=0;
    int count=mode?5:4;
    for(int i=0;i<11;i++){
        if((x+f).l>cap.h||(y+g).l>cap.h)return true;
        I C=high(2-gain*(1+(3*sq(lesser(x,y))+sq(z))/8)-circle(x,z,f,count)-circle(y,z,g,count));
        if(C.h<0)return true;
        I M=high(C-C*C*C/250);
        I upper=m*lesser(S*M+2*T*cap,M+2*T*pos(cap-M));
        if(mode==0&&(26*T-S*C).l>=0)
            upper=lesser(upper,(2-sq(cap)/32)*(S*C+2*T*cap));
        I H=root(upper);
        if(D.l>(H+t*err).h)return true;
        I h=low(pos(D-t*err)),P=low(pos(N-H-t*err));
        I W=low(pos(sq(h)/m-pos(S-T)*M)/T);
        I rem=high(2*count-W-P/A);
        if(rem.h<0)return true;
        err=lesser(err,root((slope[mode]*(N-h)+fixedTerm[mode])*rem/1000));
        if(D.l>(H+t*err).h)return true;
        f=low(pos(P-B*(cap-y))/A);
        g=low(pos(P-A*(cap-x))/B);
    }
    return false;
}
void cover(I box[],int depth,int mode){
    auto [b,B]=box[0];auto [r,R]=box[1];auto [l,u]=box[2];auto [i,j]=box[3];
    if(discard(b,B,r,R,mode,l,u,i,j)){leaves++;return;}
    double width[]={2*(B-b),R-r,.5*(u-l),1.2*(j-i)};
    int k=max_element(width,width+4)-width;
    I x=box[k];double mid=(x.l+x.h)/2;
    if(depth>130||mid<=x.l||mid>=x.h){
        cerr<<"unresolved "<<b<<" "<<r<<" "<<l<<" "<<i<<endl;exit(1);
    }
    box[k]={x.l,mid};cover(box,depth+1,mode);
    box[k]={mid,x.h};cover(box,depth+1,mode);
    box[k]=x;
}
int main(){
    static_assert(numeric_limits<double>::is_iec559);
    assert(fegetround()==FE_TONEAREST);
    I box[]={{dn(.002),up(.495)},{0,1},{dn(.01),up(.0144)},{0,up(.0072)}};
    for(int mode:{3,2,1,0}){
        leaves=0;cover(box,0,mode);
        cout<<"mode "<<mode<<" passed "<<leaves<<" interval boxes"<<endl;
    }
}
