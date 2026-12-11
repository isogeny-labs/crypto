//! Adaptive certificates for specialization minima and covering heights.
use super::*;
mod audit;
mod witness;
mod words;
type Minima = HashMap<Pt, (i32, Vec<Label>)>;
use std::collections::BTreeMap;

pub(in crate::k3::panel) fn run(id: usize, m: &Model, rank: usize, product: i128, folder: &str) {
    let g = Geometry::new(m);
    let f = g.short.f;
    let extra = Extra::new(m, &g, id);
    let lat = Lattice::certify(rank, product, extra.as_ref());
    let order = m.fixture.order;
    let third = (1..3).map(|k| order * k + 1).find(|n| n % 3 == 0).unwrap() / 3;
    let fibre = Fibre {
        curve: g.short.fibre(0),
        points: std::array::from_fn(|j| match j {
            8 => value(f, &g.line, 0),
            9 => extra.as_ref().map_or(INF, |e| affine(f, &e.p, 0)),
            _ => value(f, &g.roots[j], 0),
        }),
        third: third as i64,
    };
    let mut cap = 0;
    let mut answers = HashMap::<Pt, (i32, Vec<Label>)>::new();
    let mut ops = 0;
    let mut layers = BTreeMap::new();
    let mut atoms = vec![];
    let mut counted = 0;
    loop {
        let mut shell = 0;
        let before = answers.len();
        let ball = lat.through(cap);
        let all = ball.len();
        for v in ball {
            counted += 1;
            if lat.height(&v) != cap {
                continue;
            }
            shell += 1;
            if cap == 4 {
                atoms.push(v);
            }
            let q = fibre.eval(&v, &mut ops);
            let best = answers.entry(q).or_insert((cap, vec![]));
            if best.0 == cap {
                best.1.push(v);
            }
        }
        layers.insert(cap, (shell, answers.len() - before));
        if answers.len() == order as usize {
            audit::check(&g, extra.as_ref(), cap, &mut answers, all);
            println!("COVER {id} cap={cap} all={all} labels_visited={counted} setup={ops} layers={layers:?}");
            break;
        }
        cap = if cap == 0 { 4 } else { cap + 2 };
    }
    let targets = fibre.targets();
    let mut words = words::Words::new(&lat, &atoms);
    let selected = words.analyze(id, folder, &targets, cap, &answers);
    witness::write(
        id,
        folder,
        &g,
        extra.as_ref(),
        &targets,
        &answers,
        &selected,
    );
}
