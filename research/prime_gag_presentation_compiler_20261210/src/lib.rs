use serde::{Deserialize, Serialize};
use sha2::{Digest, Sha256};
use std::collections::{BTreeMap, BTreeSet};

pub type Point = [u64; 2];
pub type Polynomial = BTreeMap<Vec<u32>, u64>;

#[derive(Clone, Debug, Deserialize, Serialize, PartialEq, Eq)]
pub struct CurveRecord {
    pub p: u64,
    pub a: u64,
    pub b: u64,
    pub group_order: u64,
    pub generator: Point,
}

#[derive(Clone, Debug, Deserialize, Serialize, PartialEq, Eq)]
pub struct Term {
    pub exponents: Vec<u32>,
    pub coefficient: u64,
}

#[derive(Clone, Debug, Deserialize, Serialize)]
pub struct System {
    pub id: String,
    pub p: u64,
    pub variables: Vec<String>,
    pub polynomials: Vec<Vec<Term>>,
    pub curve: CurveRecord,
    pub target: Point,
    pub base_x: Vec<u64>,
    pub base_points: Vec<Point>,
    pub h_low_to_high: Vec<u64>,
    pub arm: String,
    pub control_name: String,
    pub d: usize,
    pub fb_id: String,
    pub curve_slug: String,
    pub target_index: u64,
    pub signs: Option<[i8; 2]>,
    pub expected_roots: Vec<Vec<u64>>,
}

#[derive(Clone, Debug, Deserialize, Serialize)]
pub struct SystemBundle {
    pub schema: String,
    pub systems: Vec<System>,
}

#[derive(Clone, Debug, Deserialize)]
pub struct ProtocolCell {
    pub directory: String,
    pub p: u64,
    pub d: usize,
    pub systems: usize,
    pub role: String,
    pub systems_sha256: String,
}

#[derive(Clone, Debug, Deserialize)]
pub struct ProtocolInputs {
    pub generator_manifest_sha256: String,
    pub expected_systems: usize,
    pub cells: Vec<ProtocolCell>,
}

#[derive(Clone, Debug, Deserialize)]
pub struct ProtocolSolver {
    pub binary_sha256: String,
    pub flint_shared_object_sha256: String,
}

#[derive(Clone, Debug, Deserialize)]
pub struct Protocol {
    pub schema: String,
    pub protocol_id: String,
    pub state: String,
    pub inputs: ProtocolInputs,
    pub solver: ProtocolSolver,
}

#[derive(Clone, Copy, Debug, Deserialize, Serialize, PartialEq, Eq, PartialOrd, Ord)]
#[serde(rename_all = "kebab-case")]
pub enum Family {
    ContractedWire,
    RetainedWire,
}

impl Family {
    pub fn as_str(self) -> &'static str {
        match self {
            Self::ContractedWire => "contracted-wire",
            Self::RetainedWire => "retained-wire",
        }
    }
}

#[derive(Clone, Debug, Serialize)]
struct CanonicalPredicate<'a> {
    schema: &'static str,
    field: u64,
    curve_a: u64,
    curve_b: u64,
    target: Point,
    base_x: &'a [u64],
    h_low_to_high: &'a [u64],
    complete_graph: bool,
}

#[derive(Clone, Debug, Serialize, PartialEq, Eq)]
pub struct StructuralFeatures {
    pub field_bit_length: u32,
    pub d: usize,
    pub presentation_family: String,
    pub variable_count: usize,
    pub equation_count: usize,
    pub degree_multiset: Vec<u32>,
    pub term_count_multiset: Vec<usize>,
    pub support_incidence: Vec<Vec<usize>>,
    pub support_cuts: Vec<usize>,
    pub variable_order: Vec<String>,
    pub primal_degree_sequence: Vec<usize>,
    pub induced_width: usize,
    pub support_sha256: String,
}

#[derive(Clone, Debug)]
pub struct CompiledSystem {
    pub source_id: String,
    pub family: Family,
    pub canonical_variables: Vec<String>,
    pub polynomials: Vec<Polynomial>,
    pub predicate_sha256: String,
}

#[derive(Clone, Debug, Deserialize, Serialize, PartialEq, Eq)]
pub struct F4Round {
    pub degree: u32,
    pub selected_pairs: u64,
    pub pairs: u64,
    pub rows: u64,
    pub columns: u64,
}

#[derive(Clone, Debug, Deserialize, Serialize, PartialEq)]
pub struct ParsedMsolve {
    pub rounds: Vec<F4Round>,
    pub f4_cells: u64,
    pub max_degree: Option<u32>,
    pub quotient_dimension: Option<u64>,
    pub no_solution: bool,
    pub positive_dimensional: bool,
    pub genericity_failed: bool,
    pub reported_elapsed_seconds: Option<f64>,
    pub reported_cpu_seconds: Option<f64>,
}

fn digest(bytes: &[u8]) -> String {
    format!("{:x}", Sha256::digest(bytes))
}

fn mod_i128(value: i128, p: u64) -> u64 {
    value.rem_euclid(p as i128) as u64
}

fn add_term(poly: &mut Polynomial, exponents: &[u32], coefficient: i128, p: u64) {
    let coefficient = mod_i128(coefficient, p);
    let current = poly.get(exponents).copied().unwrap_or(0);
    let value = ((current as u128 + coefficient as u128) % p as u128) as u64;
    if value == 0 {
        poly.remove(exponents);
    } else {
        poly.insert(exponents.to_vec(), value);
    }
}

pub fn canonical_polynomial(
    terms: &[Term],
    p: u64,
    variables: usize,
) -> Result<Polynomial, String> {
    let mut out = Polynomial::new();
    for term in terms {
        if term.exponents.len() != variables {
            return Err("term exponent width disagrees with variable count".into());
        }
        add_term(&mut out, &term.exponents, term.coefficient as i128, p);
    }
    Ok(out)
}

#[cfg(test)]
fn polynomial_to_terms(poly: &Polynomial) -> Vec<Term> {
    poly.iter()
        .map(|(exponents, coefficient)| Term {
            exponents: exponents.clone(),
            coefficient: *coefficient,
        })
        .collect()
}

fn multiply_univariate(left: &[u64], right: &[u64], p: u64) -> Vec<u64> {
    let mut out = vec![0u64; left.len() + right.len() - 1];
    for (i, a) in left.iter().enumerate() {
        for (j, b) in right.iter().enumerate() {
            out[i + j] = ((out[i + j] as u128 + *a as u128 * *b as u128) % p as u128) as u64;
        }
    }
    while out.len() > 1 && out.last() == Some(&0) {
        out.pop();
    }
    out
}

fn membership_coefficients(base_x: &[u64], p: u64) -> Vec<u64> {
    base_x.iter().fold(vec![1], |poly, root| {
        multiply_univariate(&poly, &[(p - root % p) % p, 1], p)
    })
}

fn graph_coefficients(curve: &CurveRecord, h: &[u64]) -> Vec<u64> {
    let mut graph = multiply_univariate(h, h, curve.p);
    if graph.len() < 4 {
        graph.resize(4, 0);
    }
    graph[0] = mod_i128(graph[0] as i128 - curve.b as i128, curve.p);
    graph[1] = mod_i128(graph[1] as i128 - curve.a as i128, curve.p);
    graph[3] = mod_i128(graph[3] as i128 - 1, curve.p);
    while graph.len() > 1 && graph.last() == Some(&0) {
        graph.pop();
    }
    let leading = *graph.last().expect("graph polynomial is nonempty");
    let inverse = mod_inverse(leading, curve.p).expect("prime-field leading coefficient");
    for coefficient in &mut graph {
        *coefficient = ((*coefficient as u128 * inverse as u128) % curve.p as u128) as u64;
    }
    graph
}

fn univariate_in_slot(coefficients: &[u64], slot: usize, variables: usize) -> Polynomial {
    let mut out = Polynomial::new();
    for (degree, coefficient) in coefficients.iter().enumerate() {
        if *coefficient != 0 {
            let mut exponents = vec![0; variables];
            exponents[slot] = degree as u32;
            out.insert(exponents, *coefficient);
        }
    }
    out
}

pub fn dense_polynomials(curve: &CurveRecord, base_x: &[u64], r: u64) -> Vec<Polynomial> {
    let membership = membership_coefficients(base_x, curve.p);
    let mut s3 = Polynomial::new();
    let a = curve.a as i128;
    let b = curve.b as i128;
    let r = r as i128;
    for (exponents, coefficient) in [
        ([2, 2], 1),
        ([1, 1], -2 * a - 2 * r * r),
        ([0, 0], a * a - 4 * b * r),
        ([2, 1], -2 * r),
        ([1, 2], -2 * r),
        ([2, 0], r * r),
        ([0, 2], r * r),
        ([1, 0], -2 * a * r - 4 * b),
        ([0, 1], -2 * a * r - 4 * b),
    ] {
        add_term(&mut s3, &exponents, coefficient, curve.p);
    }
    vec![
        univariate_in_slot(&membership, 0, 2),
        univariate_in_slot(&membership, 1, 2),
        s3,
    ]
}

pub fn secant_polynomials(
    curve: &CurveRecord,
    h: &[u64],
    base_x: &[u64],
    target: Point,
    signs: [i8; 2],
    complete_graph: bool,
) -> Vec<Polynomial> {
    let p = curve.p;
    let r = target[0] as i128;
    let s = target[1] as i128;
    let mut first = Polynomial::new();
    for (exponents, coefficient) in [
        ([0, 0, 2], 1),
        ([1, 0, 0], -1),
        ([0, 1, 0], -1),
        ([0, 0, 0], -r),
    ] {
        add_term(&mut first, &exponents, coefficient, p);
    }
    let mut second = Polynomial::new();
    for (exponents, coefficient) in [
        ([1, 1, 0], 1),
        ([0, 0, 2], -r),
        ([0, 0, 1], -2 * s),
        ([0, 0, 0], -r * r - curve.a as i128),
    ] {
        add_term(&mut second, &exponents, coefficient, p);
    }
    let membership = membership_coefficients(base_x, p);
    let mut out = vec![first, second];
    for (slot, sign) in signs.iter().enumerate() {
        let mut line = Polynomial::new();
        for (degree, coefficient) in h.iter().enumerate() {
            let mut exponents = [0, 0, 0];
            exponents[slot] = degree as u32;
            add_term(
                &mut line,
                &exponents,
                *sign as i128 * *coefficient as i128,
                p,
            );
        }
        let mut mx = [0, 0, 1];
        mx[slot] = 1;
        add_term(&mut line, &mx, -1, p);
        add_term(&mut line, &[0, 0, 1], r, p);
        add_term(&mut line, &[0, 0, 0], s, p);
        out.push(line);
        if !complete_graph {
            out.push(univariate_in_slot(&membership, slot, 3));
        }
    }
    out
}

fn canonical_predicate_hash(system: &System, complete_graph: bool) -> Result<String, String> {
    let predicate = CanonicalPredicate {
        schema: "prime-two-summand-ir/v1",
        field: system.p,
        curve_a: system.curve.a,
        curve_b: system.curve.b,
        target: system.target,
        base_x: &system.base_x,
        h_low_to_high: &system.h_low_to_high,
        complete_graph,
    };
    serde_json::to_vec(&predicate)
        .map(|bytes| digest(&bytes))
        .map_err(|error| error.to_string())
}

pub fn compile_system(system: &System) -> Result<CompiledSystem, String> {
    if system.p != system.curve.p {
        return Err(format!("{} has inconsistent field metadata", system.id));
    }
    if system.base_x.len() != 2 * system.d {
        return Err(format!("{} has unexpected base-x cardinality", system.id));
    }
    let complete_graph = system.control_name == "candidate";
    if complete_graph
        && membership_coefficients(&system.base_x, system.p)
            != graph_coefficients(&system.curve, &system.h_low_to_high)
    {
        return Err(format!(
            "{} does not prove the complete graph identity",
            system.id
        ));
    }
    let (family, variables, generated) = match system.signs {
        None => (
            Family::ContractedWire,
            vec!["x".to_string(), "z".to_string()],
            dense_polynomials(&system.curve, &system.base_x, system.target[0]),
        ),
        Some(signs) => (
            Family::RetainedWire,
            vec!["x".to_string(), "z".to_string(), "m".to_string()],
            secant_polynomials(
                &system.curve,
                &system.h_low_to_high,
                &system.base_x,
                system.target,
                signs,
                complete_graph,
            ),
        ),
    };
    if system.variables != variables {
        return Err(format!("{} has unexpected variables", system.id));
    }
    let serialized = system
        .polynomials
        .iter()
        .map(|terms| canonical_polynomial(terms, system.p, variables.len()))
        .collect::<Result<Vec<_>, _>>()?;
    if serialized != generated {
        return Err(format!("{} disagrees with regenerated lowering", system.id));
    }
    Ok(CompiledSystem {
        source_id: system.id.clone(),
        family,
        canonical_variables: variables,
        polynomials: generated,
        predicate_sha256: canonical_predicate_hash(system, complete_graph)?,
    })
}

pub fn legal_orders(family: Family) -> Vec<Vec<String>> {
    match family {
        Family::ContractedWire => vec![vec!["x", "z"], vec!["z", "x"]],
        Family::RetainedWire => vec![
            vec!["x", "z", "m"],
            vec!["x", "m", "z"],
            vec!["z", "x", "m"],
            vec!["z", "m", "x"],
            vec!["m", "x", "z"],
            vec!["m", "z", "x"],
        ],
    }
    .into_iter()
    .map(|order| order.into_iter().map(str::to_string).collect())
    .collect()
}

fn order_indices(canonical: &[String], order: &[String]) -> Result<Vec<usize>, String> {
    if canonical.len() != order.len() {
        return Err("variable order has wrong width".into());
    }
    let mut seen = BTreeSet::new();
    let mut indices = Vec::with_capacity(order.len());
    for name in order {
        let index = canonical
            .iter()
            .position(|candidate| candidate == name)
            .ok_or_else(|| format!("unknown variable {name}"))?;
        if !seen.insert(index) {
            return Err(format!("duplicate variable {name}"));
        }
        indices.push(index);
    }
    Ok(indices)
}

pub fn permute_polynomial(
    polynomial: &Polynomial,
    canonical: &[String],
    order: &[String],
) -> Result<Polynomial, String> {
    let indices = order_indices(canonical, order)?;
    let mut out = Polynomial::new();
    for (exponents, coefficient) in polynomial {
        if exponents.len() != canonical.len() {
            return Err("polynomial exponent width disagrees with variables".into());
        }
        out.insert(
            indices.iter().map(|index| exponents[*index]).collect(),
            *coefficient,
        );
    }
    Ok(out)
}

pub fn evaluate(polynomial: &Polynomial, point: &[u64], p: u64) -> u64 {
    polynomial
        .iter()
        .fold(0u64, |sum, (exponents, coefficient)| {
            let term = point
                .iter()
                .zip(exponents)
                .fold(*coefficient, |value, (x, degree)| {
                    (0..*degree).fold(value, |product, _| {
                        ((product as u128 * *x as u128) % p as u128) as u64
                    })
                });
            ((sum as u128 + term as u128) % p as u128) as u64
        })
}

pub fn render_msolve(
    compiled: &CompiledSystem,
    order: &[String],
    p: u64,
) -> Result<String, String> {
    order_indices(&compiled.canonical_variables, order)?;
    let mut rendered = format!("{}\n{}\n", order.join(","), p);
    for (polynomial_index, polynomial) in compiled.polynomials.iter().enumerate() {
        let polynomial = permute_polynomial(polynomial, &compiled.canonical_variables, order)?;
        if polynomial.is_empty() {
            return Err("cannot render the zero polynomial".into());
        }
        let mut terms = Vec::new();
        for (exponents, coefficient) in polynomial.iter().rev() {
            let mut factors = Vec::new();
            if *coefficient != 1 || exponents.iter().all(|degree| *degree == 0) {
                factors.push(coefficient.to_string());
            }
            for (name, degree) in order.iter().zip(exponents) {
                match degree {
                    0 => {}
                    1 => factors.push(name.clone()),
                    _ => factors.push(format!("{name}^{degree}")),
                }
            }
            terms.push(factors.join("*"));
        }
        rendered.push_str(&terms.join("+"));
        if polynomial_index + 1 != compiled.polynomials.len() {
            rendered.push_str(",\n");
        } else {
            rendered.push('\n');
        }
    }
    Ok(rendered)
}

fn total_degree(polynomial: &Polynomial) -> u32 {
    polynomial
        .keys()
        .map(|exponents| exponents.iter().sum())
        .max()
        .unwrap_or(0)
}

fn primal_graph(polynomials: &[Polynomial], variables: usize) -> Vec<BTreeSet<usize>> {
    let mut graph = vec![BTreeSet::new(); variables];
    for polynomial in polynomials {
        for exponents in polynomial.keys() {
            let used: Vec<_> = exponents
                .iter()
                .enumerate()
                .filter_map(|(index, degree)| (*degree != 0).then_some(index))
                .collect();
            for (position, left) in used.iter().enumerate() {
                for right in used.iter().skip(position + 1) {
                    graph[*left].insert(*right);
                    graph[*right].insert(*left);
                }
            }
        }
    }
    graph
}

fn min_fill_width(graph: &[BTreeSet<usize>], order: &[usize]) -> usize {
    let mut graph = graph.to_vec();
    let mut active: BTreeSet<_> = (0..graph.len()).collect();
    let mut width = 0;
    for vertex in order {
        let neighbors: Vec<_> = graph[*vertex]
            .iter()
            .copied()
            .filter(|candidate| active.contains(candidate))
            .collect();
        width = width.max(neighbors.len());
        for (position, left) in neighbors.iter().enumerate() {
            for right in neighbors.iter().skip(position + 1) {
                graph[*left].insert(*right);
                graph[*right].insert(*left);
            }
        }
        active.remove(vertex);
    }
    width
}

pub fn structural_features(
    system: &System,
    compiled: &CompiledSystem,
    order: &[String],
) -> Result<StructuralFeatures, String> {
    let indices = order_indices(&compiled.canonical_variables, order)?;
    let mut degree_multiset: Vec<_> = compiled.polynomials.iter().map(total_degree).collect();
    degree_multiset.sort_unstable();
    let mut term_count_multiset: Vec<_> = compiled.polynomials.iter().map(BTreeMap::len).collect();
    term_count_multiset.sort_unstable();
    let mut support_incidence = Vec::new();
    for polynomial in &compiled.polynomials {
        let mut variables = BTreeSet::new();
        for exponents in polynomial.keys() {
            for (index, degree) in exponents.iter().enumerate() {
                if *degree != 0 {
                    variables.insert(index);
                }
            }
        }
        support_incidence.push(variables.into_iter().collect());
    }
    let graph = primal_graph(&compiled.polynomials, compiled.canonical_variables.len());
    let mut support_cuts = Vec::new();
    let mut left = BTreeSet::new();
    for vertex in &indices {
        left.insert(*vertex);
        let mut crossing = 0;
        for source in &left {
            crossing += graph[*source]
                .iter()
                .filter(|target| !left.contains(target))
                .count();
        }
        support_cuts.push(crossing);
    }
    let mut primal_degree_sequence: Vec<_> = graph.iter().map(BTreeSet::len).collect();
    primal_degree_sequence.sort_unstable();
    let support = serde_json::json!({
        "schema": "prime-gag-support/v1",
        "field_bit_length": 64 - system.p.leading_zeros(),
        "d": system.d,
        "family": compiled.family.as_str(),
        "variables": compiled.canonical_variables,
        "supports": compiled.polynomials.iter().map(|polynomial| polynomial.keys().collect::<Vec<_>>()).collect::<Vec<_>>(),
    });
    let support_sha256 = digest(&serde_json::to_vec(&support).map_err(|error| error.to_string())?);
    Ok(StructuralFeatures {
        field_bit_length: 64 - system.p.leading_zeros(),
        d: system.d,
        presentation_family: compiled.family.as_str().to_string(),
        variable_count: compiled.canonical_variables.len(),
        equation_count: compiled.polynomials.len(),
        degree_multiset,
        term_count_multiset,
        support_incidence,
        support_cuts,
        variable_order: order.to_vec(),
        primal_degree_sequence,
        induced_width: min_fill_width(&graph, &indices),
        support_sha256,
    })
}

pub fn parse_msolve(stdout: &str, stderr: &str, output: &str) -> ParsedMsolve {
    let mut rounds = Vec::new();
    for line in stdout.lines() {
        let fields: Vec<_> = line.split_whitespace().collect();
        if fields.len() < 7 || fields[4] != "x" || !fields[6].ends_with('%') {
            continue;
        }
        let parsed = (
            fields[0].parse::<u32>(),
            fields[1].parse::<u64>(),
            fields[2].parse::<u64>(),
            fields[3].parse::<u64>(),
            fields[5].parse::<u64>(),
        );
        if let (Ok(degree), Ok(selected_pairs), Ok(pairs), Ok(rows), Ok(columns)) = parsed {
            rounds.push(F4Round {
                degree,
                selected_pairs,
                pairs,
                rows,
                columns,
            });
        }
    }
    let quotient_dimension = stdout
        .lines()
        .chain(stderr.lines())
        .find_map(|line| line.trim().strip_prefix("Dimension of quotient:"))
        .and_then(|value| value.trim().parse().ok());
    let f4_cells = rounds
        .iter()
        .map(|round| round.rows.saturating_mul(round.columns))
        .sum();
    let max_degree = rounds.iter().map(|round| round.degree).max();
    let reported_times = stdout
        .lines()
        .chain(stderr.lines())
        .find_map(|line| {
            let fields: Vec<_> = line.split_whitespace().collect();
            if fields.len() >= 10
                && fields[0] == "msolve"
                && fields[1] == "overall"
                && fields[2] == "time"
                && fields[5] == "(elapsed)"
                && fields[6] == "/"
                && fields[9] == "(cpu)"
            {
                Some((fields[3].parse().ok(), fields[7].parse().ok()))
            } else {
                None
            }
        })
        .unwrap_or((None, None));
    let compact_output = output.split_whitespace().collect::<String>();
    ParsedMsolve {
        rounds,
        f4_cells,
        max_degree,
        quotient_dimension,
        no_solution: compact_output == "[-1]:",
        positive_dimensional: compact_output.starts_with("[1,")
            && compact_output.contains(",-1,[]]:"),
        genericity_failed: stdout.contains("Computation failed")
            || stderr.contains("Computation failed"),
        reported_elapsed_seconds: reported_times.0,
        reported_cpu_seconds: reported_times.1,
    }
}

fn mod_inverse(value: u64, p: u64) -> Result<u64, String> {
    if value == 0 {
        return Err("division by zero".into());
    }
    let (mut old_r, mut r) = (p as i128, value as i128);
    let (mut old_t, mut t) = (0i128, 1i128);
    while r != 0 {
        let quotient = old_r / r;
        (old_r, r) = (r, old_r - quotient * r);
        (old_t, t) = (t, old_t - quotient * t);
    }
    if old_r != 1 {
        return Err("noninvertible denominator".into());
    }
    Ok(mod_i128(old_t, p))
}

pub fn point_add(
    curve: &CurveRecord,
    left: Point,
    right: Point,
) -> Result<(Option<Point>, Option<u64>), String> {
    let p = curve.p;
    if left[0] == right[0] && (left[1] + right[1]).is_multiple_of(p) {
        return Ok((None, None));
    }
    let (numerator, denominator) = if left == right {
        (
            ((3u128 * left[0] as u128 * left[0] as u128 + curve.a as u128) % p as u128) as u64,
            (2 * left[1]) % p,
        )
    } else {
        ((right[1] + p - left[1]) % p, (right[0] + p - left[0]) % p)
    };
    let slope = ((numerator as u128 * mod_inverse(denominator, p)? as u128) % p as u128) as u64;
    let x = mod_i128(
        slope as i128 * slope as i128 - left[0] as i128 - right[0] as i128,
        p,
    );
    let y = mod_i128(
        slope as i128 * (left[0] as i128 - x as i128) - left[1] as i128,
        p,
    );
    Ok((Some([x, y]), Some(slope)))
}

pub fn eval_univariate(coefficients: &[u64], x: u64, p: u64) -> u64 {
    coefficients.iter().rev().fold(0, |value, coefficient| {
        ((value as u128 * x as u128 + *coefficient as u128) % p as u128) as u64
    })
}

#[cfg(test)]
mod tests {
    use super::*;

    fn fixture_curve() -> CurveRecord {
        CurveRecord {
            p: 17,
            a: 2,
            b: 2,
            group_order: 19,
            generator: [0, 6],
        }
    }

    fn roots(polynomials: &[Polynomial], p: u64, width: usize) -> BTreeSet<Vec<u64>> {
        fn visit(
            polynomials: &[Polynomial],
            p: u64,
            width: usize,
            point: &mut Vec<u64>,
            out: &mut BTreeSet<Vec<u64>>,
        ) {
            if point.len() == width {
                if polynomials
                    .iter()
                    .all(|polynomial| evaluate(polynomial, point, p) == 0)
                {
                    out.insert(point.clone());
                }
                return;
            }
            for value in 0..p {
                point.push(value);
                visit(polynomials, p, width, point, out);
                point.pop();
            }
        }
        let mut out = BTreeSet::new();
        visit(polynomials, p, width, &mut Vec::new(), &mut out);
        out
    }

    #[test]
    fn f17_lowerings_have_exact_same_projection() {
        let curve = fixture_curve();
        let base_x = [5, 6, 10, 16];
        let h = [9, 9, 4];
        assert_eq!(
            membership_coefficients(&base_x, 17),
            graph_coefficients(&curve, &h)
        );
        let dense = roots(&dense_polynomials(&curve, &base_x, 10), 17, 2);
        let mut projected = BTreeSet::new();
        for signs in [[1, 1], [1, -1], [-1, 1], [-1, -1]] {
            for root in roots(
                &secant_polynomials(&curve, &h, &base_x, [10, 6], signs, true),
                17,
                3,
            ) {
                projected.insert(vec![root[0], root[1]]);
                let left_y = if signs[0] == 1 {
                    eval_univariate(&h, root[0], 17)
                } else {
                    mod_i128(-(eval_univariate(&h, root[0], 17) as i128), 17)
                };
                let right_y = if signs[1] == 1 {
                    eval_univariate(&h, root[1], 17)
                } else {
                    mod_i128(-(eval_univariate(&h, root[1], 17) as i128), 17)
                };
                let (sum, slope) =
                    point_add(&curve, [root[0], left_y], [root[1], right_y]).unwrap();
                assert_eq!(sum, Some([10, 6]));
                assert_eq!(slope, Some(root[2]));
            }
        }
        assert!(!dense.is_empty());
        assert_eq!(projected, dense);
        assert!(dense.contains(&vec![5, 6]));
    }

    #[test]
    fn variable_permutation_preserves_evaluation() {
        let curve = fixture_curve();
        let polynomials =
            secant_polynomials(&curve, &[9, 9, 4], &[5, 6, 10, 16], [10, 6], [1, 1], true);
        let canonical = vec!["x".into(), "z".into(), "m".into()];
        let order = vec!["m".into(), "x".into(), "z".into()];
        for polynomial in polynomials {
            let permuted = permute_polynomial(&polynomial, &canonical, &order).unwrap();
            assert_eq!(
                evaluate(&polynomial, &[5, 6, 2], 17),
                evaluate(&permuted, &[2, 5, 6], 17)
            );
        }
    }

    #[test]
    fn parser_counts_only_round_rows() {
        let stdout = "deg sel pairs mat density\n 2 3 4 5 x 7 50.0% 1 new\n 3 1 0 11 x 13 10.0% 2 new\nDimension of quotient: 4\nmsolve overall time 0.02 sec (elapsed) / 0.01 sec (cpu)\n";
        let parsed = parse_msolve(stdout, "", "[0,[]]:");
        assert_eq!(parsed.f4_cells, 5 * 7 + 11 * 13);
        assert_eq!(parsed.max_degree, Some(3));
        assert_eq!(parsed.quotient_dimension, Some(4));
        assert_eq!(parsed.reported_elapsed_seconds, Some(0.02));
        assert_eq!(parsed.reported_cpu_seconds, Some(0.01));
        assert!(!parsed.no_solution);
        assert!(!parsed.positive_dimensional);
    }

    #[test]
    fn parser_marks_positive_dimension_without_calling_it_unsatisfiable() {
        let parsed = parse_msolve("", "", "[1, 2, -1,[]]:\n");
        assert!(parsed.positive_dimensional);
        assert!(!parsed.no_solution);
        assert_eq!(parsed.quotient_dimension, None);
    }

    #[test]
    fn malformed_order_is_rejected() {
        let polynomial = univariate_in_slot(&[1, 1], 0, 2);
        let canonical = vec!["x".into(), "z".into()];
        assert!(permute_polynomial(&polynomial, &canonical, &["x".into(), "x".into()]).is_err());
    }

    #[test]
    fn polynomial_terms_round_trip() {
        let polynomial = univariate_in_slot(&[3, 0, 1], 1, 2);
        let terms = polynomial_to_terms(&polynomial);
        assert_eq!(canonical_polynomial(&terms, 17, 2).unwrap(), polynomial);
    }
}
