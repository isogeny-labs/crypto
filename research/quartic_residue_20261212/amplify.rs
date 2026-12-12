type Z=i128;
const PRIMES:[Z;12]=[5,7,11,13,17,19,23,29,31,37,41,43];
fn fact(k:usize)->Z {(1..=k as Z).product()}
fn subsets(t:[Z;12]) {
    let mut direct=[0;7];
    for mask in 0u32..4096 {
        let k=mask.count_ones() as usize;
        if k>6 {continue}
        let mut num=1;
        for i in 0..12 {num*=if mask>>i&1==1 {t[i]} else {PRIMES[i]};}
        direct[k]+=num;
    }
    // Coefficients of product (q + t_q X) have one common denominator.
    let mut dp=[0;7];
    dp[0]=1;
    for (i,q) in PRIMES.iter().enumerate() {
        for j in (1..=6).rev() {dp[j]=dp[j]*q+dp[j-1]*t[i];}
        dp[0]*=q;
    }
    assert_eq!(direct,dp);
    let mut different=0;
    for k in 1..=6 {
        // The unrestricted k-th power has denominator D^k. If D does
        // not divide the first numerator, one prime witnesses inequality.
        let witness=PRIMES.into_iter().find(|q|dp[1]%q!=0);
        if k>1 && witness.is_some() {
            let q=witness.unwrap();
            assert_ne!((dp[1]%q).pow(k as u32)%q,0);
            different+=1;
        } else {
            if k==1 {assert_eq!(dp[1],(0..12).map(|i|dp[0]/PRIMES[i]*t[i]).sum::<Z>());} else {assert_eq!(dp[1]%dp[0],0);}
            if k>1 {assert_eq!((dp[1]/dp[0]).pow(k as u32)*dp[0],fact(k)*dp[k]);}
        }
    }
    println!("trace={t:?} coefficients={dp:?} different={different}");
}
fn repeated() {
    let (mut pass,mut outside)=(0,0);
    for n in [32,64,128,256] {for negatives in [0,n/8] {
        let mut e=[0;9]; e[0]=1;
        for j in 0..n {
            let x=if j>=n-negatives {-1} else {1};
            for k in (1..=8).rev() {e[k]+=x*e[k-1];}
        }
        for k in 1..=8 {
            let s:Z=n-2*negatives;
            let distinct=fact(k)*e[k];
            let power=s.pow(k as u32);
            if 16*(k as Z).pow(2)*n<=s*s {
                assert!(2*distinct>=power && 2*distinct<=3*power);
                pass+=1;
            } else {outside+=1;}
            if negatives==0 {assert_eq!(distinct,(0..k).map(|i|n-i as Z).product::<Z>());}
        }
    }}
    let u=[1_i128,-1];
    let difference=u.iter().sum::<Z>().pow(2)-2*u[0]*u[1];
    assert_eq!(difference,2);
    println!("sufficient={pass} outside={outside} cancellation_difference={difference}");
}
fn ledger() {
    let degree=48_i64*48;
    let log_disc=600_000;
    let convexity=6_000_000;
    let length=40_000_000;
    let threshold=10_000_000_000_i64;
    assert!(degree*13*20<=log_disc && 9*log_disc<=convexity);
    assert!(length/4>convexity+4);
    // k log X <= (length+1) log p. Allow 6 log log X per factor.
    assert!(6*(length+1)*10<threshold);
    println!("degree={degree} disc={log_disc} convexity={convexity} length={length} A={threshold} Bessel_numerator={}",6*(length+1));
    let d=22*100*5*8*11*20_000_i64;
    for cutoff in [22,100] {
        let theta=d/cutoff;
        let a=6*theta/5;
        assert_eq!(5*a,6*theta);
        assert_eq!(8*(9*theta/8),9*theta);
        assert!(12*a<d && 8*a>9*theta);
        assert!(d+7*d/2000+19*d/20<2*d-theta);
        assert!(d+7*theta+a<2*d-theta);
        assert!(3*d-277*(19*d/20)/250<2*d-theta);
        for t in [0,a] {
            assert_eq!(t%11,0);
            let y=theta-8*t/11;
            assert!(y>0 && d/2-10*y-6*t>=2*t+y);
            assert!(2*t+y-t>=theta);
        }
        println!("cutoff={cutoff} d={d} min_band={} boundary_slack_times9={} old_slack=0 log_fallback={} log_final=1",
                 theta-8*a/11,8*a-9*theta,1+3);
    }
}
fn main() {
    subsets([3;12]);
    subsets(std::array::from_fn(|i|[1,-1][i%2]));
    subsets(std::array::from_fn(|i|[3,-1,0][i%3]));
    subsets([0;12]);
    repeated();
    ledger();
}
