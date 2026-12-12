use super::field::{U,Field,digits};
use super::targets::Index;
use super::smooth::squarefree;

struct Table<'a> {
    f:&'a Field, sq:Vec<U>, low:Vec<u16>, high:Vec<u16>, weight:Vec<U>,
}
impl<'a> Table<'a> {
    fn new(f:&'a Field,d:U)->Self {
        let p=f.p;
        let reps=f.reps();
        let width=reps.len();
        let mut sq=vec![0;f.q];
        for y in 0..f.q {sq[f.mul(y,y)]+=1;}
        let mut low=vec![0;width*p.pow(4)];
        let mut high=vec![0;width*p.pow((d-4) as u32)];
        for i in 0..p.pow(4) {
            let v=digits(i,p,4);
            for (j,&(x,_)) in reps.iter().enumerate() {
                low[i*width+j]=f.value(&v,x) as u16;
            }
        }
        for i in 0..p.pow((d-4) as u32) {
            let mut v=digits(i,p,d-4);
            v.push(1);
            for (j,&(x,_)) in reps.iter().enumerate() {
                high[i*width+j]=f.mul(f.pow(x,4),f.value(&v,x)) as u16;
            }
        }
        Self {f,sq,low,high,weight:reps.iter().map(|v|v.1).collect()}
    }
    fn count(&self,d:U,i:U,k:U)->Option<U> {
        let mut n=d-6;
        let w=self.weight.len();
        for j in 0..w {
            let y=self.f.add(self.high[i*w+j] as U,self.low[k*w+j] as U);
            // The two admissible branch shapes have no finite root in degree 1 or 2
            // in a monic model without a rational finite branch. Other placements
            // of the unique rational branch must also be allowed at degree 8.
            if y==0 && d==7 && self.f.n<=2 {return None;}
            n+=self.weight[j]*self.sq[y];
        }
        Some(n)
    }
}
pub fn search(fields:&[Field],idx:&Index,total:U)->Vec<Option<Vec<U>>> {
    let p=fields[0].p;
    let nonsquare=(2..p).find(|v| (1..p).all(|x| x*x%p!=*v)).unwrap();
    let mut found=vec![None;total];
    let (mut scanned,mut triple,mut checked,mut accepted)=(0,0,0,0);
    for d in [7,8] {
        let tables:Vec<_>=fields.iter().map(|f|Table::new(f,d)).collect();
        for i in 0..p.pow((d-4) as u32) {
            for k in 0..p.pow(4) {
                scanned+=1;
                let Some(x)=tables[0].count(d,i,k) else {continue;};
                if !idx.has1(x) {continue;}
                let Some(y)=tables[1].count(d,i,k) else {continue;};
                if !idx.has2(x,y) {continue;}
                let z=tables[2].count(d,i,k).unwrap();
                if let Some(j)=idx.get(x,y,z) {
                    triple+=1;
                    if found[j].is_some() { continue; }
                    checked+=1;
                    let mut f=digits(i*p.pow(4)+k,p,d);
                    f.push(1);
                    if !squarefree(p,&f) { continue; }
                    let other=idx.get(2*(p+1)-x,y,2*(p.pow(3)+1)-z).unwrap();
                    assert_eq!(other,j^1);
                    found[other]=Some(f.iter().map(|&u| u*nonsquare%p).collect());
                    found[j]=Some(f);
                    accepted+=2;
                }
            }
        }
    }
    assert_eq!(scanned,p.pow(7)+p.pow(8));
    println!("  hyper scanned={scanned} pass={triple} gcd_tests={checked} signs={accepted}");
    found
}
