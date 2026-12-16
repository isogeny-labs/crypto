# Protocol: msolve model sweep, three-term (`S_4`) systems (base-size ladder)

Written and committed before the first export or msolve run of this study.
Follow-up to PR #8401 (`research/prime_field_msolve_model_sweep_20261215/`),
which covered two-term relations only. All outcomes recorded under it are the
session's own readings and unverified `[pcc:unverified]`.

## Question

PR #8401 found that the largest msolve degree step of the two-term systems does
not change with the prime but rises with the factor base size `B`, and that no
model is lowest at every size. Does the same hold for three-term relations,
which use the four-variable summation polynomial `S_4`, and where does the
three-term case cost more degree than the two-term one?

## Systems

Same curve, generator rule and factor base as #8401: `v^2 = u^3 + 5u^2 + u`
over `F_1019`, base `{[s]G : s in the base scalars}` containing `9` and `27`,
each factor-base constraint a product over the base in the model's coordinate.

The planted three-term relation is `[9]G + [27]G + [9]G = [45]G` (the third
summand repeats `[9]G`, because the smallest base of the ladder has two
points). The same relation and target are used at every base size, as #8401
kept `[9]G + [27]G = [36]G` at every size.

How the three-term relation is written in each model:

| model | three-term system | how it is obtained |
|:--|:--|:--|
| `montgomery-u-semaev`, `montgomery-u-aa` | `FB(u_i)`, `S_4(u_1,u_2,u_3; u_T)` | `S_4` of `semaev_prime_poly::Curve::summation_poly` on the short Weierstrass model `x = u + a/3` (the shift `short_weierstrass_system` uses), substituted back to `u` |
| `weierstrass-x-semaev` | `FB(x_i)`, `S_4(x_1,x_2,x_3; x_T)` | `semaev_prime_poly::Curve::summation_poly(3, x_T)` |
| `quotient-w-squarefree` | `FB(w_i)`, `S_4` on the 2-isogenous curve, `x = w + a` | same as the Montgomery row on `quotient_curve()` |
| `quotient-w-raw-norm` | as above with the fourth power | the multiplicity variant of #8401 |
| `edwards-y-semaev` | `FB(y_i)`, `S_4` in the y-only coordinate | the Montgomery `S_4` under `u = (1+y)/(1-y)`, cleared by `(1-y_1)^4 (1-y_2)^4 (1-y_3)^4 (1-y_T)^4` |
| `montgomery-affine-slope` | two chained additions `P_1 + P_2 = A`, `A + P_3 = T`, slope auxiliary per step | #8401's slope equations applied twice, with `A` as new affine variables |
| `edwards-affine-bilinear` | two chained additions with product auxiliary per step | #8401's bilinear equations applied twice |
| control (`montgomery-u-unsatisfiable-control`) | `montgomery-u` system with a target no signed triple of base points sums to | target is the first `[s]G`, `s >= 37`, with no such triple |

Models for which the three-term relation cannot be written this way are left
out and named in the report. The two-term Edwards relation of #8401 is checked
in the exporter's test against the same construction at `S_3` (the two must be
proportional); if that check fails, `edwards-y-semaev` is left out.

The test also enumerates, with the repository's curve arithmetic
(`MontgomeryCurve::add`, `scalar_mul`), every ordered triple of base points
and sign pattern, and counts the triples that sum to `T` or `-T`. For every
instance and every model it checks that (a) the planted solution satisfies the
system, (b) the system vanishes exactly on the coordinate tuples of those
triples, and (c) the control has no solution. The number of solutions msolve
reports on the smallest base (`B = 2`) must equal the number of planted
triples; a difference is recorded as a defect before any degree is read.

## Ladder (fixed before the run)

Base-size ladder at `p = 1019`, the same as #8401:

| step | B | base scalars |
|:--|--:|:--|
| B2 | 2 | 9, 27 |
| B3 | 3 | 9, 27, 1 |
| B4 | 4 | 9, 27, 1, 2 |
| B6 | 6 | 9, 27, 1, 2, 3, 4 |
| B8 | 8 | 9, 27, 1, 2, 3, 4, 5, 6 |

No rung is added beyond `B = 8` in this study; a system that does not finish
at a rung is recorded there. The prime ladder of #8401 is not repeated.

## Run

- `msolve -f <input.ms> -o <out> -v 2 -t 1`, one thread, one at a time,
  through `exp compute`, 30-minute limit per system (`run_one.sh`, copied
  from #8401). CPUs 0-3 and 32-35 are not used.
- msolve `0.11.0`, the binary first on `PATH`, SHA-256 recorded in the run
  directory (the same binary as #8401 if the hash is unchanged).
- SHA-256 of every `.ms` input recorded before the first run.

## Read-outs

Per system: finished or not (exit status), largest degree step among the F4
round lines msolve reports, largest matrix (`max. matrix data`), msolve's
answer (unit ideal or degree of the ideal).

## What each outcome means

- **Largest degree step identical to the two-term row at every `B`:** the
  third summand does not change the solving degree of that model at these
  sizes.
- **Largest degree step above the two-term row and rising with `B`:** the
  three-term system costs more degree and the cost grows with the base;
  recorded as such, without a claim about larger sizes or about cost.
- **A system does not finish in 30 minutes:** recorded as unfinished with its
  last completed degree step and matrix; its output is kept; no solving degree
  is reported for it and the limit is not raised.
- **msolve's answer differs from the designed outcome** (control satisfiable,
  planted system with no solution, or a solution count on the smallest base
  different from the enumeration): recorded as a defect of the input or of
  this protocol's construction and investigated before any reading of degrees.

Wall time is a practicality note on a shared, unisolated host. No speed-up
[pcc:unverified], no cost ranking of models and no ECDLP statement is made.

## Seeds

No randomized step: the inputs are deterministic functions of the ladder
parameters.

## Sources checked (KB)

`research-kb` revision `d47bbc4827ae4884b5df841f6110b2f2`, last refresh
2026-11-20 (ready, lexical search only). Queries: "three-term decomposition
S_4 summation polynomial Edwards y-only coordinate system solving degree"
(`source:f3382d6bd98fe29b440b1b00a47026ce`, IDEA-20260807-78eafe: the matched
Edwards object is the eliminated y-only summation polynomial);
"msolve three-term summation polynomial system coordinate models base size"
(`source:8c5f08a1fb17ce6df940a77fb4685dfd`, IDEA-20260807-dadcd2: per-variable
degree of a model's summation polynomial is `2^{m-2}`);
"edwards y-only summation polynomial birational Montgomery substitution"
(`source:8b7b0f3d0e3bea93dde4ae69ef845899`: eliminate to the y-only `S_3` and
cross-check through the Mobius substitution from Montgomery). The last source
is the construction used for `edwards-y-semaev` here. No indexed source
reports msolve degree steps for three-term systems across these models.
