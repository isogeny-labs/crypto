//! Read msolve 0.7 finite-field rational parametrizations and replay roots.

use super::{Input, LOW, NAMES};

#[derive(Debug)]
enum Value<'a> {
    Int(i64),
    Name(&'a str),
    List(Vec<Value<'a>>),
}

impl<'a> Value<'a> {
    fn int(&self) -> i64 {
        let Self::Int(n) = self else {
            panic!("expected integer in msolve output")
        };
        *n
    }
    fn name(&self) -> &'a str {
        let Self::Name(s) = self else {
            panic!("expected variable name in msolve output")
        };
        s
    }
    fn list(&self) -> &[Value<'a>] {
        let Self::List(v) = self else {
            panic!("expected list in msolve output")
        };
        v
    }
}

fn skip(input: &mut &str) {
    *input = input.trim_start();
}

fn parse<'a>(input: &mut &'a str) -> Value<'a> {
    skip(input);
    if let Some(rest) = input.strip_prefix('[') {
        *input = rest;
        let mut list = Vec::new();
        loop {
            skip(input);
            if let Some(rest) = input.strip_prefix(']') {
                *input = rest;
                return Value::List(list);
            }
            list.push(parse(input));
            skip(input);
            if let Some(rest) = input.strip_prefix(',') {
                *input = rest;
            } else {
                assert!(input.starts_with(']'));
            }
        }
    }
    if let Some(rest) = input.strip_prefix('\'') {
        let (name, tail) = rest
            .split_once('\'')
            .expect("closing quote in msolve output");
        *input = tail;
        return Value::Name(name);
    }
    let end = input
        .find(|c: char| !(c.is_ascii_digit() || c == '-'))
        .unwrap_or(input.len());
    let integer = input[..end].parse().expect("integer in msolve output");
    *input = &input[end..];
    Value::Int(integer)
}

fn polynomial(value: &Value<'_>, p: u64) -> Vec<u64> {
    let [degree, values] = value.list() else {
        panic!("msolve polynomial has two fields")
    };
    let values = values.list();
    if degree.int() < 0 {
        return vec![0];
    }
    assert_eq!(values.len(), degree.int() as usize + 1);
    values
        .iter()
        .map(|v| v.int().rem_euclid(p as i64) as u64)
        .collect()
}

pub(super) fn replay(input: &Input, chart: usize, text: &str) -> String {
    let mut remaining = text;
    let parsed = parse(&mut remaining);
    assert!(remaining.trim().trim_end_matches(':').is_empty());
    let top = parsed.list();
    let empty = top[0].int() == -1;
    if empty {
        return r#"{"status":"solver-reported-empty","roots":0,"witnesses":[]}"#.into();
    }
    if top[0].int() != 0 {
        return r#"{"status":"no-finite-parametrization","witnesses":[]}"#.into();
    }
    let [p, n, _, names, _, data] = top[1].list() else {
        panic!("unexpected msolve parametrization")
    };
    let f = input.f;
    let names: Vec<_> = names.list().iter().map(Value::name).collect();
    let n = n.int() as usize;
    assert_eq!(p.int() as u64, f.p);
    assert_eq!(names.len(), n);
    let specified = if chart == 0 {
        NAMES.to_vec()
    } else if (101..106).contains(&chart) {
        NAMES[..7]
            .iter()
            .chain(&NAMES[7 + chart - 100..])
            .copied()
            .collect()
    } else {
        LOW.into_iter()
            .chain([if chart == 12 { "v" } else { "w" }])
            .collect()
    };
    let order: Vec<_> = specified
        .iter()
        .map(|name| {
            names
                .iter()
                .position(|x| x == name)
                .expect("missing solver variable")
        })
        .collect();
    let [number, body] = data.list() else {
        panic!("expected one parametrization")
    };
    assert_eq!(number.int(), 1);
    let [elimination, denominator, coordinates] = body.list() else {
        panic!("malformed representation")
    };
    let elimination = polynomial(elimination, f.p);
    let denominator = polynomial(denominator, f.p);
    let coordinates: Vec<_> = coordinates
        .list()
        .iter()
        .map(|v| polynomial(&v.list()[0], f.p))
        .collect();
    assert_eq!(coordinates.len(), n - 1);
    let mut roots = 0;
    let mut unresolved = 0;
    let mut witnesses = Vec::new();
    let eval = |poly: &[u64], t| poly.iter().rev().fold(0, |acc, &c| f.add(f.mul(acc, t), c));
    for t in 0..f.p {
        if eval(&elimination, t) != 0 {
            continue;
        }
        roots += 1;
        let d = eval(&denominator, t);
        if d == 0 {
            unresolved += 1;
            continue;
        }
        let inv = f.neg(f.inv(d));
        let affine: Vec<_> = coordinates
            .iter()
            .map(|poly| f.mul(inv, eval(poly, t)))
            .chain([t])
            .collect();
        let values: Vec<_> = order.iter().map(|&j| affine[j]).collect();
        if let Some((x, y, z)) = input.expand_coordinates(chart, &values) {
            witnesses.push(format!(r#"{{"x":{x:?},"y":{y:?},"z":[1,{z}]}}"#));
        }
    }
    format!(
        r#"{{"status":"finite-parametrization","roots":{roots},"undefined_roots":{unresolved},"witnesses":[{}]}}"#,
        witnesses.join(",")
    )
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn accepts_parametrized_height_six_witness() {
        let input = Input::toy(0, 3);
        // x=3,1,3,4,4,1; z=0; y=4,1,3,0,0,0,2,1,1. The parameter is y9=1.
        let solver="[0,[5,16,1,['x1','x2','x3','x4','x5','x6','z','y1','y2','y3','y4','y5','y6','y7','y8','y9'],[],[1,[[1,[4,1]],[0,[1]],[[[0,[2]]],[[0,[4]]],[[0,[2]]],[[0,[1]]],[[0,[1]]],[[0,[4]]],[[0,[0]]],[[0,[1]]],[[0,[4]]],[[0,[2]]],[[0,[0]]],[[0,[0]]],[[0,[0]]],[[0,[3]]],[[0,[4]]]]]]]]:";
        assert!(replay(&input, 0, solver).contains("\"x\":[0, 3, 1, 3, 4, 4, 1]"));
        assert!(replay(&input, 0, "[-1]:").contains("solver-reported-empty"));
    }
}
