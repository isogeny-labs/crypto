//! Exhaustive, curve-independent checks of the two finite counting steps.
//! Standalone: rustc --edition=2021 -O src/bin/check.rs -o check
const VERTICES: usize = 5; // 0 is the sentinel, 1..4 are off-base labels.
type Edge = (usize, usize);

fn reachable(edges: &[Edge]) -> usize {
    let mut mask = 1;
    for _ in 1..VERTICES {
        for &(u, v) in edges {
            let ends = (1 << u) | (1 << v);
            if mask & ends != 0 {
                mask |= ends;
            }
        }
    }
    mask
}

#[derive(Default)]
struct Counts {
    links: usize,
    reused: usize,
    root_only_failures: usize,
}

fn histories(options: &[Edge], graph: &mut Vec<Edge>, original: usize,
             initial_root: usize, remaining: usize, counts: &mut Counts) {
    let root = reachable(graph);
    for &(u, v) in options {
        let ends = (1 << u) | (1 << v);
        if ends & root == ends {
            counts.links += 1;
            let shares = graph[original..].iter().any(|&(a,b)| {
                [a,b].into_iter().any(|x| x != 0 && (x == u || x == v))
            });
            let mut dictionary = 1;
            for &(a,b) in &graph[..original] {
                dictionary |= (1 << a) | (1 << b);
            }
            assert!(ends & dictionary == ends || shares);
            if ends & dictionary != ends {
                counts.reused += 1;
            }
            if ends & initial_root != ends && !shares {
                counts.root_only_failures += 1;
            }
        } else if remaining > 1 {
            graph.push((u,v));
            histories(options,graph,original,initial_root,remaining-1,counts);
            graph.pop();
        }
    }
}

fn graph_check() {
    let mut options = Vec::new();
    for u in 0..VERTICES {
        for v in u..VERTICES {
            options.push((u,v));
        }
    }
    let simple: Vec<Edge> = options.iter().copied().filter(|(u,v)|u!=v).collect();
    let mut counts = Counts::default();
    for bits in 0..1 << simple.len() {
        let mut graph: Vec<_> = simple.iter().enumerate()
            .filter(|(i,_)| bits & (1 << i) != 0).map(|(_,e)|*e).collect();
        let original = graph.len();
        let initial_root = reachable(&graph);
        histories(&options,&mut graph,original,initial_root,4,&mut counts);
    }
    assert!(counts.reused > 0 && counts.root_only_failures > 0);
    println!("initial graphs={} first links={} outside dictionary={} root-only failures={}",
             1 << simple.len(), counts.links, counts.reused, counts.root_only_failures);
}

fn contains(set: usize, x: usize) -> bool { set & (1 << x) != 0 }

// For a label's entire incidence set S, enumerate walks directly. Compare
// both multiplicity and the union of colliding starts to the count on pairs.
fn incidence_check(r: usize) {
    let mut cases = 0;
    let mut fixed_stride_counterexamples = 0;
    for set in 0usize..1 << r {
        let size = set.count_ones() as usize;
        let pairs = size * size.saturating_sub(1);
        for n in 2..r {
            let mut multiplicity = 0;
            let mut lag_total = 0;
            for g in 1..r {
                let mut lag_count = 0;
                for d in 1..n {
                    for x in 0..r {
                        if contains(set,x) && contains(set,(x+d*g)%r) {
                            lag_count += 1;
                        }
                    }
                }
                lag_total += lag_count;
                let mut bad_starts = 0;
                let mut occurrences = 0;
                for start in 0..r {
                    let hits = (0..n).filter(|i|contains(set,(start+i*g)%r)).count();
                    bad_starts += usize::from(hits >= 2);
                    occurrences += hits * hits.saturating_sub(1) / 2;
                }
                assert!(bad_starts <= occurrences && occurrences <= n * lag_count);
                if n == 2 && occurrences * (r-1) > pairs {
                    fixed_stride_counterexamples += 1;
                }
                multiplicity += occurrences;
            }
            assert_eq!(lag_total, (n-1)*pairs);
            assert_eq!(multiplicity, n*(n-1)/2*pairs);
            cases += 1;
        }
    }
    if r > 3 { assert!(fixed_stride_counterexamples > 0); }
    println!("r={r} subset-length cases={cases} fixed-stride excesses={fixed_stride_counterexamples}");
}

fn main() {
    graph_check();
    for r in [3,5,7,11,13] {
        incidence_check(r);
    }
}
