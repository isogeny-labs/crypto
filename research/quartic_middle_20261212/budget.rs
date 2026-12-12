type Z=i128;
const D:Z=9*11*7*1_000_000_000_000;
fn div(a:Z,b:Z)->Z {assert_eq!(a%b,0);a/b}
fn moment(r:Z)->Z {
    // Independently count exponents by blocks and assign each distance
    // to its largest gap on each of the 24 ordered simplices.
    let mut block=[0;16];
    let mut worst=D;
    for mask in 1usize..15 {
        let mut i=0;
        while i<4 {
            if mask>>i&1==0 {i+=1;continue;}
            let start=i;
            while i<4 && mask>>i&1==1 {i+=1;}
            let k=(i-start) as Z;
            block[mask]+=if start==0 || i==4 {div(k*(D+k*r),2)} else {div(k*(k+1)*r,2)};
        }
        worst=worst.min(D*mask.count_ones() as Z-block[mask]);
    }
    let mut orders=0;
    let mut seen=[false;16];
    for i in 0..256 {
        let perm:[usize;4]=std::array::from_fn(|j|(i>>(2*j))&3);
        if perm.iter().fold(0,|s,&a|s|(1<<a))!=15 {continue;}
        orders+=1;
        let mut power=[0;4];
        for a in 0..4 {for b in a+1..=4 {
            if a==0 && b==4 {continue;}
            let pos=perm.iter().rposition(|&j|a<=j && j<b).unwrap();
            power[pos]+=if a==0 || b==4 {div(D+r,2)} else {r};
        }}
        let mut s=0;
        for j in 0..3 {
            s|=1<<perm[j];seen[s]=true;
            assert_eq!(power[..=j].iter().sum::<Z>(),block[s]);
        }
    }
    assert_eq!(orders,24);
    assert!(seen[1..15].iter().all(|&x|x));
    worst
}
fn main(){
    let saving=div(3*D,22);
    let alpha=77*D/500;
    let beta=43*D/50;
    let eta=D/10000;
    let slope=7*D/8;
    let mean=21*D/10;
    let cost=21*D/5;
    let short=D/100;
    let long=div(D,22);
    let y=saving-div(slope*alpha,D);
    assert!(y>0 && saving-div(9*alpha,10)<0);
    assert!(div(D,14)-13*D/10000>69*D/1000);
    assert!(div(D,14)+13*D/10000<73*D/1000);
    assert!(div(73*saving,1000)<short && short<long);
    let p=[5*D-saving,4*D+6*saving,7*D/2+10*saving];
    let tau=[mean-slope-D,6*slope-cost-D,10*slope-cost-D];
    assert_eq!(p[0],p[2]);
    assert_eq!(p[0]-p[1],long);
    assert_eq!(tau.iter().min(),Some(&(D/20)));
    for t in tau {
        assert!(div(t*alpha,D)>0);
    }
    assert!(4*D+7*saving>p[0]);
    println!("den={D} min_product={y} prime_ceiling={} first_slack={long}",div(73*saving,1000));
    println!("curve={p:?} shell_surplus={tau:?}");
    let rho=33*D/100;
    let margin=moment(rho);
    assert!(margin>0);assert_eq!(moment(div(D,3)),0);
    let target=2*D-saving;
    let margins=[target-(3*D-div(beta*133,100)),
        target-(5*D/2-div(beta*277,250)),target-(2*D-beta/2),target-3*D/2,
        target-(D+7*eta+beta),target-(D+7*short+alpha),target-(D+7*long+alpha),
        div(8*alpha,9)-saving,D-4*alpha-37*D/100,D/2-2*alpha,D-6*alpha];
    assert!(margins.iter().all(|&x|x>0));
    assert!(D-4*alpha<41*D/100);
    assert!(3*D-div(beta*131,100)>target);
    println!("gap_margin={margin} margins={margins:?}");
}
