use super::field::{Field,U,digits};
use super::targets::Index;
use super::smooth::{Form,pos,smooth};

#[derive(Clone,Copy)]
struct Shape { marked:bool, a:U, b:U }
impl Shape {
    fn form(self,p:U,c:U,d:U)->Form {
        let mut f=[0;15];
        f[pos(0,if self.marked {3} else {4})]=1;
        f[pos(2,2)]=self.a;
        f[pos(0,2)]=self.b;
        for (i,u) in digits(c,p,4).into_iter().enumerate() { f[pos(i,1)]=u; }
        for (i,u) in digits(d,p,5).into_iter().enumerate() { f[pos(i,0)]=u; }
        f
    }
}
struct Table {
    start:U, width:U, offset:Vec<U>, dval:Vec<u16>, roots:Vec<u16>
}
impl Table {
    fn new(f:&Field,s:Shape)->Self {
        let (p,q)=(f.p,f.q);
        let mut dirs=f.reps();
        // Last direction has z=0 and x=1.
        dirs.push((q,1));
        let width=dirs.len();
        let mut roots=vec![0_u16;width*q*q];
        let mut offset=vec![0;width*p.pow(4)];
        let mut dval=vec![0_u16;width*p.pow(5)];
        for (j,&(x,wt)) in dirs.iter().enumerate() {
            let inf=x==q;
            let a=if inf {s.a} else {f.add(f.mul(s.a,f.mul(x,x)),s.b)};
            for y in 0..q {
                let y2=f.mul(y,y);
                let lead=if s.marked {
                    if inf {0} else {f.mul(y2,y)}
                } else {f.mul(y2,y2)};
                let base=f.add(lead,f.mul(a,y2));
                for h in 0..q {
                    let v=f.neg[f.add(base,f.mul(h,y))];
                    roots[(j*q+h)*q+v]+=wt as u16;
                }
            }
            for c in 0..p.pow(4) {
                let h=if inf {c/p.pow(3)} else {f.value(&digits(c,p,4),x)};
                offset[c*width+j]=(j*q+h)*q;
            }
            for d in 0..p.pow(5) {
                let v=if inf {d/p.pow(4)} else {f.value(&digits(d,p,5),x)};
                dval[d*width+j]=v as u16;
            }
        }
        if s.marked && s.a==0 { assert_eq!(roots[(width-1)*q*q] as U,q); }
        Self {start:U::from(s.marked),width,offset,dval,roots}
    }
    #[inline]
    fn count(&self,c:U,d:U,zero_only:bool)->U {
        let mut n=self.start;
        let offsets=&self.offset[c*self.width..(c+1)*self.width];
        let digits=&self.dval[d*self.width..(d+1)*self.width];
        for (&i,&j) in offsets.iter().zip(digits) {
            n+=self.roots[i+j as U] as U;
            if zero_only && n>0 {return 1;}
        }
        n
    }
}
pub fn search(fields:&[Field],idx:&Index,total:U,marked:bool,full:bool)->Vec<Option<Form>> {
    let p=fields[0].p;
    let zero_only=p==7 && !marked && !full;
    let mut found=vec![None;total];
    let mut scanned=0_u64;
    let (mut pass1,mut pass2,mut pass3,mut tested,mut accepted)=(0_u64,0_u64,0_u64,0_u64,0_u64);
    let non=(2..p).find(|t|(1..p).all(|x| x*x%p!=*t)).unwrap();
    let shapes=if marked {vec![(1,0),(0,0)]} else {
        vec![(0,0),(1,0),(non,0),(1,1),(1,non)]
    };
    for (a,b) in shapes {
        let s=Shape {marked,a,b};
        let tables:Vec<_>=fields.iter().map(|f|Table::new(f,s)).collect();
        // (start, length) for C and D in increasing powers of x.
        let grids=if !marked { vec![(0,p.pow(4),0,p.pow(5))] }
            else if a!=0 { vec![(0,p.pow(3),0,p.pow(5))] }
            else { vec![(p.pow(3),p.pow(2),0,p.pow(5)),(0,p.pow(3),p.pow(4),p.pow(3))] };
        for (c0,nc,d0,nd) in grids {
            for c in c0..c0+nc {
                for d in d0..d0+nd {
                    scanned+=1;
                    let x=tables[0].count(c,d,zero_only);
                    if (zero_only && x!=0) || !idx.has1(x) { continue; }
                    pass1+=1;
                    let y=tables[1].count(c,d,false);
                    if !idx.has2(x,y) {continue;}
                    pass2+=1;
                    let z=tables[2].count(c,d,false);
                    if let Some(i)=idx.get(x,y,z) {
                        pass3+=1;
                        if found[i].is_none() {
                            tested+=1;
                            let form=s.form(p,c,d);
                            if smooth(p,&form) {found[i]=Some(form); accepted+=1;}
                        }
                    }
                }
            }
        }
    }
    assert_eq!(scanned,if marked {(p.pow(8)+p.pow(7)+p.pow(6)) as u64} else {5*p.pow(9) as u64});
    println!("  marked={marked} zero_only={zero_only} scanned={scanned} pass={pass1},{pass2},{pass3} rank_tests={tested} signs={accepted}");
    found
}
