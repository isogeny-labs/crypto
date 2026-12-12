type Z=i128;
const Q: [Z;6]=[7,11,13,17,19,23];

fn weights() {
    let den=Q.iter().product::<Z>();
    let mut expanded=vec![(1,64)];
    for q in Q {
        let next=expanded.iter().map(|&(d,w)| (d*q,w/2)).collect::<Vec<_>>();
        expanded.extend(next);
    }
    for cap in [100,2000,den] {
        let mut r=[0;3];
        let mut v=[0;3];
        let mut count=0;
        for mask in 0usize..64 {
            let d=(0..6).filter(|i|mask>>i&1==1).map(|i| Q[i]).product::<Z>();
            if d>cap {continue;}
            let size=den/d;
            let k=mask.count_ones();
            count+=1;
            for i in 0..3 {
                let w=4096_i128>>(i as u32*k);
                r[i]+=size*w;
                v[i]+=size*(1<<k)*w*w;
            }
        }
        let opt=expanded.iter().filter(|(d,_)|*d<=cap).map(|(d,w)|den/d*w).sum::<Z>();
        assert_eq!(r[1],64*opt);
        if cap==den {assert_eq!(opt,Q.map(|q|2*q+1).iter().product::<Z>());}
        for j in 0..3 {
            let gap=opt*v[j]-64*r[j]*r[j];
            assert!(gap>=0);
            assert_eq!(gap==0,j==1);
        }
        println!("cap={cap} terms={count} optimum={opt}/{} response={r:?} variance={v:?}",64*den);
    }
}

fn scan() {
    let d=Q.iter().product::<Z>();
    let (mut crosses,mut single_fails)=(0,0);
    for code in 0usize..4096 {
        let a: [Z;6]=std::array::from_fn(|i| [0,1,2,8][(code>>(2*i))&3]*d/Q[i]);
        let total=a.iter().sum::<Z>();
        let charge=(0..6).filter(|&i| 8*a[i+1..].iter().sum::<Z>()<=d).map(|i|a[i]).sum::<Z>();
        let mut prefix=0;
        for &x in a.iter().rev() {
            prefix+=x;
            if 8*prefix>d {
                crosses+=1;
                single_fails+=usize::from(8*x<=d);
                break;
            }
        }
        assert_eq!(charge,prefix);
        assert_eq!(8*charge>d,8*total>d);
    }
    assert!(single_fails>0 && crosses<4096);
    println!("arrays=4096 crossings={crosses} last_only_failures={single_fails}");
}

fn exponents() {
    const D: Z=9*22*55*1_000_000_000;
    let theta=D/22;
    let alpha=6*theta/5;
    let z=D/100000;
    let low=theta-8*alpha/11-D/10000-9*z/10;
    let high=theta;
    assert!(18*low/100>z);
    for cutoff in [D/100,theta] {
        assert!(216*high/1000<cutoff);
        assert!(D/2000<cutoff);
        assert!(D+7*cutoff+alpha<2*D-theta);
    }
    let beta=19*D/20;
    assert!(3*D-277*beta/250<2*D-theta && beta/2>theta);
    assert!(D+7*D/2000+beta<2*D-theta);
    assert!(alpha<D/12 && 8*alpha/9-theta==theta/15);
    assert_eq!(D/2+10*theta,D-theta);
    assert_eq!(80*D/11-6*D,2*D-8*D/11);
    assert_eq!(2*D-8*D/11-D,3*D/11);
    assert!(D-theta-14*alpha/11>0);
    let b=9*D/10;
    assert!(b-2*D< -D && 8*D-10*b-D< -D);
    println!("den={D} scale_min={low} scale_max={high} lower_margin={} upper_margin={} boundary_margin={}",
        18*low/100-z,D/100-216*high/1000,8*alpha/9-theta);
    for density in [D/2,D] {
        let gain=density/2;
        let shift=(D-gain)/11;
        assert_eq!(D-gain-shift,10*shift);
        assert_eq!(10*shift,if density==D {5*D/11} else {15*D/22});
        let other=3*D/4-gain;
        let mismatch=D-other-shift-10*shift;
        assert_eq!(mismatch.abs(),D/4);
        println!("prime_density={density} gain={gain} log_shift={shift} log_cost={} wrong_balance={mismatch}",10*shift);
    }
}
fn main() {
    weights();
    scan();
    exponents();
}
