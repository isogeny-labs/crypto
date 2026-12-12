mod ideals;
use ideals::*;
fn main(){
    for p in [5,7,11,13,17] {
        let mut csv=String::from("id,H,tried,retained_primes\n");
        let mut stats=[[0_usize;6];2];
        for c in cases(p){
            let g=c.gram();
            let disc=det(g,6);
            let mut reps=vec![];
            let mut tried=0;
            let s=&mut stats[(c.a%2) as usize];
            s[0]+=1;s[1]+=c.h;
            'next: for left in c.primes(){
                tried+=1;
                for &right in &reps {
                    let (n,b)=c.basis(left,right);
                    let (small,v)=reduce(rescale(&g,&b,n),b);
                    assert_eq!(small,rescale(&g,&v,n));
                    assert_eq!(det(small,6),disc);
                    s[2]+=1;
                    if collision(&small,disc){s[3]+=1;continue 'next;}
                }
                reps.push(left);
                if reps.len()>c.h {break;}
            }
            s[4]+=reps.len();
            s[5]+=usize::from(reps.len()>c.h);
            let keys=reps.iter().map(|r|r.l.to_string()).collect::<Vec<_>>().join(" ");
            csv.push_str(&format!("{},{},{tried},{keys}\n",c.id,c.h));
        }
        std::fs::write(format!("prime{p}.csv"),csv).unwrap();
        for (i,[total,h,checks,collisions,retained,yes]) in stats.into_iter().enumerate(){
            println!("p={p} parity={i}1 total={total} H_sum={h} pairs={checks} collisions={collisions} retained={retained} forced={yes}");
        }
    }
}
