// Iteration 47: native counting oracle, building block — the m=2 decomposition
// count Zc(R) = |{(P0,P1) in F^2 : P0+P1 = R, x(P0) != x(P1)}| (the generic
// 2-tuple count), computed natively via factor-base enumeration + the elliptic
// group law. This validates the native group law + factor-base enumeration
// (building blocks for the ETH counting engine, scoped in
// ENGINE-SEARCH-SCOPE.md §8) against the reference's brute-force count.
//
// Validated against the reference (brute_force.distribution + check_network
// Part 1): p=37, a=2, b=5, m=2, R=(18,8) -> Zc = 4.
//
// Scope note: this is m=2 only and u64-sized (p small). The general-m count
// and the mirror sizes (p ~ 2^L, L up to 16384) need the ETH counting engine
// (the edge network value, p^{o(1)}) — see ENGINE-SEARCH-SCOPE.md §7-§8. The
// m=2 oracle here is the building-block validation, not the efficient count.
//
// Toy/development tier: [pcc:unverified][SCRATCH-UNCERTIFIED].
// Build/run: rustc -O --edition 2021 engine_count.rs -o engine_count && ./engine_count <p> <a> <b> <m> <Rx> <Ry>

fn modinv(a: u64, p: u64) -> Option<u64> {
    if a % p == 0 { return None; }
    // Fermat: a^{p-2} mod p (p prime)
    Some(powmod(a % p, p - 2, p))
}

fn powmod(base: u64, exp: u64, p: u64) -> u64 {
    let mut r = 1u64;
    let mut b = base % p;
    let mut e = exp;
    while e > 0 {
        if e & 1 == 1 { r = r * b % p; }
        b = b * b % p;
        e >>= 1;
    }
    r
}

#[derive(Clone, Copy, PartialEq, Eq, Debug)]
struct Pt { x: u64, y: u64 }

// Modular helpers (i128 intermediates + rem_euclid: safe for p < 2^63).
fn m_add(a: u64, b: u64, p: u64) -> u64 { ((a as i128 + b as i128) % p as i128) as u64 }
fn m_sub(a: u64, b: u64, p: u64) -> u64 { ((a as i128 - b as i128).rem_euclid(p as i128)) as u64 }
fn m_mul(a: u64, b: u64, p: u64) -> u64 { ((a as i128 * b as i128) % p as i128) as u64 }
fn m_neg(a: u64, p: u64) -> u64 { m_sub(0, a, p) }

// Point at infinity is represented by None.
fn point_add(p: u64, a: u64, P: Option<Pt>, Q: Option<Pt>) -> Option<Pt> {
    match (P, Q) {
        (None, q) | (q, None) => q,
        (Some(p1), Some(p2)) => {
            if p1.x == p2.x {
                if m_add(p1.y, p2.y, p) == 0 { return None; } // P + (-P) = O
                if p1.y == 0 { return None; }                  // doubling with y=0
                // doubling: lam = (3x^2 + a) / (2y)
                let num = m_add(m_mul(3, m_mul(p1.x, p1.x, p), p), a, p);
                let den = m_mul(2, p1.y, p);
                let lam = m_mul(num, modinv(den, p)?, p);
                let x3 = m_sub(m_mul(lam, lam, p), m_add(p1.x, p2.x, p), p);
                let y3 = m_sub(m_mul(lam, m_sub(p1.x, x3, p), p), p1.y, p);
                Some(Pt { x: x3, y: y3 })
            } else {
                // addition: lam = (y2 - y1) / (x2 - x1)
                let lam = m_mul(m_sub(p2.y, p1.y, p), modinv(m_sub(p2.x, p1.x, p), p)?, p);
                let x3 = m_sub(m_mul(lam, lam, p), m_add(p1.x, p2.x, p), p);
                let y3 = m_sub(m_mul(lam, m_sub(p1.x, x3, p), p), p1.y, p);
                Some(Pt { x: x3, y: y3 })
            }
        }
    }
}

fn on_curve(p: u64, a: u64, b: u64, P: Pt) -> bool {
    let lhs = P.y * P.y % p;
    let rhs = (P.x * P.x % p * P.x % p + a * P.x % p + b) % p;
    lhs == rhs
}

// Factor base: affine points with x < B (B = least b with b^m >= p).
// Modular sqrt by enumeration (small p); Tonelli-Shanks is the large-p path.
fn factor_base(p: u64, a: u64, b: u64, m: u64) -> (u64, Vec<Pt>) {
    let mut B = 1u64;
    while B.pow(m as u32) < p { B += 1; }
    let mut F = Vec::new();
    for x in 0..B {
        let rhs = (x * x % p * x % p + a * x % p + b) % p;
        for y in 0..p {
            if y * y % p == rhs {
                let P = Pt { x, y };
                if on_curve(p, a, b, P) { F.push(P); }
            }
        }
    }
    (B, F)
}

fn main() {
    let args: Vec<String> = std::env::args().collect();
    if args.len() < 7 {
        eprintln!("usage: engine_count <p> <a> <b> <m> <Rx> <Ry>");
        std::process::exit(2);
    }
    let p: u64 = args[1].parse().unwrap();
    let a: u64 = args[2].parse().unwrap();
    let b: u64 = args[3].parse().unwrap();
    let m: u64 = args[4].parse().unwrap();
    let rx: u64 = args[5].parse().unwrap();
    let ry: u64 = args[6].parse().unwrap();
    assert_eq!(m, 2, "engine_count: only m=2 implemented (building block)");

    let (B, F) = factor_base(p, a, b, m);
    let R = Pt { x: rx, y: ry };
    // Zc(R) = |{(P0,P1) in F^2 : P0+P1 = R, x(P0) != x(P1)}| (ordered pairs)
    let mut zc = 0u64;
    for &p0 in &F {
        for &p1 in &F {
            if p0.x == p1.x { continue; } // generic: partial-sum x != P1.x
            if point_add(p, a, Some(p0), Some(p1)) == Some(R) {
                zc += 1;
            }
        }
    }
    println!("p={} a={} b={} m={} B={} |F|={}", p, a, b, m, B, F.len());
    println!("Zc({},{}) = {} (native m=2 generic ordered-pair count)", rx, ry, zc);
}
