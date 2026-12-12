//! Exact checks for Boolean graph presentations. Run with rustc --test -O.
use std::collections::VecDeque;

type Edge = (usize, usize);
type Series = Vec<usize>;

fn edges(n: usize) -> Vec<Edge> {
    (0..n)
        .flat_map(|i| (i + 1..n).map(move |j| (i, j)))
        .collect()
}

// A triple (i,j,k) stands for z_i z_j - z_k.
fn equations(n: usize, graph: &[Edge]) -> Vec<(usize, usize, usize)> {
    let mut eq: Vec<_> = (0..n + graph.len()).map(|v| (v, v, v)).collect();
    for (e, &(i, j)) in graph.iter().enumerate() {
        let u = n + e;
        eq.extend([(i, j, u), (i, u, u), (j, u, u)]);
    }
    eq
}

// Count squarefree monomials by including or excluding the first variable.
// Including it rules out every variable paired with it in a leading form.
fn listed(n: usize, graph: &[Edge]) -> Series {
    let vars = n + graph.len();
    let mut forbidden = vec![0usize; vars];
    for (i, j, _) in equations(n, graph) {
        assert_eq!(forbidden[i] & (1 << j), 0);
        forbidden[i] |= 1 << j;
        forbidden[j] |= 1 << i;
    }
    assert!(forbidden.iter().enumerate().all(|(i, m)| m & (1 << i) != 0));
    fn visit(remaining: usize, degree: usize, forbidden: &[usize], h: &mut Series) {
        if remaining == 0 {
            if h.len() <= degree {
                h.resize(degree + 1, 0);
            }
            h[degree] += 1;
            return;
        }
        let i = remaining.trailing_zeros() as usize;
        visit(remaining & (remaining - 1), degree, forbidden, h);
        visit(remaining & !forbidden[i], degree + 1, forbidden, h);
    }
    let mut h = vec![];
    visit((1 << vars) - 1, 0, &forbidden, &mut h);
    h
}

// Multiplication in the squarefree function basis is union of supports.
fn distances(n: usize, graph: &[Edge]) -> Vec<usize> {
    let mut factors: Vec<_> = (0..n).map(|v| 1usize << v).collect();
    factors.extend(graph.iter().map(|&(i, j)| (1usize << i) | (1usize << j)));
    let mut d = vec![usize::MAX; 1 << n];
    d[0] = 0;
    let mut queue = VecDeque::from([0]);
    while let Some(a) = queue.pop_front() {
        for b in &factors {
            if d[a | b] == usize::MAX {
                d[a | b] = d[a] + 1;
                queue.push_back(a | b);
            }
        }
    }
    d
}

fn histogram(d: &[usize]) -> Series {
    let mut h = vec![0; d.iter().max().unwrap() + 1];
    for &k in d {
        h[k] += 1;
    }
    h
}

fn check_graph(n: usize, graph: &[Edge]) -> (usize, usize, usize) {
    let mut degree = vec![0; n];
    for &(i, j) in graph {
        degree[i] += 1;
        degree[j] += 1;
    }
    let costs = distances(n, graph);
    let mut nu = vec![0; 1 << n];
    let mut predicted = vec![];
    for a in 0usize..1 << n {
        let mut free = 0;
        for &(i, j) in graph {
            let e = (1 << i) | (1 << j);
            if a & e == e {
                nu[a] = nu[a].max(1 + nu[a ^ e]);
            }
            if a & e == 0 {
                free += 1;
            }
        }
        let size = a.count_ones() as usize;
        assert_eq!(costs[a], size - nu[a], "{graph:?}, subset {a}");
        if nu[a] == 0 {
            // Add t^size (1+t)^free for this independent set.
            if predicted.len() <= size + free {
                predicted.resize(size + free + 1, 0);
            }
            let mut choose = 1;
            for k in 0..=free {
                predicted[size + k] += choose;
                choose = choose * (free - k) / (k + 1);
            }
        }
    }
    let full = histogram(&costs);
    let top = listed(n, graph);
    assert_eq!(top, predicted, "{graph:?}");
    assert_eq!(full.len(), n + 1 - nu.last().unwrap());
    assert_eq!(
        top.len(),
        1 + graph.len() + degree.iter().filter(|&&d| d == 0).count()
    );
    let stars = graph.iter().all(|&(i, j)| degree[i] == 1 || degree[j] == 1);
    let matching = degree.iter().all(|&d| d <= 1);
    assert_eq!(top.len() == full.len(), stars);
    assert_eq!(top == full, matching);
    (stars as usize, matching as usize, top.len() - full.len())
}

#[test]
fn all_graphs() {
    let expected = [
        (1, 1, 0),
        (1, 1, 0),
        (2, 2, 0),
        (7, 4, 1),
        (26, 10, 4),
        (111, 26, 7),
        (562, 76, 12),
    ];
    let mut total = 0;
    for (n, row) in expected.into_iter().enumerate() {
        let pairs = edges(n);
        let mut counts = (0, 0, 0);
        for id in 0usize..1 << pairs.len() {
            let graph: Vec<_> = pairs
                .iter()
                .enumerate()
                .filter(|(k, _)| id & (1 << k) != 0)
                .map(|(_, e)| *e)
                .collect();
            let (a, b, g) = check_graph(n, &graph);
            counts.0 += a;
            counts.1 += b;
            counts.2 = counts.2.max(g);
            total += 1;
        }
        assert_eq!(counts, row);
        println!(
            "n={n}  graphs={}  equal thresholds, equal series, max gap = {counts:?}",
            1usize << pairs.len()
        );
    }
    assert_eq!(total, 33868);
}

// Rank increments from squarefree evaluation columns, without a matching formula.
fn ranks(points: &[[usize; 6]], p: usize) -> Series {
    let mut pivots: Vec<Option<Vec<usize>>> = vec![None; points.len()];
    let mut gains = vec![];
    for d in 0..=6 {
        let mut gain = 0;
        for mask in (0usize..64).filter(|m| m.count_ones() == d) {
            let mut col: Vec<_> = points
                .iter()
                .map(|z| {
                    (0..6)
                        .filter(|&i| mask & (1 << i) != 0)
                        .fold(1, |a, i| a * z[i] % p)
                })
                .collect();
            for (j, row) in pivots.iter_mut().enumerate() {
                let lead = col[j];
                if lead == 0 {
                    continue;
                }
                if let Some(basis) = row {
                    // Cross-multiply to avoid an inverse.
                    let pivot = basis[j];
                    for (a, b) in col.iter_mut().zip(basis) {
                        *a = (*a * pivot + p * p - lead * *b) % p;
                    }
                } else {
                    *row = Some(col);
                    gain += 1;
                    break;
                }
            }
        }
        gains.push(gain);
        if pivots.iter().all(Option::is_some) {
            return gains;
        }
    }
    panic!("monomials did not span the point functions")
}

#[test]
fn ambient_field_checks() {
    for (graph, full, top) in [
        ([(0, 1), (2, 3)], vec![1, 6, 9], vec![1, 6, 9]),
        ([(0, 1), (0, 2)], vec![1, 6, 7, 2], vec![1, 6, 9, 4]),
    ] {
        let eq = equations(4, &graph);
        assert_eq!(eq.len(), 12);
        assert_eq!(listed(4, &graph), top);
        for p in [2usize, 3, 5, 7] {
            let mut fibers = [0; 16];
            let mut points = vec![];
            for mut index in 0..p.pow(6) {
                let z: [usize; 6] = std::array::from_fn(|_| {
                    let a = index % p;
                    index /= p;
                    a
                });
                if eq.iter().all(|&(i, j, k)| z[i] * z[j] % p == z[k]) {
                    assert!(z.iter().all(|&a| a <= 1));
                    let x = z[..4].iter().fold(0, |a, b| 2 * a + b);
                    fibers[x] += 1;
                    points.push(z);
                }
            }
            assert_eq!(fibers, [1; 16]);
            assert_eq!(ranks(&points, p), full);
        }
    }
}
