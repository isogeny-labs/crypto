type Z=i128;
const D:Z=9*11*13*1_000_000_000_000;
fn div(a:Z,b:Z)->Z {assert_eq!(a%b,0);a/b}
fn gcd(mut a:Z,mut b:Z)->Z {while b!=0 {(a,b)=(b,a%b);}a}
fn pairs(){
    let p=[7i128,11,13,17,19,23,29,31];
    let set:Vec<_>=(0usize..256).filter(|m|m.count_ones()==3).collect();
    let prod=|m:usize,k:bool|p.iter().enumerate().filter(|(i,_)|m>>i&1!=0)
        .map(|(_,q)|if k {q*q-1} else {*q}).product::<Z>();
    let (mut same,mut other)=(0,0);
    for &a in &set {for &b in &set {
        let g=gcd(prod(a,false),prod(b,false)).pow(2);
        if a==b {same+=g;} else {other+=g;}
    }}
    let (mut s,mut t)=(0,0);
    for d in 0..256 {
        let n=set.iter().filter(|&&x|x&d==d).count() as Z;
        s+=prod(d,true)*n;t+=prod(d,true)*n*(n-1);
    }
    assert_eq!((s,t),(same,other));
    println!("gcd_squared diagonal={s} off_diagonal={t}");
}
fn main() {
    pairs();
    let g=D/8;
    let slope=div(25*D,32);
    let alpha=71*D/500;
    let beta=43*D/50;
    let eta=D/10000;
    let short=D/100;
    let long=div(D,22);
    let cost=17*D/4;
    let y=g-div(alpha*slope,D);
    let delta=div(D,6000);
    assert!(y>0 && div(D,13)-12*delta>74*D/1000 && div(D,13)+12*delta<795*D/10000);
    assert!(div(g*795,10000)<short && short<long && 12*short<g);
    let strip=div(2*D,3);
    let residual=D/2;
    assert_eq!(3*strip,2*D);
    assert!(3*residual>=2*strip && 4*residual>=2*D);
    assert!(div(15*strip,2)-D<=cost);
    assert_eq!(div(21*residual,2)-D,cost);
    let p=[5*D-g,4*D+7*g,7*D/2+10*g];
    let shell=[D-slope,7*slope-cost-D,10*slope-cost-D];
    assert_eq!(p[0],p[1]);assert!(p[0]>p[2]);
    assert_eq!(*shell.iter().min().unwrap(),div(7*D,32));
    assert!(4*D+8*g>p[0] && 7*slope-7*D<0);
    println!("den={D} min_Y={y} curve={p:?} shell={shell:?}");
    let target=2*D-g;
    let margin=[target-(3*D-div(beta*131,100)),
        target-(5*D/2-div(beta*277,250)),target-(2*D-beta/2),target-3*D/2,
        target-(D+7*eta+beta),target-(D+7*short+alpha),target-(D+7*long+alpha),
        div(8*alpha,9)-g,D-4*alpha-42*D/100,D/2-2*alpha,D-6*alpha];
    assert!(margin.iter().all(|&x|x>0));
    assert!(div(8*63*D,500*9)<g && D-4*alpha<49*D/100);
    println!("margins={margin:?}");
    let split=D/80;
    let old=div(D,9);
    let gain=old+div(split,45);
    assert!(g-split>gain && gain>old+D/5000);
    assert_eq!(gain,old+div(D,3600));
    assert!(div(8*63*D,500*9)>gain);
    println!("finite_split={gain} extra={}",gain-old);
}
