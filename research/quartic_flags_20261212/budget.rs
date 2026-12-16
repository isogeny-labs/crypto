type Z = i128;
fn main() {
    // Common denominator for exponents of p and log p.
    const D: Z = 9*22*55*1_000_000_000;
    let theta = D/22;
    let alpha = 6*theta/5;
    let aux = D/100000;
    let cap = D/10000;
    let lo = theta-8*alpha/11-cap-9*aux/10;
    let min_prime = 18*lo/100;
    let max_prime = 216*theta/1000;
    assert!(lo>0 && min_prime>aux && max_prime<D/100);
    assert!(theta>D/100 && 1000*max_prime==216*theta);
    assert_eq!(D/2+10*theta,D-theta);
    assert_eq!(80*D/11-6*D,2*D-8*D/11);
    assert_eq!(2*D-8*D/11-D,3*D/11);
    let target=2*D-theta;
    let beta=19*D/20;
    let short=D/2000;
    let savings = [
        target-(3*D-277*beta/250),target-(2*D-beta/2),
        target-3*D/2,target-(D+7*short+beta),
        target-(D+7*theta+alpha),8*alpha/9-theta,
        D-theta-14*alpha/11
    ];
    assert_eq!(savings[5]*15,theta);
    assert!(savings.iter().all(|&x|x>0) && alpha<D/12);
    println!("denominator={D} low_scale={lo} separation={} upper_slack={}",min_prime-aux,D/100-max_prime);
    println!("power_slacks={savings:?}");
    let b=9*D/10;
    let mean=b-2*D;
    let error=8*D-10*b-D;
    let wrong=10*D-10*b-D;
    assert!(mean< -D && error< -D && wrong>= -D);
    assert!(4*(D-b)>D/4);
    println!("flag_mean={mean} flag_error={error} pair_error={wrong}");
    for w in [0,D/4,D/2,3*D/4,D] {
        let gain=w-w*w/D;
        assert_eq!(D/4-gain,(w-D/2).pow(2)/D);
        assert_eq!(gain==D/4,w==D/2);
        let y=(D-gain)/11;
        assert_eq!(10*y,D-gain-y);
        assert!(y>0); // Single bin at p^(1/22) would overshoot.
        if w==D/2 {
            assert_eq!(10*y,15*D/22);
            assert!(10*y<9*D/10);
        }
        println!("weight={w} gain={gain} log_scale={y} log_cost={}",10*y);
    }
}
