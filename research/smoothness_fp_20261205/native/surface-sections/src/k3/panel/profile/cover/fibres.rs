//! Rational base census. Label costs are computed before specialization.
use super::*;
mod evaluate;
mod report;
mod scan;

const CAP: i32 = 18;
struct Entry {
    v: Label,
    h: u8,
    extra: u8,
    word: Vec<i32>,
}

fn integral(v: &Label) -> Label {
    let mut a = *v;
    for i in 0..7 {
        let k = v[i] - if i == 0 { -2 * v[7] } else { v[7] };
        assert_eq!(k % 3, 0);
        a[i] = k / 3;
    }
    a
}

fn classify(id: usize, lat: &Lattice, folder: &str) -> (Vec<Label>, Vec<Entry>) {
    let mut ball = lat.through(CAP);
    ball.sort_unstable_by_key(|v| (lat.height(v), *v));
    let atoms: Vec<_> = ball
        .iter()
        .copied()
        .filter(|v| lat.height(v) == 4)
        .collect();
    let mut words = words::Words::new(lat, &atoms);
    let mut hist = BTreeMap::new();
    let mut entries = vec![];
    let mut output = String::from("id\theight\tlabel\tbasis\textra\tword\n");
    for v in ball.iter().copied().filter(|v| *v >= [0; 10]) {
        let h = lat.height(&v) as u8;
        let (extra, word) = words.shortest(v);
        *hist.entry((h, extra, word.len())).or_insert(0) += if h == 0 { 1 } else { 2 };
        writeln!(
            output,
            "{}\t{h}\t{}\t{}\t{extra}\t{}",
            entries.len() + 1,
            list(&v),
            list(&integral(&v)),
            list(&word)
        )
        .unwrap();
        entries.push(Entry {
            v,
            h,
            extra: extra as u8,
            word,
        });
    }
    assert_eq!(2 * entries.len() - 1, ball.len());
    for ((h, j, l), n) in hist {
        println!("LABEL {id} height={h} signed_extra_count={j} length={l} labels={n}");
    }
    std::fs::write(format!("{folder}/labels-{id}.tsv"), output).unwrap();
    std::fs::write(
        format!("{folder}/atoms-{id}.tsv"),
        atoms.iter().map(|v| list(v) + "\n").collect::<String>(),
    )
    .unwrap();
    (atoms, entries)
}

pub(in crate::k3::panel) fn run(
    id: usize,
    m: &Model,
    rank: usize,
    d: i128,
    folder: &str,
    labels_only: bool,
) {
    let g = Geometry::new(m);
    let e = Extra::new(m, &g, id);
    let lat = Lattice::certify(rank, d, e.as_ref());
    let (atoms, entries) = classify(id, &lat, folder);
    if !labels_only {
        report::census(id, &g, e.as_ref(), &atoms, &entries, folder);
    }
}
