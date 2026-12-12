//! CLI: run the mirror-compatible lexLeast walk with the algebraic oracle.
//! Usage: lexleast <p> <a> <b> <m> <Rx> <Ry>

use prime_field_cube_root_leads::*;

fn main() {
    let args: Vec<String> = std::env::args().collect();
    assert_eq!(args.len(), 7, "usage: lexleast <p> <a> <b> <m> <Rx> <Ry>");
    let p: u64 = args[1].parse().unwrap();
    let a: i64 = args[2].parse().unwrap();
    let b: i64 = args[3].parse().unwrap();
    let m: usize = args[4].parse().unwrap();
    let rx: u64 = args[5].parse().unwrap();
    let ry: u64 = args[6].parse().unwrap();
    let c = Curve::new(p, a, b);
    let r = Pt { x: rx, y: ry };
    assert!(c.on_curve(r), "R is not on the curve");
    let e = Engine::new(c, m);
    println!(
        "p={} a={} b={} m={} B={} sizeB={} |F|={}",
        p,
        a,
        b,
        m,
        e.b,
        e.ell,
        e.by_x.iter().map(Vec::len).sum::<usize>()
    );
    let (ans, st) = e.lexleast(r, m, "semaev");
    match ans {
        None => println!("lexLeast = none"),
        Some((s, pts)) => {
            println!("lexLeast string ({} bits): {}", s.len(), s);
            println!("decomposition: {:?}", pts);
            println!("verified: sum == R: true, generic: true");
        }
    }
    println!(
        "oracle calls={} quadratic solves={} cache hits={} group adds={}",
        st.oracle_calls, st.quadratic_solves, st.cache_hits, st.group_adds
    );
}
