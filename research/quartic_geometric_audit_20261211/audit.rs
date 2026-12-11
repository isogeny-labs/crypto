//! Standalone replay of the L4 finite inequalities.
mod curve;
use curve::Fixture;

fn energy(a: &[u128]) -> u128 {
    a.iter().map(|x| x*x).sum()
}

fn corr(a: &[u128]) -> Vec<u128> {
    let r = a.len();
    let mut out = vec![0;r];
    for (i,&x) in a.iter().enumerate() {
        if x == 0 { continue; }
        for (j,&y) in a.iter().enumerate() { out[(r+i-j)%r] += x*y; }
    }
    out
}

// Fixed point approximation to cos(2*pi*h/r). Error < 10^-9, see README.
const UNIT: i128 = 100_000_000_000_000;
fn cosine(h: usize, r: usize) -> i128 {
    let x = 2*314_159_265_358_979i128*h.min(r-h) as i128/r as i128;
    let mut term = UNIT;
    let mut sum = term;
    for k in 1..=13 {
        term = -(term*x/UNIT)*x/UNIT/(2*k*(2*k-1));
        sum += term;
    }
    sum
}

fn spectral(f: &Fixture) -> f64 {
    let r = f.r;
    let cos: Vec<_> = (0..r).map(|h| cosine(h,r)).collect();
    let mut maximum = 0;
    let err = (f.labels.len() as i128).pow(2)*(UNIT/1_000_000_000);
    for k in 1..r {
        let mut square = 0;
        for &x in &f.labels {
            for &y in &f.labels { square += cos[k*(r+x-y)%r]; }
        }
        assert!(square >= -err && square+err <= 16*f.p as i128*UNIT);
        maximum = maximum.max(square);
    }
    println!("max_character_squared_units={maximum} radius={err} cap={}",16*f.p);
    (maximum+err) as f64 / UNIT as f64
}

// Direct indicator supports, via every ordered triple. A second enumeration
// fixes z and a base label and keeps multiplicities instead of deduplicating.
fn incidences(f: &Fixture, char_upper: f64) -> Vec<u128> {
    let (v,r,p) = (&f.labels,f.r,f.p);
    let b = p.isqrt();
    let n = v.len();
    let mut seen = vec![vec![false;r];n];
    let mut unsigned = vec![0u128;r];
    for &a in &v[..b] {
        for &x in v { unsigned[(a+x)%r] += 1; }
    }
    for i in 0..n {
        for j in 0..n {
            for k in 0..n {
                if i.min(j).min(k) >= b { continue; }
                let sum = (v[i]+v[j]+v[k])%r;
                for z in [i,j,k] {
                    if z < b { continue; }
                    seen[z][sum] = true;
                    for q in [i,j,k] { seen[z][(r+2*v[q]-sum)%r] = true; }
                }
            }
        }
    }
    let mut diff = vec![0;r];
    for &x in v {
        for &y in v { diff[(r+x-y)%r] += 1; }
    }
    assert!(diff[1..].iter().all(|&v| v<=1));
    let e = energy(&corr(&unsigned));
    let scaled = (b*n) as u128;
    let e0r = scaled.pow(4) + (r*256*p*p*(2*b*b-b)) as u128;
    assert!(r as u128*e <= e0r);
    let base_energy = (2*b*b-b) as f64;
    let dc = scaled.pow(4) as f64/r as f64;
    let empirical = dc + char_upper.powi(2)*(base_energy-(b as f64).powi(4)/r as f64);
    println!("display E_character={empirical:.4} E0_over_E={:.4}",e0r as f64/(r as f64*e as f64));
    let mut c = vec![0;r];
    let mut majorant = vec![0;r];
    let mut sum_energy = 0;
    for z in b..n {
        let mut reps = vec![0;r];
        for &a in &v[..b] {
            for &x in v {
                for h in [v[z]+a+x,v[z]+2*r-a-x,a+2*r-v[z]-x,x+2*r-v[z]-a] {
                    reps[h%r] += 1;
                }
            }
        }
        assert!(reps.iter().zip(&seen[z]).all(|(&x,&s)| (x>0)==s));
        let row = corr(&reps);
        assert!(energy(&row) <= 4u128.pow(4)*e);
        sum_energy += energy(&row);
        let support: Vec<_> = seen[z].iter().map(|&s| u128::from(s)).collect();
        let counts = corr(&support);
        for h in 0..r {
            c[h] += counts[h];
            majorant[h] += row[h];
            assert!(counts[h]<=row[h]);
        }
        // Independent intersection count in the opposite orientation.
        for h in 0..r {
            let direct = (0..r).filter(|&x| seen[z][x] && seen[z][(x+h)%r]).count();
            assert_eq!(counts[h],direct as u128);
        }
    }
    let cs = (n-b) as u128 * sum_energy;
    let factor = ((n-b) as u128).pow(2)*4u128.pow(4);
    assert!(energy(&c)<=energy(&majorant) && energy(&majorant)<=cs && cs<=factor*e);
    println!("E={e} E0_times_r={e0r} C0={} C_nonzero={} C_all={} multiplicity={} CS={cs} four={} generic={}",
             c[0],energy(&c[1..]),energy(&c),energy(&majorant),factor*e,6u128.pow(4)*factor*e);
    c
}

fn dot(a: &[u128], b: &[u128]) -> u128 {
    a.iter().zip(b).map(|(x,y)| x*y).sum()
}

// Greedy public menu. The per-generator maximum is stored only to score a
// completed candidate menu under one fixed, fully enumerated input law.
fn greedy(h: &[u128], law: &[u128]) -> Vec<usize> {
    let r = h.len();
    let mut now = vec![0;r];
    let mut menu = Vec::new();
    for _ in 0..6 {
        let mut best = None;
        for a in 1..r {
            if menu.contains(&a) { continue; }
            let score: u128 = (1..r).map(|g| law[g]*now[g].max(h[a*g%r])).sum();
            if best.is_none_or(|(s,_)| score>s) { best = Some((score,a)); }
        }
        let a = best.unwrap().1;
        menu.push(a);
        for g in 1..r { now[g] = now[g].max(h[a*g%r]); }
    }
    menu
}

fn extreme(h: &[u128], law: &[u128]) -> (u128,Vec<usize>) {
    let r = h.len();
    let active: Vec<_> = (1..r).filter(|&g| law[g]>0).collect();
    let table: Vec<Vec<u64>> = (0..r).map(|u| {
        active.iter().map(|&g| u64::try_from(h[u*g%r]*law[g]).unwrap()).collect()
    }).collect();
    let mut best = (0,vec![]);
    let mut count = 0;
    for a in 1..r {
        for b in a+1..r {
            let score = table[a].iter().zip(&table[b]).map(|(&x,&y)| x.max(y)).sum::<u64>();
            if u128::from(score)>best.0 { best = (score.into(),vec![a,b]); }
            count += 1;
        }
    }
    assert_eq!(count,(r-1)*(r-2)/2);
    best
}

// Entries before taking a square root are printed as numerators. The
// denominators are the masses unless a different scale is specified.
fn compare(h: &[u128], law: &[u128], menu: &[usize], lag_bound: u128) -> u128 {
    let r = h.len();
    let m = menu.len() as u128;
    let mass: u128 = law.iter().sum();
    let (mut total,mut max2,mut sum2,mut sum,mut scatter) = (0,0,0,0,0);
    let mut observed = vec![0;r];
    for g in 1..r {
        let v: Vec<_> = menu.iter().map(|&a| h[g*a%r]).collect();
        let t: u128 = v.iter().sum();
        let e = energy(&v);
        let peak = *v.iter().max().unwrap();
        observed[g] = peak;
        total += law[g]*peak;
        max2 += law[g]*peak*peak;
        sum2 += law[g]*e;
        sum += law[g]*t;
        scatter += law[g]*(m*e-t*t);
    }
    assert_eq!(total,dot(&observed,law));
    assert!(total*total<=mass*max2 && max2<=sum2);
    let cap = m*law.iter().max().unwrap()*energy(h);
    assert!(sum2<=cap && energy(h)<=lag_bound);
    assert!((m*total-sum).pow(2) <= (m-1)*mass*scatter);
    // Squaring the comparison of the centered bound to sqrt(E sum H^2)
    // reduces, after a Cauchy step, to the variance of the menu sum.
    assert!(sum*sum+mass*scatter <= mass*m*sum2);
    // Regression ceilings from the reported panel, checked without rounding.
    let ceiling = match m { 2 => 1073, 6 => 1172, _ => unreachable!() };
    let margin = ceiling*m*total - 1000*sum;
    assert!(1_000_000*(m-1)*mass*scatter <= margin.pow(2));
    println!("menu={menu:?} mean={total}/{mass} peak2={max2} sum2={sum2} density={cap} lag={} sum={sum} scatter={scatter}",
             m*law.iter().max().unwrap()*lag_bound);
    let centered = (sum as f64 + (((m-1)*mass*scatter) as f64).sqrt())/m as f64;
    println!("display centered_ratio={:.5} uncentered_ratio={:.5} lag_ratio={:.5}",
             centered/total as f64,((mass*sum2) as f64).sqrt()/total as f64,
             ((mass*m*law.iter().max().unwrap()*lag_bound) as f64).sqrt()/total as f64);
    total
}

fn check(f: &Fixture, c: &[u128], w: usize) {
    let r = f.r;
    let mut h = vec![0;r];
    for x in 1..r {
        h[x] = (1..w).map(|d| c[d*x%r]).sum();
    }
    let lag_bound = ((w-1) as u128).pow(2)*energy(&c[1..]);
    let mut uniform = vec![1;r];
    uniform[0] = 0;
    assert_eq!(h.iter().sum::<u128>(),(w-1) as u128*c[1..].iter().sum::<u128>());
    assert!((1..r).all(|g| h[g]==h[r-g]));
    let mut sums = Vec::new();
    for a in 1..r {
        sums.push((1..r).map(|g| f.weights[g]*h[a*g%r]).sum::<u128>());
    }
    // Neither an independence premise nor a common mean under the point law.
    assert!(sums.iter().min()!=sums.iter().max());
    let single: u128 = h.iter().sum();
    let ratio_max = (2..r).map(|a| (1..r).map(|g| h[g].abs_diff(h[a*g%r])).sum::<u128>()).max().unwrap();
    assert!(ratio_max>0);
    println!("W={w} pairs={} uniform_single={single} point_single_range={:?}",
             (r-1)*(r-2)/2,[sums.iter().min().unwrap(),sums.iter().max().unwrap()]);
    for (name,law) in [("uniform",&uniform),("point",&f.weights)] {
        let (score,pair) = extreme(&h,law);
        let fixed = (2..r).map(|a| (1..r).map(|g| law[g]*h[g].max(h[a*g%r])).sum::<u128>()).max().unwrap();
        if name=="uniform" {
            assert_eq!(2*score,2*single+ratio_max);
            assert_eq!(score,fixed);
        } else {
            assert!(fixed<=score);
            if f.p==5 && w==3 { assert!(fixed<score); }
            println!("point_best_including_one={fixed}");
        }
        print!("{name} ");
        assert_eq!(score,compare(&h,law,&pair,lag_bound));
        print!("{name} ");
        compare(&h,law,&greedy(&h,law),lag_bound);
    }
}

fn main() {
    for f in curve::panel() {
        println!("audit p={} r={}",f.p,f.r);
        let char_upper = spectral(&f);
        let c = incidences(&f,char_upper);
        for w in [3,1+f.r.isqrt().isqrt()] { check(&f,&c,w); }
    }
}
