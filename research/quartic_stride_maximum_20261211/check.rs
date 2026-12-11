//! Independent finite incidence checks. All inputs are abstract cyclic sets.
use std::collections::BTreeSet;

fn correlation(points: &[usize], r: usize) -> Vec<u128> {
    let mut counts = vec![0; r];
    for &a in points {
        for &b in points {
            counts[(r + a - b) % r] += 1;
        }
    }
    counts
}

fn energy(values: &[u128]) -> u128 {
    values.iter().map(|x| x * x).sum()
}

fn signed(x: usize, negative: bool, r: usize) -> usize {
    if negative { (r - x) % r } else { x }
}

// Directly enumerate distinct represented classes after applying filters.
// The majorant keeps every occurrence, even when several representations coincide.
fn geometry(r: usize, points: &[usize], b: usize) -> Vec<u128> {
    let base = &points[..b];
    let mut incidences = vec![0u128; r];
    let mut sums = Vec::new();
    for &a in base {
        for &x in points {
            sums.push((a + x) % r);
        }
    }
    let base_energy = energy(&correlation(base,r));
    assert_eq!(base_energy, (2*b*b-b) as u128);
    let convolution_energy = energy(&correlation(&sums,r));
    let patterns = [(false,false,false,0), (false,true,true,1),
                    (true,false,true,1), (true,true,false,1)];
    for &z in &points[b..] {
        let mut support = BTreeSet::new();
        for &(neg_z,neg_a,neg_x,offset) in &patterns {
            for &a in base {
                for &x in points {
                    let value = (signed(z,neg_z,r) + signed(a,neg_a,r)
                         + signed(x,neg_x,r) + offset) % r;
                    if (value + z + a) % 5 != 0 {
                        support.insert(value);
                    }
                }
            }
        }
        let row = correlation(&support.into_iter().collect::<Vec<_>>(),r);
        for (count,term) in incidences.iter_mut().zip(row) {
            *count += term;
        }
    }
    let factor = (patterns.len() as u128).pow(4) * ((points.len()-b) as u128).pow(2);
    assert!(energy(&incidences) <= factor * convolution_energy);
    incidences
}

// Enumerate every two-element public menu. Also allow a separate best
// choice for each generator. The menu itself remains fixed across generators.
fn all_menus(r: usize, w: usize, corr: &[u128]) {
    let mut values = vec![0; r];
    for h in 1..r {
        values[h] = (1..w).map(|d| corr[d*h%r]).sum::<u128>();
    }
    let singles: u128 = values.iter().sum();
    assert_eq!(singles, (w-1) as u128 * corr[1..].iter().sum::<u128>());
    let mut menus = 0;
    let mut largest = 0;
    let second = energy(&corr[1..]);
    for a in 1..r {
        for b in a+1..r {
            let mut total = 0;
            let mut squares = 0;
            for g in 1..r {
                let choice = values[a*g%r].max(values[b*g%r]);
                total += choice;
                squares += choice * choice;
            }
            assert!(total * total <= (r-1) as u128 * squares);
            assert!(squares <= 2 * ((w-1) as u128).pow(2) * second);
            largest = largest.max(total);
            menus += 1;
        }
    }
    println!("r={r} W={w} menus={menus} single_sum={singles} largest_sum={largest} second={second}");
}

// Greedily retain labels with distinct nonzero ordered differences.
fn scattered(r: usize, size: usize) -> Vec<usize> {
    let mut state = 17u64;
    let mut points = vec![0usize];
    let mut used = BTreeSet::new();
    while points.len() < size {
        state = state.wrapping_mul(6364136223846793005).wrapping_add(1);
        let x = ((state >> 16) % r as u64) as usize;
        let mut fresh = BTreeSet::new();
        for &y in &points {
            fresh.insert((x+r-y)%r);
            fresh.insert((y+r-x)%r);
        }
        if fresh.len() == 2*points.len() && fresh.is_disjoint(&used) {
            used.extend(fresh);
            points.push(x);
        }
    }
    points
}

// The squared norm of the third convolution power of the difference
// counts times r gives the sum of twelfth powers of Fourier magnitudes.
fn spectral_control() {
    let r = 65537;
    let p = 41u128;
    let points: Vec<_> = (0..41).map(|i| 82*i + i*i%41).collect();
    let diffs = correlation(&points,r);
    assert!(diffs[1..].iter().all(|&v| v <= 1));
    let active: Vec<_> = diffs.iter().enumerate().filter(|(_,x)| **x != 0).collect();
    let mut square = vec![0u128;r];
    for &(a,va) in &active {
        for &(b,vb) in &active {
            square[(a+b)%r] += va * vb;
        }
    }
    let moment = r as u128 * energy(&square) - p.pow(8);
    let cap = (16*p).pow(4);
    println!("concentrated eighth moment={moment} sufficient_threshold={cap}");
    assert!(moment > cap);
    // A separate exact lower bound at frequency 1. All phases are in
    // [0,pi/3], and even the cos >= 1 - x^2/2 bound suffices.
    assert!(points.iter().all(|&v| 16*v <= r));
    assert!((7*p).pow(2) > 64 * 16 * p);
    let spread = scattered(r,31);
    let base = correlation(&spread,r);
    assert!(base[1..].iter().all(|&v| v <= 1));
    let mut power = base.clone();
    for _ in 0..2 {
        let mut next = vec![0u128;r];
        for (h,&count) in base.iter().enumerate() {
            if count == 0 { continue; }
            for (i,&v) in power.iter().enumerate() {
                next[(h+i)%r] += count*v;
            }
        }
        power = next;
    }
    let moment = r as u128 * energy(&power) - 31u128.pow(12);
    let cap = (16*p).pow(6);
    println!("scattered twelfth moment={moment} sufficient_threshold={cap}");
    assert!(moment <= cap);
    // Apply the spectral certificate to a particular base and check (3)
    // entirely in the group ring, including the trivial character.
    let b = 6;
    let mut sums = Vec::new();
    for &a in &spread[..b] {
        for &x in &spread {
            sums.push((a+x)%r);
        }
    }
    let actual = energy(&correlation(&sums,r));
    let bound = (sums.len() as u128).pow(4) + r as u128 * 256*p*p*(2*b*b-b) as u128;
    assert!(r as u128 * actual <= bound);
    let incidences = geometry(r,&spread,b);
    println!("scattered energy={actual} scaled_bound={bound} incidence_energy={}",energy(&incidences));
    let consecutive: Vec<_> = (0..41).collect();
    assert!(correlation(&consecutive,r)[1] > 1);
    let bad_base: Vec<_> = (0..6).collect();
    assert!(energy(&correlation(&bad_base,r)) > 2*6*6-6);
}

// Enumerate the two-position pair event from starts, independently of
// the lag counts. A post-start choice need not obey the pre-start cap.
fn timing_control() {
    let r = 31usize;
    let points = [0,1,3,8,12,18];
    let counts = correlation(&points,r);
    let mut pre = 0;
    let mut post = 0;
    for g in 1..r {
        let mut by_stride = vec![0;r];
        let mut adaptive = 0;
        for x in 0..r {
            let mut hit = false;
            for u in 1..r {
                if points.contains(&x) && points.contains(&((x+u*g)%r)) {
                    hit = true;
                    by_stride[u] += 1;
                }
            }
            adaptive += usize::from(hit);
        }
        for u in 1..r {
            assert_eq!(by_stride[u] as u128,counts[u*g%r]);
        }
        pre += by_stride.into_iter().max().unwrap();
        post += adaptive;
    }
    assert_eq!(pre,r-1);
    assert_eq!(post,points.len()*(r-1));
    println!("two positions pre={pre} post={post} starts={}",r*(r-1));
}

fn gcd(mut a: usize, mut b: usize) -> usize {
    while b != 0 { (a,b) = (b,a%b); }
    a
}

// Direct check of the abstract dense-block construction with the same
// ordinal map for every nonbase point in the first slot of a triple.
fn obstruction() {
    let (r,n,b,w) = (65537usize,41usize,6usize,16usize);
    let menu = [1,17,97,281,1021,4093];
    let length = n*b;
    let width = r / (w*menu.len());
    let period = length/2;
    let block = length*length/(8*width);
    let points: Vec<_> = (0..width).filter(|&x| x < period || x%period < block).collect();
    assert!(points.len() <= length && block > 0 && period < width/2);
    let mut represented = BTreeSet::new();
    for f in 0..b {
        for y in 0..n {
            represented.insert(points[(f*n+y)%points.len()]);
        }
    }
    assert_eq!(represented.len(),points.len());
    let counts = correlation(&points,r);
    assert!(counts[1..=width/2].iter().all(|&v|v >= block as u128));
    let mut good = BTreeSet::new();
    for d in 1..w {
        for a in 1..=width/2 {
            if gcd(a,d) != 1 { continue; }
            let numerator = (0..d).map(|k|a+k*r).find(|v|v%d == 0).unwrap();
            assert!(good.insert(numerator/d));
        }
    }
    assert!(4*good.len() >= width/2*(w-1));
    let mut covered = 0;
    let mut total = 0u128;
    let mut single = 0u128;
    for g in 1..r {
        let mut best = 0;
        let mut hits = false;
        for &u in &menu {
            let h = u*g%r;
            hits |= good.contains(&h);
            let value: u128 = (1..w).map(|d|counts[d*h%r]).sum();
            if u == 1 { single += value; }
            best = best.max(value);
        }
        if hits {
            assert!(best >= block as u128);
            covered += 1;
        }
        total += best;
    }
    assert!(covered > 0 && single < total && total <= menu.len() as u128 * single);
    println!("block set={} block={block} fractions={} covered={covered} single_sum={single} maximum_sum={total}",
             points.len(),good.len());
}

fn main() {
    for (r,w,set,b) in [(13,3,vec![0,1,3,9],2), (31,5,vec![0,1,3,8,12,18],3),
                          (101,7,vec![0,1,4,10,12,17],3)] {
        let counts = geometry(r,&set,b);
        all_menus(r,w,&counts);
    }
    spectral_control();
    timing_control();
    obstruction();
}
