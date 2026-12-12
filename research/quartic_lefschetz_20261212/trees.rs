type Counts = [[u64;6];6];

fn compatible(a:u8,b:u8)->bool {
    let c=a&b;
    c==0 || c==a || c==b
}

fn enumerate(splits:&mut Vec<u8>,start:u8,counts:&mut Counts) {
    let e=splits.iter().filter(|s|s.count_ones()%2==0).count();
    counts[splits.len()][e]+=1;
    // Attach a root containing all seven finite labels. Its parent is leaf eight.
    let mut odd=0;
    let mut dimension=0;
    for &v in splits.iter().chain([127].iter()) {
        let mut leaves=v;
        let mut valence=1;
        for &u in splits.iter() {
            if u==v || u&v!=u {continue;}
            if splits.iter().any(|&z| z!=u && z!=v && u&z==u && z&v==z) {continue;}
            leaves &= !u;
            valence+=1;
        }
        valence+=leaves.count_ones() as usize;
        assert!(valence>=3);
        odd+=valence%2;
        dimension+=valence-3;
    }
    assert_eq!(dimension,5-splits.len());
    assert!(odd<=2*e);
    assert!(dimension>2 || e>0);
    for s in start..127 {
        if s.count_ones()<2 || !splits.iter().all(|&x|compatible(x,s)) {continue;}
        splits.push(s);
        enumerate(splits,s+1,counts);
        splits.pop();
    }
}

fn choose(n:usize,k:usize)->u64 {
    (1..=k).fold(1,|v,j| v*(n+1-j) as u64/j as u64)
}
fn children(n:usize,max_block:usize,trees:&[Counts])->Counts {
    let mut a=Counts::default();
    if n==0 {a[0][0]=1;return a;}
    // The next child block contains the least unused label.
    for m in 1..=n.min(max_block) {
        let b=children(n-m,max_block,trees);
        let ways=choose(n-1,m-1);
        for (k,row) in trees[m].iter().enumerate() {
            for (e,&x) in row.iter().enumerate() {
                if x==0 {continue;}
                for (j,col) in b.iter().enumerate() {
                    for (f,&y) in col.iter().enumerate() {
                        if y==0 {continue;}
                        let edges=k+j+usize::from(m>=2);
                        let even=e+f+usize::from(m%2==0);
                        a[edges][even]+=ways*x*y;
                    }
                }
            }
        }
    }
    a
}
fn main() {
    let mut counts=Counts::default();
    enumerate(&mut vec![],1,&mut counts);
    let mut trees=[Counts::default();8];
    trees[1][0][0]=1;
    for n in 2..=7 { trees[n]=children(n,n-1,&trees); }
    assert_eq!(trees[7],counts);
    assert!(counts[2][0]>0 && counts[3][1]>0);
    for (k,row) in counts.iter().enumerate() {
        println!("dimension={} even_edges={row:?} min={} total={}",5-k,
            row.iter().position(|&x|x!=0).unwrap(),row.iter().sum::<u64>());
    }
}
