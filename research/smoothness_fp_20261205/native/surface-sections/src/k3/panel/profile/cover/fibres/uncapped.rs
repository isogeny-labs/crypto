//! Remove the cap on full-rank fixtures, retaining #7842 as the lower shells.
use super::*;
mod coset;
mod kernel;
mod length;
use kernel::*;
use std::io::Read;

fn parse(chunk: &[u8]) -> Pt {
    let get = |i| u16::from_le_bytes([chunk[i], chunk[i + 1]]) as u64;
    if get(2) == 65535 {
        INF
    } else {
        Pt {
            x: get(2),
            y: get(4),
            inf: false,
        }
    }
}

fn evaluate_label(c: Curve, basis: [Pt; 10], v: &Label) -> Pt {
    integral(v)
        .iter()
        .zip(basis)
        .fold(INF, |q, (&k, p)| c.add(q, c.mul(i64::from(k), p)))
}

pub(in crate::k3::panel) fn run(
    id: usize,
    m: &Model,
    rank: usize,
    d: i128,
    old: &str,
    folder: &str,
) {
    let g = Geometry::new(m);
    let e = Extra::new(m, &g, id);
    let lat = Lattice::certify(rank, d, e.as_ref());
    assert!(lat.outside.is_none());
    assert_eq!(rank, 9 + usize::from(e.is_some()));
    let gram = gram(&lat, rank);
    let plan = evaluate::Plan::new(&g, e.as_ref(), &[], &[]);
    let records = std::fs::read_to_string(format!("{old}/fibres-{id}.tsv")).unwrap();
    let mut input =
        std::io::BufReader::new(std::fs::File::open(format!("{old}/points-{id}.bin")).unwrap());
    let mut hist = BTreeMap::new();
    let mut ties = 0;
    let mut maxr = 0;
    let mut table = length::Table::new(&lat, id, old);
    let mut lens = BTreeMap::new();
    let mut data = String::new();
    for (s, line) in records.lines().skip(1).enumerate() {
        let s = s as u64;
        let row = line.split('\t').collect::<Vec<_>>();
        let c = evaluate::curve(&g, s);
        assert_eq!(row[1] == "singular", c.is_singular());
        if c.is_singular() {
            continue;
        }
        let number = |i: usize| row[i].parse::<usize>().unwrap();
        let mut bytes = vec![0; 16 * number(2)];
        input.read_exact(&mut bytes).unwrap();
        if number(4) == 0 {
            continue;
        }
        let (pts, _) = evaluate::basis(&g, e.as_ref(), c, s);
        let k = kernel::build(rank, pts, &plan, c, &gram);
        assert_eq!(k.size, number(3));
        let form = coset::Form::new(&k.basis, rank, &gram, k.size);
        let mut count = 0;
        for chunk in bytes.as_chunks::<16>().0 {
            if chunk[6] != 254 {
                continue;
            }
            let q = parse(chunk);
            if q.y > c.f.p / 2 {
                continue;
            }
            let n = if q.y == 0 { 1 } else { 2 };
            count += n;
            let a = coset::solve(&form, &k.basis, &k.lifts[index(q, c.f.p)], &gram);
            assert!(a.h > 18);
            *hist.entry(a.h).or_insert(0) += n;
            ties += a.labels.len();
            for v in &a.labels {
                assert_eq!(lat.height(v) as i64, a.h);
                assert_eq!(evaluate_label(c, pts, v), q);
                maxr = maxr.max(v[8].abs());
            }
            let best = a
                .labels
                .iter()
                .map(|v| {
                    let w = table.shortest(*v);
                    (w.len(), *v, w)
                })
                .min()
                .unwrap();
            *lens.entry(best.0).or_insert(0) += n;
            writeln!(
                data,
                "{s}\t{}\t{}\t{}\t{}",
                coords(q),
                a.h,
                a.labels.len(),
                format!("{}\t{}\t{}", best.0, list(&best.1), list(&best.2))
            )
            .unwrap();
        }
        assert_eq!(count, number(4));
    }
    println!("NEW {id} hist={hist:?} ties={ties} lens={lens:?} maxr={maxr}");
    std::fs::write(format!("{folder}/new-{id}.tsv"), data).unwrap();
}
