pub mod ideals;
use ideals::*;
type E=[Z;3];
fn mul(c:Case,x:E,y:E)->E {
    let mut t=[0;5];
    for i in 0..3 {for j in 0..3 {t[i+j]+=x[i]*y[j];}}
    for j in (3..=4).rev(){
        t[j-1]-=c.a*t[j];
        t[j-2]-=(c.b-3*c.p)*t[j];
        t[j-3]-=(c.c-2*c.p*c.a)*t[j];
    }
    [t[0],t[1],t[2]]
}
fn adj(c:Case,u:E)->Option<(Z,E)> {
    let [x,y,z]=std::array::from_fn(|i|{let mut f=[0;3];f[i]=1;mul(c,u,f)});
    let tr=x[0]+y[1]+z[2];
    let sum=x[0]*y[1]+y[1]*z[2]+x[0]*z[2]-x[1]*y[0]-x[2]*z[0]-y[2]*z[1];
    if tr<=0 || sum<=0 {return None;}
    let v=[y[1]*z[2]-z[1]*y[2],z[1]*x[2]-x[1]*z[2],x[1]*y[2]-y[1]*x[2]];
    let [l,0,0]=mul(c,u,v) else{unreachable!()};
    (l>0).then_some((l,v))
}
fn form(c:Case,v:E)->Mat{
    let g=c.gram();
    std::array::from_fn(|i|{
        let mut e=[0;3];e[i%3]=1;
        let m=mul(c,v,e);
        std::array::from_fn(|j|(0..3).map(|k|m[k]*g[i/3*3+k][j]).sum())
    })
}
fn test(c:Case,l:Z,r:Z,v:E,keys:&[Prime])->bool{
    let gv=form(c,v);
    let disc=det(c.gram(),6);
    let w=if l==1 {0}else{(r+c.p*inverse(r,l))%l};
    let ev=[1,w,w*w,r,r*w,r*w*w];
    for &(left,right) in keys.iter().map(|&k|(UNIT,k)).chain(keys.iter().skip(1).take(usize::from(c.p==5)).map(|&k|(k,UNIT))).collect::<Vec<_>>().iter(){
        let (n,mut b)=c.basis(left,right);
        if l>1 {
            let i=(0..6).find(|&j|dot(&b[j],&ev)%l!=0).unwrap();
            let inv=inverse(dot(&b[i],&ev),l);
            for j in 0..6 {
                if i==j {continue;}
                let t=(dot(&b[j],&ev)*inv).rem_euclid(l);
                for k in 0..6 {b[j][k]-=t*b[i][k];}
            }
            for k in 0..6 {b[i][k]*=l;}
        }
        let g=rescale(&gv,&b,n).map(|x|x.map(|z|{assert_eq!(z%l,0);z/l}));
        let (small,_)=reduce(g,b);
        assert_eq!(det(small,6),disc);
        if collision(&small,disc){return false;}
    }
    true
}
fn run(p:Z,id:Z,selected:&[Z]) {
    let c=cases(p).into_iter().find(|v|v.id==id).unwrap();
    let keys:Vec<_>=c.primes().into_iter().filter(|t|selected.contains(&t.l)).collect();
    assert_eq!(keys.len(),selected.len());
    for m in 1..=24_i128 {
        for x in -m..=m {for y in -m..=m {for z in -m..=m {
            if x.abs().max(y.abs()).max(z.abs())!=m {continue;}
            let u=[x,y,z];
            let Some((l,v))=adj(c,u) else {continue;};
            if l>997 || l==p || (l>1 && selected.contains(&l)) || (2..=l.isqrt()).any(|j|l%j==0) {continue;}
            for r in 1..=l {
                if l>1 {
                    if r==l || c.f(r)%l!=0 || (r*r-p)%l==0 {continue;}
                    let w=(r+p*inverse(r,l))%l;
                    if (x+y*w+z*w*w)%l!=0 {continue;}
                }
                if test(c,l,r,v,&keys){
                    println!("p={p} id={id} u={u:?} v={v:?} norm={l} root={r} originals={selected:?}");
                    return;
                }
                break;
            }
        }}}
    }
    println!("p={p} id={id} no certificate");
}
fn main(){
    run(5,100,&[1,29]);
    run(7,105,&[1]);
    run(11,656,&[1,29,41,97]);
}
