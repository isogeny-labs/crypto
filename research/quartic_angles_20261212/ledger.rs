fn main() {
    // Common denominator for exponents, including the old comparison.
    let d=22_i64*100*8*11*17*20_000;
    let beta=19*d/20;
    let eta=d/2000;
    let k=d/20000;
    assert_eq!(beta%250,0);
    assert!(18*27<2*250 && 9*(250+27)<10*250);
    for (cut,target) in [(22,23),(100,101)] {
        let theta=d/cut;
        let a=9*theta/8;
        assert_eq!(8*a,9*theta);
        assert!(12*a<d && eta<theta);
        let costs=[3*d-beta-27*beta/250,2*d-beta/2,3*d/2,
                   d+7*eta+beta+k,d+7*theta+a+k,2*d-8*a/9];
        assert!(costs.iter().all(|&x|x<=2*d-theta));
        let margin=(theta-k)*target-d;
        let old=8*theta/17;
        assert!(margin>0 && old*target<d);
        assert_eq!(17*old,8*theta);
        println!("cut=1/{cut} d={d} costs={costs:?} target=1/{target} margin={margin}/{} old_saving={old}",target*d);
        for rank_loss in [7,6] {
            let slope=rank_loss+2;
            for u in [0,a] {
                assert_eq!(u%11,0);
                let y=theta-slope*u/11;
                // Savings relative to p before dividing by the local mass.
                let main=2*u+y;
                let error=d/2-10*y-rank_loss*u;
                assert!(main>=theta+u && error>=main && y>eta);
                if cut==22 {assert_eq!(main,error);}
                let fixed=d/2-10*theta-rank_loss*u-u;
                let unweighted=theta-u;
                if u==a {
                    assert!(unweighted<theta);
                    if cut==22 {assert!(fixed<theta);}
                }
                println!("loss={rank_loss} u={u} y={y} main_net={} error_net={} fixed_net={fixed} unweighted_net={unweighted}",main-u,error-u);
            }
        }
    }
}
