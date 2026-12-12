#include "degree.hpp"
using namespace graph;

int main() {
    header();
    panel([](const Curve& c){
        for (bool output:{false,true}) {
            List common;
            for (int form=0;form<5;++form) {
                Chart chart(form==4,false,output);
                List F=chart.equations(c,form);
                Result first;
                for (int rev=0;rev<2;++rev) {
                    if (rev) std::reverse(F.begin(),F.end());
                    Matrix matrix(F,chart.n);
                    auto r=matrix.solve();
                    if (r.sd) {
                        bool rejected=false;
                        try { matrix.obstruction(r.sd+1,r.missing); }
                        catch (const std::runtime_error& error) {
                            rejected=std::string(error.what())=="prior pivot";
                        }
                        check(rejected,"accepted false lower bound");
                        List damaged=r.basis;
                        damaged.back().add(0,1);
                        check(!complete(damaged,F),"accepted changed basis");
                    }
                    record(c,0,"double",output?"output":"aux",form,rev,chart,F,r);
                    if (rev) {
                        check(first.sd==r.sd,"order discrepancy");
                        agree(first.basis,r.basis);
                    } else first=r;
                    if (form==4 && !output && r.sd) {
                        List projected;
                        for (auto& g:r.basis) if (g.lm()<chart.m.lm()) projected.push_back(g);
                        agree(common,projected);
                    }
                    if (form<4 && r.sd) {
                        if (common.empty()) common=r.basis;
                        agree(common,r.basis);
                    }
                }
            }
        }
    });
}
