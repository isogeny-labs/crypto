type Z = i64;
type Mat = [[Z; 3]; 3];

fn prime(p: Z) -> bool {
    p >= 2 && (2..).take_while(|x| x*x<=p).all(|x| p%x!=0)
}
fn gcd(mut a: Z, mut b: Z) -> Z {
    while b!=0 { (a,b)=(b,a%b); }
    a.abs()
}
fn h([a,b,c,d]: [Z;4], [w,x,y,z]: [Z;4]) -> [Z;4] {
    [a*w-b*x-c*y-d*z, a*x+b*w+c*z-d*y,
     a*y-b*z+c*w+d*x, a*z+b*y-c*x+d*w]
}
fn tr(m: Mat) -> Mat {
    std::array::from_fn(|i| m.map(|r| r[i]))
}
fn mul(m: Mat,n: Mat) -> Mat {
    m.map(|r| tr(n).map(|s| (0..3).map(|i| r[i]*s[i]).sum()))
}
fn unit(x: Z) -> Mat { [[x,0,0],[0,x,0],[0,0,x]] }

fn rotation(q: [Z;4], l: Z) -> Mat {
    let [a,b,c,d]=q;
    let n=[
        [l-2*(c*c+d*d),2*(b*c-a*d),2*(b*d+a*c)],
        [2*(b*c+a*d),l-2*(b*b+d*d),2*(c*d-a*b)],
        [2*(b*d-a*c),2*(c*d+a*b),l-2*(b*b+c*c)]
    ];
    for (i,col) in tr(n).into_iter().enumerate() {
        let mut e=[0;4];
        e[i+1]=1;
        assert_eq!(h(h(q,e),[a,-b,-c,-d]),[0,col[0],col[1],col[2]]);
    }
    assert_eq!(mul(n,tr(n)),unit(l*l));
    let mut minor_gcd=0;
    let mut det=0;
    for i in 0..3 {
        for j in 0..3 {
            let minor=n[(i+1)%3][(j+1)%3]*n[(i+2)%3][(j+2)%3]
                     -n[(i+1)%3][(j+2)%3]*n[(i+2)%3][(j+1)%3];
            if i==0 { det+=n[i][j]*minor; }
            minor_gcd=gcd(minor_gcd,minor);
        }
    }
    assert_eq!(n.into_iter().flatten().fold(0,gcd),1);
    assert_eq!((minor_gcd,det),(l,l*l*l));
    n
}

fn witness(m: Mat,p: Z) -> bool {
    for (i,col) in tr(m).into_iter().enumerate() {
        if col.iter().any(|x| x%p==0) { continue; }
        let mut d=unit(0);
        d[i][i]=1;
        let y=mul(mul(m,d),tr(m));
        for j in 0..3 {
            for k in 0..3 {
                assert_eq!(y[j][k],col[j]*col[k]);
                assert_ne!(y[j][k]%p,0);
            }
        }
        return true;
    }
    false
}

fn word(n: Mat,p: Z) -> usize {
    if witness(n,p) { return 1; }
    for perm in [[0,1,2],[0,2,1],[1,0,2],[1,2,0],[2,0,1],[2,1,0]] {
        let pn=perm.map(|i| n[i]);
        if witness(mul(n,pn),p) { return 2; }
    }
    0
}

fn main() {
    let mut even=0;
    let mut vanish=[0;3];
    for code in 0..64 {
        let odd=[code%4==0,code/4%4==0,code/16==0];
        let k=odd.iter().filter(|&&x| x).count();
        if k%2==0 { even+=1; }
        if k==2 { vanish[odd.iter().position(|&x| !x).unwrap()]+=1; }
    }
    assert_eq!((even,vanish),(36,[3,3,3]));
    let degree=3*even/4;
    assert_eq!(degree,27);
    println!("even={even} vanishing_by_omitted_factor={vanish:?} degree_per_sheet={degree}");
    let mut total=[0;4];
    for l in (3..=127).filter(|&l| prime(l)) {
        let mut counts=[0;4];
        let mut plane=false;
        let r=(1..).find(|x| x*x>l).unwrap()-1;
        for a in -r..=r { for b in -r..=r { for c in -r..=r {
            let left=l-a*a-b*b-c*c;
            if left<0 {continue;}
            for d in -r..=r {
                if left!=d*d {continue;}
                let q=[a,b,c,d];
                plane|=q.iter().filter(|&&x| x!=0).count()==2;
                let n=rotation(q,l);
                counts[0]+=1;
                for p in (l+1..=149).filter(|&p| prime(p)) {
                    let k=word(n,p);
                    assert!(k>0);
                    counts[k]+=1;
                }
                if l>3 && word(n,3)==0 {counts[3]+=1;}
            }
        }}}
        assert_eq!(counts[0],8*(1+l));
        assert_eq!(plane,l%4==1);
        println!("l={l} signed={} one={} two={} fail_at_3={}",counts[0],counts[1],counts[2],counts[3]);
        for i in 0..4 {total[i]+=counts[i];}
    }
    assert!(total[2]>0 && total[3]>0);
    println!("totals signed={} one={} two={} fail_at_3={}",total[0],total[1],total[2],total[3]);
}
