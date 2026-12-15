//! Independent finite checks for the public fixture and input lengths.
//! The selector and the machine are never constructed here.
use std::collections::BTreeSet;

const P: u128 = (1 << 61) - 1;
const A: u128 = P - 3;
const B: u128 = 0x54aa66b458b77ec;
const X: u128 = 0x112c917afe3d4fd3;
const Y: u128 = 0x0ef721929b08bfaa;

fn cube(z: u128) -> u128 {
    z * z % P * z % P
}

fn main() {
    let model = include_str!("../../docs/curves/testbed/testbed.json")
        .split_once("\"label\": \"P-61\"")
        .unwrap()
        .1
        .split_once('}')
        .unwrap()
        .0;
    assert!(model.contains(&format!("\"p\": \"{P}\"")));
    assert!(model.contains("\"a\": \"-3\""));
    assert!(model.contains(&format!("\"b\": \"{B:#x}\"")));
    let published = include_str!("../p61_dickson_m7_20261127/REPORT.md");
    assert!(published.contains(&format!("G=(\\mathtt{{{X:#x}}},\\mathtt{{{Y:#018x}}})")));
    assert_ne!((4 * cube(A) + 27 * (B * B % P)) % P, 0);
    let rhs = (cube(X) + A * X + B) % P;
    assert_eq!(Y * Y % P, rhs);
    assert_ne!((Y + 1) * (Y + 1) % P, rhs);
    let bound = (1_u128..).find(|b| b.pow(7) >= P).unwrap();
    let width = format!("{bound:b}").len();
    let heads: BTreeSet<_> = (0..bound)
        .map(|n| format!("{n:0width$b}")[..3].to_owned())
        .collect();
    assert_eq!(heads.len(), 7);
    assert!(!heads.contains("111"));
    let limit = 7 * (width + 1);
    assert_eq!((bound, limit), (421, 70));
    println!("P-61 point passes, y+1 fails. {bound} coordinates below cutoff, no 111 prefix.");
    let bits: usize = [P, A, B, X, Y].iter().map(|v| format!("{v:b}").len()).sum();
    for n in [0, 3, limit - 1, limit, limit + 1] {
        let wire = bits + 5 + n;
        if n > limit {
            println!("{n} bits, wire {wire}, rejected by length");
        } else {
            let frame = bits + 1 + n;
            let overhead = wire + 2 + 2 * (2 * (wire - 5) + 5) + 3;
            assert_eq!(overhead, 5 * wire - 5);
            println!("{n} bits, wire {wire}, frame {frame}, overhead {overhead}");
        }
    }
    assert_eq!(bits, 302);
}
