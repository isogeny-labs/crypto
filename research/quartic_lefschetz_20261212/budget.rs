type Z=i128;
// Every quotient below is exact. Report in units 1/D.
const D:Z=9*77*1_000_000_000_000;
fn div(a:Z,b:Z)->Z {assert_eq!(a%b,0);a/b}
fn main(){
    let g=div(D,9);
    let slope=div(79*D,90);
    let a=div(63*D,500);
    let b=div(43*D,50);
    let eta=div(D,10000);
    let small=div(D,100);
    let long=div(D,22);
    let y=g-div(a*slope,D);
    let delta=div(D,2500);
    let min=div(D,12)-11*delta;
    let max=div(D,12)+11*delta;
    assert!(min>78*D/1000 && max<89*D/1000);
    assert!(y>0 && div(89*g,1000)<small && small<long);
    assert!(div(g,11)>small);
    println!("den={D} Y_min={y} prime_upper={} eleven_excess={}",div(89*g,1000),div(g,11)-small);
    let p=[5*D-g,4*D+8*g,7*D/2+10*g];
    let tau=[D-slope,8*slope-7*D,10*slope-7*D];
    assert_eq!(p[0],p[1]);assert!(p[2]<p[0]);
    assert_eq!(tau.iter().min(),Some(&div(D,45)));
    assert!(4*D+10*g>p[0]);
    assert_eq!(4*D+10*div(D,11),5*D-div(D,11));
    println!("curve_powers={p:?} shell_surpluses={tau:?}");
    let split=div(D,140);
    let fallback=div(13*D,140);
    assert_eq!(D/10-split,fallback);
    assert_eq!(div(D,11)+div(3*split,11),fallback);
    assert!(g>D/10 && fallback>div(D,11));
    let rho=31*D/100;
    for k in 1..=3 {
        assert!(k*rho<D);
        assert!(k*(k+1)*rho/2<k*D);
    }
    assert!(3*D-div(b*123,100)>2*D-g);
    assert!(D-4*a<D/2);
    for (gain,alpha,beta,moment) in [(g,a,b,131),(fallback,11*D/100,89*D/100,123)] {
        let target=2*D-gain;
        let slack=[
            target-(3*D-div(beta*moment,100)),
            target-(5*D/2-div(beta*277,250)),
            target-(2*D-beta/2),target-3*D/2,
            target-(D+7*eta+beta),target-(D+7*long+alpha),
            target-(D+7*small+alpha),
            target-(2*D-div(8*alpha,9)),
            D-4*alpha-49*D/100,D/2-2*alpha,D-6*alpha,
        ];
        assert!(slack.iter().all(|&s|s>0));
        println!("gain={gain} margins={slack:?}");
    }
}
