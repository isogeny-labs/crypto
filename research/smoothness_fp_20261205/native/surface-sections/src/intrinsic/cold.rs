//! Cold coordinate-input height-six polynomial systems and witness replay.

use super::{gcd_degree, product, Model};
use crate::Fp;
use std::collections::BTreeMap;
use std::fmt::Write;

mod rur;

const NAMES: [&str; 16] = [
    "x1", "x2", "x3", "x4", "x5", "x6", "z", "y1", "y2", "y3", "y4", "y5", "y6", "y7", "y8", "y9",
];
const LOW: [&str; 6] = ["x1", "x2", "x3", "x4", "x5", "z"];
const FOUR: [u64; 5] = [1, 4, 6, 4, 1];
const SIX: [u64; 7] = [1, 6, 15, 20, 15, 6, 1];

struct Input {
    f: Fp,
    a: [u64; 9],
    b: [u64; 13],
    x0: u64,
    y0: u64,
}

impl Input {
    fn from_values(v: &[u64]) -> Self {
        assert_eq!(v.len(), 25, "p, A0..A8, B0..B12, x0, y0");
        let f = Fp { p: v[0] };
        assert!(f.p > 3 && crate::is_prime(f.p) && v[1..].iter().all(|&x| x < f.p));
        let input = Self {
            f,
            a: v[1..10].try_into().unwrap(),
            b: v[10..23].try_into().unwrap(),
            x0: v[23],
            y0: v[24],
        };
        let rhs = input.rhs(&[input.x0], 0);
        assert!(input.y0 != 0 && f.mul(input.y0, input.y0) == rhs[0]);
        assert_ne!(input.quadratic(), 0, "flex target");
        input
    }

    fn toy(x0: u64, y0: u64) -> Self {
        let model = Model::new(5);
        let mut v = vec![5];
        v.extend(&model.a);
        v.extend(&model.b);
        v.resize(23, 0);
        v.extend([x0, y0]);
        Self::from_values(&v)
    }

    fn tsv(&self) -> String {
        std::iter::once(self.f.p)
            .chain(self.a)
            .chain(self.b)
            .chain([self.x0, self.y0])
            .map(|v| v.to_string())
            .collect::<Vec<_>>()
            .join("\t")
    }

    fn quadratic(&self) -> u64 {
        let f = self.f;
        let inv = f.inv(f.mul(2, self.y0));
        let tangent = f.mul(inv, f.add(f.mul(3, f.mul(self.x0, self.x0)), self.a[0]));
        f.mul(inv, f.sub(f.mul(3, self.x0), f.mul(tangent, tangent)))
    }

    fn rhs(&self, x: &[u64], z: u64) -> [u64; 19] {
        let f = self.f;
        let z2 = product(f, &[1, z], &[1, z]);
        let z4 = product(f, &z2, &z2);
        let z6 = product(f, &z2, &z4);
        let cube = product(f, &product(f, x, x), x);
        let axz = product(f, &product(f, &self.a, x), &z4);
        let bz = product(f, &self.b, &z6);
        std::array::from_fn(|i| f.add(f.add(get(&cube, i), get(&axz, i)), get(&bz, i)))
    }

    fn prefix(&self, x: &[u64], z: u64, max: usize) -> [u64; 13] {
        let f = self.f;
        let inv = f.inv(f.mul(2, self.y0));
        let rhs = self.rhs(x, z);
        let mut y = [0; 13];
        y[0] = self.y0;
        for k in 1..=max {
            let mut cross = 0;
            for i in 1..k {
                cross = f.add(cross, f.mul(y[i], y[k - i]));
            }
            y[k] = f.mul(inv, f.sub(rhs[k], cross));
        }
        y
    }

    fn primitive(&self, x: &[u64; 7], z: u64) -> bool {
        (z != 0 || x[6] != 0) && gcd_degree(self.f, x.to_vec(), vec![1, z]) == 0
    }

    fn check(&self, x: &[u64; 7], y: &[u64; 10], z: u64) -> bool {
        x[0] == self.x0
            && y[0] == self.y0
            && self.primitive(x, z)
            && product(self.f, y, y) == self.rhs(x, z)
    }

    fn expand_coordinates(
        &self,
        chart: usize,
        values: &[u64],
    ) -> Option<([u64; 7], [u64; 10], u64)> {
        let mut x = [0; 7];
        x[0] = self.x0;
        let mut y = [0; 10];
        y[0] = self.y0;
        if (101..106).contains(&chart) {
            let depth = chart - 100;
            assert_eq!(values.len(), 16 - depth);
            x[1..].copy_from_slice(&values[..6]);
            let z = values[6];
            y.copy_from_slice(&self.prefix(&x, z, 9)[..10]);
            return (y[depth + 1..] == values[7..] && self.check(&x, &y, z)).then_some((x, y, z));
        }
        if chart == 0 {
            assert_eq!(values.len(), 16);
            x[1..].copy_from_slice(&values[..6]);
            y[1..].copy_from_slice(&values[7..]);
            return self.check(&x, &y, values[6]).then_some((x, y, values[6]));
        }
        assert_eq!(values.len(), 7);
        x[1..6].copy_from_slice(&values[..5]);
        let z = values[5];
        let f = self.f;
        let base = self.prefix(&x, z, 11);
        x[6] = 1;
        let probe = self.prefix(&x, z, 11);
        let a10 = f.sub(probe[10], base[10]);
        let a11 = f.sub(probe[11], base[11]);
        x[6] = match chart {
            10 if f.mul(a10, values[6]) == 1 => f.neg(f.mul(base[10], values[6])),
            11 if a10 == 0 && base[10] == 0 && f.mul(a11, values[6]) == 1 => {
                f.neg(f.mul(base[11], values[6]))
            }
            12 if a10 == 0 && a11 == 0 && base[10] == 0 && base[11] == 0 => values[6],
            _ => return None,
        };
        y.copy_from_slice(&self.prefix(&x, z, 9)[..10]);
        self.check(&x, &y, z).then_some((x, y, z))
    }
}

fn get(v: &[u64], i: usize) -> u64 {
    v.get(i).copied().unwrap_or(0)
}

type Mono = [u8; 16];
type Sparse = BTreeMap<Mono, u64>;

#[derive(Clone, Copy)]
struct Factor(u64, Option<usize>);

impl Factor {
    fn constant(c: u64) -> Self {
        Self(c, None)
    }
    fn variable(i: usize) -> Self {
        Self(1, Some(i))
    }
}

fn add(f: Fp, p: &mut Sparse, scale: u64, factors: impl IntoIterator<Item = Factor>) {
    let mut mono = [0; 16];
    let mut c = scale;
    for Factor(weight, index) in factors {
        c = f.mul(c, weight);
        if let Some(i) = index {
            mono[i] += 1;
        }
    }
    if c != 0 {
        let slot = p.entry(mono).or_default();
        *slot = f.add(*slot, c);
    }
}

fn x(input: &Input, i: usize) -> Factor {
    if i == 0 {
        Factor::constant(input.x0)
    } else {
        Factor::variable(i - 1)
    }
}

fn rhs_terms(input: &Input, k: usize, dx: usize) -> Sparse {
    let f = input.f;
    let mut p = Sparse::new();
    for i in 0..=k.min(dx) {
        for j in 0..=(k - i).min(dx) {
            let l = k - i - j;
            if l <= dx {
                add(f, &mut p, 1, [x(input, i), x(input, j), x(input, l)]);
            }
        }
    }
    for i in 0..=dx.min(k) {
        for (j, &c) in FOUR.iter().take(k - i + 1).enumerate() {
            let a = get(&input.a, k - i - j);
            add(
                f,
                &mut p,
                f.mul(a, c),
                std::iter::once(x(input, i)).chain(std::iter::repeat_n(Factor::variable(6), j)),
            );
        }
    }
    for (j, &c) in SIX.iter().take(k + 1).enumerate() {
        add(
            f,
            &mut p,
            f.mul(get(&input.b, k - j), c),
            std::iter::repeat_n(Factor::variable(6), j),
        );
    }
    p
}

fn direct_terms(input: &Input, k: usize) -> Sparse {
    let mut p = rhs_terms(input, k, 6);
    let y = |i| {
        if i == 0 {
            Factor::constant(input.y0)
        } else {
            Factor::variable(i + 6)
        }
    };
    for i in k.saturating_sub(9)..=k.min(9) {
        add(input.f, &mut p, input.f.neg(1), [y(i), y(k - i)]);
    }
    p
}

fn emit_saturated(input: &Input) -> String {
    let f = input.f;
    let rows = (1..=18)
        .map(|k| expression(&direct_terms(input, k)))
        .collect::<Vec<_>>();
    // z^6 X(-1/z) evaluates at the projective zero [-1:z] of s0+z*s1.
    // At z=0 it becomes X6 and therefore also treats the pole at infinity.
    let mut resultant = vec![(f.p - 1).to_string()];
    if input.x0 != 0 {
        resultant.push(format!("{}*z^6*inverse", input.x0));
    }
    for i in 1..=6 {
        let coefficient = if i % 2 == 0 { 1 } else { f.p - 1 };
        let z = match 6 - i {
            0 => String::new(),
            1 => "*z".into(),
            n => format!("*z^{n}"),
        };
        resultant.push(format!("{coefficient}*x{i}{z}*inverse"));
    }
    format!(
        "{},inverse\n{}\n{},\n{}\n",
        NAMES.join(","),
        f.p,
        rows.join(",\n"),
        resultant.join("+")
    )
}

fn derivative_terms(input: &Input, k: usize) -> Sparse {
    let mut p = Sparse::new();
    let f = input.f;
    for i in k.saturating_sub(5)..=k.min(5) {
        add(f, &mut p, 3, [x(input, i), x(input, k - i)]);
    }
    for (j, &c) in FOUR.iter().take(k + 1).enumerate() {
        add(
            f,
            &mut p,
            f.mul(get(&input.a, k - j), c),
            std::iter::repeat_n(Factor::variable(6), j),
        );
    }
    p
}

fn expression(poly: &Sparse) -> String {
    let mut terms = Vec::new();
    for (mono, &c) in poly {
        if c == 0 {
            continue;
        }
        let mut s = c.to_string();
        for (i, &exp) in mono.iter().enumerate().filter(|(_, e)| **e != 0) {
            write!(s, "*{}", NAMES[i]).unwrap();
            if exp != 1 {
                write!(s, "^{exp}").unwrap();
            }
        }
        terms.push(s);
    }
    if terms.is_empty() {
        "0".into()
    } else {
        terms.join("+")
    }
}

fn emit_direct(input: &Input) -> String {
    let rows = (1..=18)
        .map(|k| expression(&direct_terms(input, k)))
        .collect::<Vec<_>>();
    format!("{}\n{}\n{}\n", NAMES.join(","), input.f.p, rows.join(",\n"))
}

fn sum_terms(terms: impl IntoIterator<Item = String>) -> String {
    std::iter::once("0".into())
        .chain(terms)
        .collect::<Vec<_>>()
        .join("+")
}

fn emit_chart(input: &Input, chart: usize, format: &str) -> String {
    let f = input.f;
    let inv = f.inv(f.mul(2, input.y0));
    let aux = if chart == 12 { "v" } else { "w" };
    let names = LOW.into_iter().chain([aux]).collect::<Vec<_>>().join(",");
    let mut text = format!(
        "ring R={},({names}),dp;\nshort=0;\npoly u0={};\n",
        f.p, input.y0
    );
    for k in 1..=18 {
        writeln!(text, "poly r{k}={};", expression(&rhs_terms(input, k, 5))).unwrap();
    }
    for k in 0..=12 {
        writeln!(
            text,
            "poly g{k}={};",
            expression(&derivative_terms(input, k))
        )
        .unwrap();
    }
    for k in 1..=12 {
        let cross = sum_terms((1..k).map(|i| format!("u{i}*u{}", k - i)));
        writeln!(text, "poly u{k}={inv}*(r{k}-({cross}));").unwrap();
    }
    for k in 0..=6 {
        let cross = sum_terms((1..=k).map(|i| format!("2*u{i}*l{}", k - i)));
        writeln!(text, "poly l{k}={inv}*(g{k}-({cross}));").unwrap();
    }
    let mut constraints: Vec<String> = match chart {
        10 => vec!["w*l4-1".into(), "l4*u11-l5*u10".into()],
        11 => vec!["l4".into(), "u10".into(), "w*l5-1".into()],
        12 => vec![
            "l4".into(),
            "l5".into(),
            "u10".into(),
            "u11".into(),
            format!("u12+l6*v+{}*v^2", input.quadratic()),
        ],
        _ => unreachable!(),
    };
    let v = match chart {
        10 => "-u10*w",
        11 => "-u11*w",
        12 => "v",
        _ => unreachable!(),
    };
    writeln!(text, "poly vv={v};").unwrap();
    for k in 6..=9 {
        writeln!(text, "poly y{k}=u{k}+l{}*vv;", k - 6).unwrap();
    }
    for k in 12usize..=18 {
        let yy = sum_terms((k.saturating_sub(9)..=k.min(9)).map(|i| {
            let [i, j] = [i, k - i].map(|j| {
                if j < 6 {
                    format!("u{j}")
                } else {
                    format!("y{j}")
                }
            });
            format!("{i}*{j}")
        }));
        let quadratic = match k {
            12 => input.x0.to_string(),
            13..=17 => format!("x{}", k - 12),
            _ => "0".into(),
        };
        let cubic = if k == 18 { "-vv^3" } else { "" };
        constraints.push(format!(
            "({yy})-r{k}-g{}*vv-3*{quadratic}*vv^2{cubic}",
            k - 6
        ));
    }
    writeln!(text, "ideal J={};", constraints.join(",\n")).unwrap();
    match format {
        "singular" => text,
        "msolve" => {
            writeln!(text,"print(\"{names}\");\nprint({});\nint i;\nfor(i=1;i<size(J);i++){{print(string(J[i])+\",\");}}\nprint(string(J[size(J)]));\nquit;",f.p).unwrap();
            text
        }
        _ => panic!("format must be singular or msolve"),
    }
}

fn emit_partial(input: &Input, depth: usize) -> String {
    assert!((1..6).contains(&depth));
    let f = input.f;
    let inv = f.inv(f.mul(2, input.y0));
    let names = NAMES[..7]
        .iter()
        .chain(&NAMES[7 + depth..])
        .copied()
        .collect::<Vec<_>>()
        .join(",");
    let mut out = format!("ring R={},({names}),dp;\nshort=0;\n", f.p);
    for k in 1..=depth {
        let square = sum_terms((1..k).map(|i| format!("y{i}*y{}", k - i)));
        writeln!(
            out,
            "poly y{k}={inv}*({}-({square}));",
            expression(&rhs_terms(input, k, 6))
        )
        .unwrap();
    }
    let constraints = (depth + 1..=18)
        .map(|k| expression(&direct_terms(input, k)))
        .collect::<Vec<_>>();
    writeln!(out, "ideal J={};", constraints.join(",\n")).unwrap();
    writeln!(out,"print(\"{names}\");\nprint({});\nint i;\nfor(i=1;i<size(J);i++){{print(string(J[i])+\",\");}}\nprint(string(J[size(J)]));\nquit;",f.p).unwrap();
    out
}

fn bytes(s: &str) -> Vec<u64> {
    s.split(|c: char| c.is_ascii_whitespace() || c == ',')
        .filter(|s| !s.is_empty())
        .map(|v| v.parse().unwrap())
        .collect()
}

pub(crate) fn run_cold(args: &[String]) {
    let [mode, path, tail @ ..] = args else {
        panic!("usage: --k3-cold MODE INPUT [ARGS]")
    };
    if mode == "toy" {
        let [x, y] = bytes(path).try_into().unwrap();
        println!("{}", Input::toy(x, y).tsv());
        return;
    }
    let input = Input::from_values(&bytes(
        &std::fs::read_to_string(path).expect("read cold target"),
    ));
    match (mode.as_str(), tail) {
        ("direct", []) => print!("{}", emit_direct(&input)),
        ("saturated", []) => print!("{}", emit_saturated(&input)),
        ("geometric", [fixtures]) => {
            let target = crate::Pt {
                inf: false,
                x: input.x0,
                y: input.y0,
            };
            println!(
                "{}",
                super::higher::coordinate_control(fixtures, input.f.p, &input.a, &input.b, target)
            );
        }
        ("partial", [depth]) => print!("{}", emit_partial(&input, depth.parse().unwrap())),
        ("rur", [chart, output]) => println!(
            "{}",
            rur::replay(
                &input,
                chart.parse().unwrap(),
                &std::fs::read_to_string(output).expect("read msolve output")
            )
        ),
        ("chart", [n, format]) => print!("{}", emit_chart(&input, n.parse().unwrap(), format)),
        ("witness-chart", [coords]) => {
            let values = bytes(coords);
            let (mut x, _, z) = input
                .expand_coordinates(0, &values)
                .expect("replay witness before exporting its chart point");
            let v = x[6];
            x[6] = 0;
            let zero = input.prefix(&x, z, 11);
            x[6] = 1;
            let one = input.prefix(&x, z, 11);
            let f = input.f;
            let a10 = f.sub(one[10], zero[10]);
            let a11 = f.sub(one[11], zero[11]);
            let (chart, last) = if a10 != 0 {
                (10, f.inv(a10))
            } else if a11 != 0 {
                (11, f.inv(a11))
            } else {
                (12, v)
            };
            let mut coords = values[..5].to_vec();
            coords.extend([z, last]);
            assert!(input.expand_coordinates(chart, &coords).is_some());
            println!(r#"{{"chart":{chart},"coordinates":{coords:?}}}"#);
        }
        ("verify", [chart, coords]) => {
            let values = bytes(coords);
            if let Some((x, y, z)) = input.expand_coordinates(chart.parse().unwrap(), &values) {
                println!(r#"{{"x":{x:?},"y":{y:?},"z":[1,{z}]}}"#);
            } else {
                std::process::exit(2);
            }
        }
        _ => panic!("unknown cold solver mode or argument count"),
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn later_affine_and_quadratic_charts_recover_primitive_sections() {
        let f = Fp { p: 5 };
        for alpha in [0, 1] {
            // X=1+s^6, Y=2+s^9, Z=1, A=-3+alpha*s^5.
            // Choose B from the identity so that a10=0 and a11=alpha/(2*y0).
            let mut a = [0; 9];
            a[0] = 2;
            a[5] = alpha;
            let mut b = [0; 13];
            b[0] = 1;
            b[5] = f.neg(alpha);
            b[9] = 4;
            b[11] = f.neg(alpha);
            b[12] = 2;
            let data = std::iter::once(5)
                .chain(a)
                .chain(b)
                .chain([1, 2])
                .collect::<Vec<_>>();
            let input = Input::from_values(&data);
            let mut x = [1, 0, 0, 0, 0, 0, 0];
            let base = input.prefix(&x, 0, 11);
            x[6] = 1;
            let probe = input.prefix(&x, 0, 11);
            assert_eq!(base[10], 0);
            assert_eq!(probe[10], 0);
            let a11 = f.sub(probe[11], base[11]);
            let chart = if alpha != 0 { 11 } else { 12 };
            let param = if alpha != 0 { f.inv(a11) } else { 1 };
            let (actual, y, z) = input
                .expand_coordinates(chart, &[0, 0, 0, 0, 0, 0, param])
                .unwrap();
            assert_eq!((actual, y, z), (x, [2, 0, 0, 0, 0, 0, 0, 0, 0, 1], 0));
        }
    }

    #[test]
    fn exported_system_agrees_with_native_polynomial_identity() {
        let input = Input::toy(0, 3);
        let args = [3, 1, 3, 4, 4, 1, 0, 4, 1, 3, 0, 0, 0, 2, 1, 1];
        let f = input.f;
        assert!(input.expand_coordinates(0, &args).is_some());
        for k in 1..=18 {
            let value = direct_terms(&input, k).iter().fold(0, |acc, (mon, &c)| {
                let term = mon
                    .iter()
                    .zip(args)
                    .fold(c, |acc, (&e, v)| f.mul(acc, f.pow(v, e as u64)));
                f.add(acc, term)
            });
            assert_eq!(value, 0);
        }
        let mut x = [0, 3, 1, 3, 4, 4, 0];
        let zero = input.prefix(&x, 0, 11);
        x[6] = 1;
        let one = input.prefix(&x, 0, 11);
        let a10 = f.sub(one[10], zero[10]);
        let a11 = f.sub(one[11], zero[11]);
        let [chart, last] = if a10 != 0 {
            [10, f.inv(a10)]
        } else if a11 != 0 {
            [11, f.inv(a11)]
        } else {
            [12, 1]
        };
        assert_eq!(
            input.expand_coordinates(chart as usize, &[3, 1, 3, 4, 4, 0, last]),
            input.expand_coordinates(0, &args)
        );
    }
}
