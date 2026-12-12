type Z=i128;
fn dyadic(n:Z)->Z {
    let mut j=1;
    while j<n {j*=2;}
    j
}
fn coefficients([x,y,z]:[Z;3])->[Z;3] {[-x-y-z,x*y+x*z+y*z,-x*y*z]}
fn shift([a,b,c]:[Z;3],j:Z)->[Z;3] {
    [a+3*j,b+2*a*j+3*j*j,c+b*j+a*j*j+j*j*j]
}
fn check(m:Z,s:Z) {
    // Use twice the input denominator so u/G is integral even when G=2.
    let d=2*m;
    let u=d/s;
    let mut branches=[0;4];
    let (mut total,mut thin,mut zero,mut misses,mut reflected)=(0i64,0,0,0,0);
    for i in -2*m+1..2*m {
        for j in i+1..2*m {
            for k in j+1..2*m {
                total+=1;
                let (mut x,mut y,mut z)=(2*i,2*j,2*k);
                let turn=y-x>z-y;
                if turn {(x,y,z)=(-z,-y,-x);}
                let roots=[x,y,z];
                let [a,b,c]=coefficients(roots);
                let disc=a*a*b*b-4*b.pow(3)-4*a.pow(3)*c-27*c*c+18*a*b*c;
                let left=-shift([a,b,c],-2*d)[2];
                let right=shift([a,b,c],2*d)[2];
                let g=y-x;
                let h=z-x;
                let w2=(g*h*(z-y)).pow(2)*roots.map(|v|4*d*d-v*v).iter().product::<Z>();
                assert_eq!(w2,disc*left*right);
                if w2*s.pow(4)>d.pow(12) {continue}
                thin+=1;
                zero+=(a==0) as i64;
                reflected+=turn as i64;
                // Columns are bounds in the integer root coordinates.
                let plain=|center| (0,center,d,d*d,d*u*u,d*u*u);
                let (branch,center,aw,bw,cw,tighter)=if h<d {
                    if left.min(right)<=u*u*d {
                        plain(if left<right {-2*d} else {2*d})
                    } else {
                        let mut span=d;
                        while span/2>=h && (span/2).pow(3)>=u*d*d {span/=2;}
                        let r=u*d*d/(span*span);
                        assert_eq!(r*span*span,u*d*d);
                        assert!(g<=8*r);
                        (1,x.div_euclid(r)*r,span,span*r,span*r*r,span*r*r)
                    }
                } else if right<=u*u*d {
                    plain(2*d)
                } else if x+2*d>=g {
                    let r=dyadic(g.max(u));
                    assert!(g*(x+2*d)<=2*u*d);
                    (2,x.div_euclid(r)*r,d,d*r,d*r*r,d*r*r)
                } else {
                    let big=dyadic(g.max(u));
                    let r=u*d/big;
                    assert_eq!(r*big,u*d);
                    (3,-2*d,d,d*big,d*r*r,d*r.min(big).pow(2))
                };
                branches[branch]+=1;
                let moved=shift([a,b,c],center);
                assert_eq!(moved,coefficients(roots.map(|v|v-center)));
                let [aa,bb,cc]=moved.map(Z::abs);
                assert!(aa<=64*aw && bb<=128*bw && cc<=256*cw);
                assert!(cc<=256*tighter);
                misses+=(16*aa>aw || 16*bb>bw || 16*cc>cw) as i64;
            }
        }
    }
    assert_eq!(total as Z,(4*m-1)*(4*m-2)*(4*m-3)/6);
    assert_eq!(thin,branches.iter().sum::<i64>());
    assert!(misses>0);
    println!("m={m} s={s} total={total} thin={thin} branches={branches:?} zero_trace={zero} reflected={reflected} misses=0 narrow={misses}");
}
fn powers() {
    // Exponents of p in the upper bounds, with a common denominator.
    let d=66*20000;
    let k=d/20000;
    let beta=37*d/40;
    let theta=d/22;
    let eta=d/125;
    let alpha=d/33;
    let costs=[3*d-11*beta/10,2*d-beta/2,3*d/2,
               d+7*eta+beta+k,d+7*theta+alpha+k,
               2*d-alpha/2,2*d-theta+alpha+k];
    for e in costs {assert!(67*(2*d-e)>d);}
    assert_eq!(d/2+10*theta,d-theta);
    assert!(d/2+42*theta>d-theta);
    assert!(d+7*theta+beta+k>2*d);
    assert!(2*d-eta+alpha+k>2*d);
    println!("denominator={d} costs={costs:?} margin_numerator={} margin_denominator={} controls_failed=3",
             67*(2*d-costs.iter().max().unwrap())-d,67*d);
}
fn main() {
    powers();
    for m in [16,32,64] {for s in [2,4,8,16] {check(m,s);}}
}
