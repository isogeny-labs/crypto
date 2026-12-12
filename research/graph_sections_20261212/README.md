# Elimination on matched addition and doubling sections

**Triangular affine uses the fewest forward coefficient updates on these three-point sections.** It ties the slope form for minimum static solving degree on doubling and leads outright on addition. This differs from the [whole doubling chart](../doubling_degree_20261212/README.md), where retaining the slope gives the lowest degree. [pcc:unverified]

## Direct matrix checks

A line through two public points meets the curve at a third point. Substitute the line for y and retain its monic cubic intersection polynomial g(x). This keeps three possible inputs together in a proper zero-dimensional ideal. None of the three outputs is fixed before elimination. For addition the other input is fixed at 128G. The [protocol](PROTOCOL.md) specifies all points and the subsequent checks.

The P-256 table uses forward source order. Updates sum the pivot support visited by each sparse subtraction, including the cancelled coefficient. Each of the 32 sections gave these counts for the single operation. The degrees held across all five curves and both source orders. [pcc:unverified]

| Form | Double sd | Double rows | Double updates | Add sd | Add rows | Add updates |
|---|---:|---:|---:|---:|---:|---:|
| Homogeneous | 7 | 216 | 1249 | 5 | 60 | 301 |
| Jacobian | 7 | 236 | 1861 | 5 | 70 | 485 |
| Triangular | 5 | 70 | 328 | 4 | 40 | 159 |
| Inline | 6 | 121 | 734 | 5 | 70 | 421 |
| Slope | 5 | 245 | 4944 | 5 | 245 | 3664 |

A fifth variable in the slope graph means 252 possible columns at degree five, compared with 126 for the triangular form. Equal degree can mask very different row counts and fill. These are forward matrix operations only. No wall time, interpolation cost, proof work or point arithmetic is included.

The [3,200 records](sections.csv) cover five fields, 32 sections, two operations, five forms and two generator orders. The shared checker in [#7918](https://github.com/isogeny-labs/crypto/pull/7918) checks the static source span and the previous-degree obstruction under lex with auxiliary variables first. Independently, the three roots and point images determine monic g and unique degree-at-most-two interpolants for all remaining variables. Every reduced basis matched these interpolants. [pcc:unverified]

## Staging eight doublings

For sections 1 through 8 of each curve, recover the three images from the reduced basis and carry them to the next step. Their sum remains the identity under doubling, so the images remain collinear. The checker requires a line, distinct abscissas and valid membership each time. It uses OpenSSL as a separate reference. The [3,200 stage rows](stages.csv) include repetitions of the first step. They are not independent trials.

| P-256, forward | Peak local sd | Total rows | Total updates |
|---|---:|---:|---:|
| Homogeneous | 7 | 1728 | 9992 |
| Jacobian | 7 | 1888 | 14888 |
| Triangular | 5 | 560 | 2624 |
| Inline | 6 | 968 | 5872 |
| Slope | 5 | 1960 | 39552 |

These totals apply to each tested P-256 section. Reparameterizing between stages changes the systems. The peak is **not** the solving degree of an unbroken chain with all intermediate variables. [pcc:unverified]

## Single expanded blocks

For the same 160 initial sections and depths 1 through 8 use the coprime map convention of [#7916](https://github.com/isogeny-labs/crypto/pull/7916). Use lex v > u > x. The generators are g, r = Bu−A and s = Hv−ℓC, with y = ℓ(x) on the input line. Their degrees are 3, d = 4ᵏ and e = 3d/2+1. The guard is redundant since B and H are units modulo g. [pcc:unverified]

| Depth | Static sd | Rows of the full matrix | Check |
|---|---:|---:|---|
| 1 | 8 | 95 | Direct and quotient |
| 2 | 26 | 2,890 | Quotient |
| 4 | 386 | 9,894,350 | Quotient |
| 8 | 98,306 | 164,200,716,025,870 | Quotient |

The large dimensions follow from counting monomial multiples. Only depth one is materialized here. [All 1,280 certificates](blocks.csv) record hypothesis checks and the implied dimensions. No large-matrix time or memory measurement is claimed. [pcc:unverified]

### Why the exact threshold is e+1

Work modulo g for this argument, retaining the original unreduced degrees for the static bound. Let I = A/B and J = ℓC/H denote their quadratic-or-lower residues. The three distinct roots give a product of three fields. The checker confirms the denominators are units, deg I = 2 and H mod g is nonconstant. Thus the reduced basis consists of g, u−I and v−J.

**Lower bound.** A Gröbner basis requires a leading monomial v. Under this lex order its coefficient must be constant. Through degree e the generator s can appear only with a constant multiplier. Reducing any combination modulo g and substituting u = I kills the other two generators. The coefficient of v is then a constant times H mod g. It cannot be a nonzero constant. [pcc:unverified]

**Upper bound.** In the quotient, write R = 1/H and S = 1/B. Since I has degree two, choose a scalar γ so R−γI is affine. Put L = R−γI+γu and K = γHS. Then

    u−I = S r
    v−J = L s − (K v − (KJ mod g)) r    modulo g.

Take all coefficient residues of degree at most two. L has total degree at most one. The other multiplier has degree at most three, with d+3 ≤ e+1. Lifting the identities requires only multiples of the monic cubic through degree e+1, since division by it cannot raise total degree. This gives the upper bound. The native checker tests both identities on every section and compares the outputs with repeated OpenSSL doubling. [pcc:unverified]

## Replay

Use G++ 14.2, GMP 6.3 and OpenSSL 3.5.7 headers. The sibling directory doubling_degree_20261212 supplies the checker. Run in this directory.

    g++ -std=c++20 -O3 -Wall -Wextra -Werror check.cpp -lgmpxx -lgmp -lcrypto -o /tmp/section-check
    /tmp/section-check > /tmp/local.csv && cmp sections.csv /tmp/local.csv
    /tmp/section-check --stages > /tmp/staged.csv && cmp stages.csv /tmp/staged.csv
    /tmp/section-check --blocks > /tmp/expanded.csv && cmp blocks.csv /tmp/expanded.csv

No degree caps were reached. The CSV files are deterministic replay indexes. The results concern the indicated graph sections, presentation and lex order. They carry no independent registry or PCC sign-off, no scalar-recovery task and no inference about discrete-logarithm complexity. [pcc:unverified]
