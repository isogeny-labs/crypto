type Z = i128;
const Q: [Z;4] = [17,29,37,41];
fn product<const N: usize>(mask: usize, a: &[Z;N]) -> Z {
    (0..N).filter(|i| mask>>i&1==1).map(|i| a[i]).product()
}

struct Term { aux: usize, bins: usize, weight: Z }
fn catalogue() -> Vec<Term> {
    let masks: Vec<_> = (0usize..128).filter(|&m|
        m.count_ones()==5 && (0..7).filter(|i| m>>i&1==1).sum::<usize>()==15).collect();
    assert_eq!(masks.len(),3);
    let mut terms = vec![];
    for aux in 0usize..16 {
        let d = product(aux,&Q);
        if d>2000 { continue; }
        for &bins in masks.iter().take((1+34/d) as usize) {
            terms.push(Term {aux,bins,weight: 16>>aux.count_ones()});
        }
    }
    terms
}

fn main() {
    let terms = catalogue();
    let mut means = [0;6];
    let mut control = 0;
    let mut cases = 0;
    let mut sparse = 0;
    for mask in 0usize..2048 {
        let mult = 2_i128.pow(11-mask.count_ones());
        cases+=mult;
        let x: [Z;4] = std::array::from_fn(|i| 3*((mask>>i)&1) as Z);
        let y: [Z;7] = std::array::from_fn(|i| 3*((mask>>(4+i))&1) as Z);
        let s = y.map(|z| 1-z);
        let mut sums = [0;128];
        let (mut uncentered,mut target) = (0,0);
        for t in &terms {
            let a = t.weight*product(t.aux,&x.map(|z| 1-z));
            target+=a;
            uncentered+=t.weight*product(t.aux,&x)*product(t.bins,&s);
            let mut i=t.bins;
            loop {
                sums[i]+=a*product(t.bins^i,&s);
                if i==0 { break; }
                i=(i-1)&t.bins;
            }
        }
        control+=uncentered.pow(2)*mult;
        let (mut restored,mut score)=(0,0);
        for (i,r) in sums.into_iter().enumerate() {
            if r==0 {continue;}
            let v = r*product(i,&y);
            restored+=v;
            score+=v*v;
            means[i.count_ones() as usize]+=mult*v*v;
        }
        assert_eq!(restored,target);
        let k=(mask>>4).count_ones();
        if k<=2 {
            assert!(target*target<=score*(1<<k));
            sparse+=mult;
        }
    }
    assert_eq!(cases,3_i128.pow(11));
    let diag = terms.iter().map(|t| t.weight.pow(2)*(1<<t.aux.count_ones())).sum::<Z>();
    for (i,&mean) in means.iter().enumerate() {
        let expected = diag*[1,5,10,10,5,1][i]*2_i128.pow(5-i as u32)*3_i128.pow(i as u32);
        assert_eq!(mean,cases*expected);
    }
    assert_ne!(control,means[0]);
    println!("terms={} denominator=16 assignments={cases} sparse={sparse} diagonal={diag}",terms.len());
    println!("means_times_256={:?} uncentered_empty_times_256={}",means.map(|v|v/cases),control/cases);
    let total = terms.iter().map(|t| t.weight).sum::<Z>();
    let den = Q.iter().product::<Z>();
    let (mut failed,mut low,mut low_failed)=(0,0,0);
    let (mut fail_four,mut retained,mut rejected)=(0,0,0);
    for j in 1usize..16 {
        let w: Z = terms.iter().filter(|t| t.aux&j==j).map(|t|t.weight).sum();
        let scaled = w*product(j,&Q);
        assert!(scaled<=total*8_i128.pow(j.count_ones()));
        fail_four+=usize::from(scaled>total*4_i128.pow(j.count_ones()));
    }
    for code in 0usize..256 {
        let x: [Z;4] = std::array::from_fn(|i| [0,1,3,17][(code>>(2*i))&3]);
        let r = terms.iter().map(|t| t.weight*product(t.aux,&x.map(|z|1-z))).sum::<Z>();
        let bad = 2*r<total;
        failed+=usize::from(bad);
        let num = (0..4).map(|i| x[i]*(den/Q[i])).sum::<Z>();
        if 24*num<=den {
            retained+=1;
            rejected+=usize::from(bad);
        }
        if 8*num<=den {
            low+=1;
            if bad {
                low_failed+=1;
                println!("counterexample x={x:?} reciprocal={num}/{den} response={r}/{total}");
            }
        }
    }
    assert_eq!((failed,low,low_failed),(161,22,7));
    println!("panels=256 failures={failed} low={low} low_failures={low_failed}");
    println!("supplement inclusion_checks=15 fail_four={fail_four} retained={retained} failures={rejected}");
    assert!(fail_four>0 && retained>1 && rejected==0);
}
