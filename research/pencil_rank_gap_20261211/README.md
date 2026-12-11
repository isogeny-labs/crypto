# A sharp quadratic gap for dense Macaulay elimination

**Theorem.** Let d ≥ 3 and let the characteristic of a prime field exceed d.
For reduced plane complete intersections cut out by two degree-d forms with
smooth geometric generic member, consider the three [fixed policies](PROTOCOL.md)
for returning the base Hilbert function through degree 2d−2. The largest
ratio of their full field-operation costs on a common input is Θ(d²).
The constants are uniform in the prime. The bound includes deriving the
change of frame from coefficients, applying it, undoing it to check it,
and checking the output.

This is a statement about the normalized dense suffix kernel of
[PR #7801](https://github.com/isogeny-labs/crypto/pull/7801).
For a promised complete intersection the dimensions themselves follow
from the degrees alone. The kernel is interesting because it also exposes
the initial ideal and precisely where a presentation incurs extra work.

[Proof](gap.pdf) · [Measured results](results.pdf) · [Run report](reports/run-20261211T2106Z/run.pdf) · [Development totals](development-totals.csv) · [Holdout totals](holdout-totals.csv)

## What changed on the frozen inputs

Centering reduced field operations on all nine grids and increased them on all
four line controls and all five admitted dense controls. All seven holdouts
passed admission. Of the 12 development inputs, dense-5-17-401 reached
66/66 for the partials and 152/153 for the base certificate. We retained
this inconclusive result without replacement. A deficient certificate alone
does not establish singularity.

| Holdout | Given | Center | Rebase | Degrees with changed pivots after centering |
| --- | ---: | ---: | ---: | ---: |
| Grid, d=6, p=13 | 25,811 | 3,373 | 25,867 | 5 |
| Grid, d=10, p=17 | 775,646 | 34,513 | 775,778 | 9 |
| Grid, d=18, p=23 | 40,329,770 | 594,801 | 40,330,150 | 17 |
| Lines, d=6, p=17 | 2,471 | 3,373 | 6,083 | 0 |
| Dense, d=3, p=17, seed 503 | 306 | 368 | 326 | 2 |
| Dense, d=4, p=19, seed 601 | 1,922 | 2,024 | 1,952 | 0 |
| Dense, d=6, p=23, seed 701 | 27,899 | 28,043 | 24,399 | 0 |

The three cost columns count field operations, including setup. On the
degree-18 grid the ratio given/center is 67.80. Centering includes 18,246
setup operations. Zero and equality tests rose from 485,500 to 800,775.
Every policy reached 192,780 logical rank slots on that input. A field
count alone does not determine wall time.

### Diagnostic for a new pencil

1. Exhibit invertible coordinate and generator maps. Transport the base
   and singular witnesses to a common frame. As a negative control,
   withhold the generator map. On each grid this introduced a discrepancy
   at parameter [0:1] and point [1:−1:0]. All nine errors were detected.
   Rational point agreement alone cannot certify scheme equivalence.
2. Compare graded dimensions, then pivot sets in the same order. All 18
   admitted inputs preserved the former in all frames. All nine grids
   changed the latter in every degree from d to 2d−2 after centering.
   Rebasing preserved every pivot set, yet changed costs even on seed 701.
3. Compare work from the original arrays. On these grids the first-block
   hit counts and the centered cost agreed with the formulas below. The
   geometry is isomorphic. The hit count measures the interaction of a
   chosen presentation with a particular elimination procedure.

The checker matched 402 [development](development.csv) and 318
[holdout](holdout.csv) setup and degree records. The diagnostic logs for
[development](development.txt) and [holdout](holdout.txt) include
certificate work and witnesses. Each case counts once, regardless of
the number of policies or replays. The controls give no sampling estimate.
The single-target end-to-end comparison with generic algorithms remains open.

## The universal bound

Put S = K[X,Y,Z]. In degree n=d+k, 0 ≤ k ≤ d−2, let

- W = binom(n+2,2), the number of columns,
- B = binom(k+2,2), the number of multiples of each generator,
- R = 2B, the number of rows.

Coprimality makes the map (A,B′) ↦ AF+B′G on degree-k pairs injective.
Indeed F divides B′ and k < d. This elementary instance of the
[regular sequence syzygy](https://stacks.math.columbia.edu/tag/062D)
gives rank R and quotient dimension W−R. Below degree d the dimension
is W. At degree 2d−2 it first reaches d². The pivot columns are exactly
the leading monomials occurring in that ideal component. In any nonzero
linear combination of echelon rows the earliest contributing pivot survives.

Normalizing R distinct pivots costs at least R(R+1)/2 multiplications,
even if every pivot is as far right as possible. For a linear number of
degrees near the top of the range, R is Θ(d²). Every arm therefore costs
Ω(d⁵). Each row can hit each previous pivot at most once, using at most
2W operations per hit, W multiplications and one inversion at its own
pivot. The sum across all degrees is O(d⁷). Comparing coefficients,
scanning rows and checking pivot prefixes take at most O(d⁵) tests.
One Taylor shear on one form uses T = binom(d+2,3) updates, since
the slice degrees run from 0 to d and each costs k(k+1)/2 updates.
All allowed preprocessing and its inverse checks are O(d³) or cheaper.
Even the failed selection branch pays for its attempted coefficient
calculation. Together these bounds give an O(d²) ratio. Peak storage
for the streamed dense table is Θ(d⁴) field elements.

## A family attaining the bound

Supply both arms with

    F = X^d − Z^d,     G = (X+Y+Z)^d − Z^d.

Writing U=X+Y+Z identifies this base with X^d=U^d=Z^d.
All d² geometric points lie in Z=1 and are reduced by the two independent
partials in X,U. Over the function field of the parameter line a member
is sX^d+tU^d−(s+t)Z^d. Its gradient has no projective zero because
s,t,s+t and d are nonzero there. The three singular parameters have
st(s+t)=0. The special symmetry is used to witness a worst case.

**Given coordinates.** Lexicographic order puts all B monomials divisible
by X^d first. Each multiple mF has a distinct such pivot and one tail
term −mZ^d outside the block. When reducing a row mG, with
m=X^a Y^b Z^c, earlier second-generator pivots are outside that block.
A term X^(d−i−j) Y^i Z^j in G contributes a pivot hit exactly when
i+j ≤ a. Every such multinomial is nonzero since p>d, and the removed
Z^d term cannot qualify because a ≤ d−2. Distinct qualifying terms
remain distinct after multiplication. An elimination only changes a
tail entry outside the block. Hence there are **exactly**

    H(k) = Σ_{a=0}^k (k−a+1) binom(a+2,2) = binom(k+4,4)

first-block hits, by convolution of the coefficients of (1−z)^−2 and
(1−z)^−3. Each performs at least 2(W−B+1) field operations. For
k between d/2 and d−2, H(k) is Θ(d⁴) and W−B is Θ(d²).
Summing gives Ω(d⁷), matching the universal upper bound. This argument
counts actual nonzero eliminations and needs no repeated work or search.

**Centering from the same input.** The three coefficients of G used by
the selector are 1,d,d. The two ratios are both 1. After substituting
Y−X−Z, the generators become X^d−Z^d and Y^d−Z^d.
The leading multiples in the two blocks are disjoint because n<2d.
There are zero reductions. With zero-based columns define
J(x,y,z) = (n−x)(n−x+1)/2 + z, the descending lex index.
The exact total in unit-weight field operations is

    16T + 6
    + Σ_{k=0}^{d−2} Σ_{a+b+c=k}
      [2 + 2W − J(a+d,b,c) − J(a,b+d,c)].

The constant term charges eight shears at two operations per update
(forward and inverse, two forms, two directions), three multiplications,
one inversion and two negations. Per row the bracket charges normalization
including inversion. Ranks, normalized leading entries and checked
coefficient identities are compared directly. Their tests are recorded
separately. The sum is Θ(d⁵). Dividing yields Ω(d²), as required.
One may choose a prime between d and 2d for every d by Bertrand's postulate.
For a fixed small characteristic, multinomial support and the selector
can change, so the matching construction here uses varying primes.

## Geometry and scope

Let D be the ordered row of forms. For invertible ambient H and parameter
M, the new member at v is (D M v) composed with H. Its equation pulls
back and its gradient is multiplied by the invertible transpose of H.
Thus the entire singular scheme transports, even over the algebraic
closure. Projecting the incidence correspondence transports the discriminant
locus by M inverse. The base ideal is unchanged under generator mixing,
then pulled back by a graded automorphism under H. This preserves all
graded dimensions and the base scheme up to the same isomorphism.

For the grid at degree d the original first two pivots are X^d and
X^(d−1)Y, since subtracting F from G leaves coefficient d on the latter.
After centering they are X^d and Y^d. Equivalent nonprincipal ideals
can therefore have different initial ideals even in their first degree.
Generator mixing leaves the row space, hence all pivot sets, fixed.
Changing the ordering or implementation, including using sparse updates,
can change the cost theorem. No cryptographic complexity claim follows.

## Quantitative bounds and review

The [two-page note](gap.pdf) derives explicit asymptotic bounds on the
worst ratio divided by d². Its lower limit is at least 2/27 and its upper
limit at most 71/21. The [source](gap.typ) renders with Typst
(`pdf_tags=False` in the Python binding). These constants follow from
polynomial sums, independent of the empirical study.

[verify.rs](verify.rs) builds dense suffix rows, tests the projective
incidence correspondence and deliberately supplies an incorrect parameter
map. [check.rs](check.rs) reads the retained streams. It expands a coordinate
change directly by the multinomial theorem, uses sparse unnormalized pivot
rows, and reconstructs dense suffix lengths from the ordered pivot events.
It also checks the input families, the original projective witnesses,
the centered grid formula and the first-block lower bound. For every dense
case it rebuilds the partials and Jacobian minors, then checks both
certificate ranks and their costs before accepting an inclusion or exclusion. Both
implementations are by the same author. Independent external review is open.

### Reproduction

From this directory on 64-bit Linux with Rust 1.100.1, compile with

```sh
rustc --edition 2021 -Dwarnings -O verify.rs -o /tmp/pencil-producer
rustc --edition 2021 -Dwarnings -O check.rs -o /tmp/pencil-checker
rustc --edition 2021 -Dwarnings --test verify.rs -o /tmp/pencil-unit
rustc --edition 2021 -Dwarnings --test check.rs -o /tmp/pencil-check-unit
/tmp/pencil-unit
/tmp/pencil-check-unit
```

For an admitted run, use a clean output directory and run the development
commands first. Inspect the records and require successful review before
applying the same commands with `holdout` in place of `development`.

```sh
timeout 120s taskset -c 0 /tmp/pencil-producer development > development.csv 2> development.txt
timeout 120s taskset -c 0 /tmp/pencil-checker development > development-totals.csv 2> development-review.txt
```

The CSV records setup and degree rows. The total column is add + mul + inv.
The tests column counts zero scans and equality checks explicitly, including
the pivot prefix and diagonal checks. An inversion is a field primitive.
The diagnostic log records coefficients, dense certificate ranks and
rank costs, site sets, maps, rejected artifacts and process high-water
memory where Linux provides it. Rank slots count dense pivot data and the
current row, excluding allocator overhead, input, and postprocessing.

### Report provenance

Run 20261211T2106Z used a single CPU on a shared host. The configured
checkpoint upload was unavailable. The user authorized a one-time local
exception for this study, including holdouts and checks. All eight streams
are retained, including [development review](development-review.txt) and
the [empty holdout review](holdout-review.txt). Both programs compiled
with warnings denied. All five arithmetic tests passed.

[Report source](report.typ) reads the CSV directly for the charts. From
this directory with the Typst Python package installed, render both PDFs with

```python
import typst
typst.compile("report.typ", output="results.pdf", pdf_tags=False)
typst.compile("report.typ", output="reports/run-20261211T2106Z/run.pdf",
              sys_inputs={"mode": "run"}, pdf_tags=False)
```
