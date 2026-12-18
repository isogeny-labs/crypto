# EXP-ENET-ICDERIVE: a concrete definition

OpenCode, 2026-12-17, at the owner's request ("ICDERIVE has no concrete
definition; make one"). Companion to `NOTE.md`; toy evidence in
`icderive_toy.py` / `icderive_toy_transcript.txt`. `[pcc:unverified]`.

The Delphi amendment asks for "a derivation wherein the elliptic-net lead can
be used to find a better version of index calculus". Below, every noun in that
sentence is given one meaning, the cost unit is fixed, and the experiment is
stated as two hypotheses with kill criteria.

## 1. Objects

* `E/F_p`, a point `P` of odd prime order `r` (after the Pohlig–Hellman
  reduction of §4.1 of the preprint), target `Q in <P>`.
* **Factor base** `F = (P_1, ..., P_m)`, `P_i in <P>`, `m >= 1`. The preprint
  is the special case `F_geo = (P, [B]P, [B^2]P, ..., [B^{a-1}]P)`, `m = a`.
* **Relation lattice** `Lambda_F = { v in Z^m : sum_i v_i P_i = O }`, a
  sublattice of `Z^m` of index `|<F>|` (`= r` once `<F> = <P>`). A
  **relation** is a nonzero `v in Lambda_F`. The DLP is solved by one
  relation on the extended base `(F, Q)` with last coordinate `-1`, given
  `m` independent relations on `F` (linear algebra mod `r`); on `F_geo` one
  relation suffices and the linear algebra is the base-`B` expansion.
* **Net certificate.** For `v in Z^m \ {0}`, `W_v(F) = 0 <=> v in Lambda_F`
  (preprint Lemma 3.1; lab PR #8527 checks this in general rank over
  `F_47..F_101`, 4,077,072 cases). Under annihilation by `M` (`r | M`),
  `Omega_F(v) != 0 <=> v in Lambda_F` (Prop. 3.2). `Omega_F` is the
  *weight supported on relations*.

## 2. Relation sources (modes) and the cost unit

| mode | what varies | what is fixed | one query | source |
|---|---|---|---|---|
| **A** point-wise | the points `P_i` over a box (abscissae in a set `V`) | the index shape (signs) | one evaluation of `S_{m+1}` or of the sign-product of nets | Semaev; lab #8527 and the `summation_*` series |
| **B** index-wise | the index `v` over a sphere `S(C,J) = {C + x : x in Z^m, |x|^2 = J}` | the base `F` | `T_F(C,J) = sum_{x : |x|^2=J} Omega_F(C + x)`; `T != 0 => S(C,J) meets Lambda_F` | preprint §4.2, with `F` arbitrary |
| **C** index-wise, structured base | as B | `F = F_geo` | as B | the preprint |

**Cost unit.** One Mode-B query costs `Q(m, H, p)` bit operations, the
preprint's Sections 5–10 with `m` columns and index bound `H` on the sphere
(the `D*` ledger of `NOTE.md` §9/9a gives `Q >= 2^{4996}` per frequency
tuple at 256 bits for `F_geo`). One Mode-A query costs one summation
polynomial evaluation. The baseline is **one group operation per
candidate** (rho-like: test each `v` by computing `sum v_i P_i`).

**Batch gain.** For a query over a set `S` of candidates,
`G = |S| / Q`, the number of candidates tested per bit operation,
relative to the baseline `1`. Mode B is a better relation source than the
baseline exactly when `G > 1` after dividing by the queries wasted on
spheres without a relation and on isolation failures.

## 3. Derivation (what is already known, from the preprint's own structure)

1. **Query cost does not depend on the base, only on the index sizes.** The
   per-query cost is set by the chain to `M` (quotients `C_{b,v}`, `b ~ Y`),
   the index bound `H` (series precision `K ~ H^2 b^2`), and the lattice
   dimension `s ~ m + 7d`; the points enter only through the degeneration
   family, whose sections all have height `O(1)`. So no choice of `F`
   lowers `Q` at fixed `(m, H)`. **Derived.**
2. **Coverage forces the same `(m, H)` as the preprint.** To contain a
   relation of the extended base, the candidate set must contain a vector of
   `Lambda_{(F,Q)}`; its shortest vectors have norm `~ r^{1/m}` (Minkowski),
   so `H^m >= r` is needed, i.e. `m log2 H >= log2 r`: the same budget the
   preprint spends with `m = a`, `H = B`. **Derived.**
3. **A generic base needs `m` relations and linear algebra; `F_geo` needs
   one.** So Mode B with a generic base is at least `m` times worse than
   Mode C at equal `Q`, unless the generic base yields relations on smaller
   spheres (fewer queries per relation). Minkowski bounds the shortest
   relation of *any* base by `sqrt(m) r^{1/m}`; `F_geo` attains `~B = r^{1/a}`
   by construction. So the only advantage a generic base can have is in the
   *number of relation-bearing spheres* (density of `Lambda_F` near small
   radii), not in the shortest one.
4. **Isolation is not automatic for a generic base.** Lemma 4.1 (unique
   shortest balanced expansion) is specific to `F_geo`. For generic `F`, two
   relations on one sphere can cancel in `F_p` (`Omega_F` takes different
   nonzero values at different relations). The toy measures this.

So the honest expected answer to "better index calculus" is **no** on
points 1–3; the experiment below is what would have to be true to overturn
it.

## 4. Hypotheses and kill criteria

**H-IC1 (density).** For some family of bases `F_m` (e.g. random, or
"smooth" points with small coordinates), the expected number of queries per
certified relation, over spheres of radius `<= sqrt(m) r^{1/m}`, is smaller
than for `F_geo` by a factor `> m` (enough to pay for the `m` relations).
*Kill:* measured ratio `<= m` on three instance sizes.

**H-IC2 (isolation).** The isolation-failure rate of a generic base is
`o(1)` in `r` at fixed `m` (so that `T != 0` certifies a relation almost
always and digit recovery works without the balanced-expansion lemma).
*Kill:* failure rate bounded away from 0 as `r` grows.

**H-IC3 (Mode A from nets, the #8527 direction).** The net-mode summation
value (product of `W` over sign vectors) can be *batched* over a box of
points by the preprint's degeneration (the sum over points of a product of
nets, with the points as the summation variable). *Status:* the preprint's
sums are over indices because unit exponents are quadratic in the index; a
sum over points has no such structure (each point is an independent unit),
so H-IC3 is **expected false by construction**; a one-page derivation
either way closes it.

If H-IC1 and H-IC2 both survive at toy scale, the next step is to price a
generic-base Mode-B query with the `D*` ledger (`m` columns instead of `a`)
and compare `m x (queries per relation) x Q` with rho; if either is killed,
EXP-ENET-ICDERIVE closes with the derivation of §3 as the record.

## 5. Toy protocol (what `icderive_toy.py` does, exact over `F_p`)

Rank-one reduction: `P_i = [c_i]P` with random `c_i in [1, r)`, so by the
change of variables (4.6) `Omega_F(v) = Omega(sum v_i c_i) x units`, and the
batch test is `T(C,J) = sum_{|x|^2=J} Omega(sum (C_i+x_i) c_i)` with the
rank-one `Omega` of §3 of the preprint (chain of squares
`0 < 1 < 4 < ... < r`, odd differences). Brute-forced sphere sums: this
exercises the **search layer** with a generic base, not Sections 5–10.
Instances: `F_13`, `y^2 = x^3 + x + 1`, `P = (4,2)`, `r = 9` (preprint
Example 3.4) and the frozen I2 fixture `F_47`, `y^2 = x^3 + x + 8`,
`P = (0,14)`, `r = 49`. Measured (`icderive_toy_transcript.txt`):

| instance | `m` | queries | candidates/query | spheres with a relation | isolation failures | false positives | relations certified | queries per relation |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| `F_13`, `r=9` | 2 | 150 | 4.2 | 69 | 0 | 0 | 9 | 16.7 |
| `F_13`, `r=9` | 3 | 1000 | 11.6 | 739 | **41** | 0 | 75 | 13.3 |
| `F_47`, `r=49` | 2 | 392 | 4.6 | 55 | 0 | 0 | 3 | 130.7 |
| `F_47`, `r=49` | 3 | 4116 | 14.9 | 1157 | 0 | 0 | 37 | 111.2 |

* **False positives are 0 everywhere:** Prop. 3.2 holds for arbitrary bases
  (the certificate is sound).
* **Isolation failures exist** (`F_13`, `m=3`: 41 of 739 relation-bearing
  spheres have `T = 0`): the H-IC2 phenomenon is real at `r = 9`, absent at
  `r = 49` in this box. H-IC2 needs larger `r`.
* **Queries per relation grow with `r`** (16.7 -> 130.7 at `m=2`), as the
  lattice `Lambda_F` thins; this is the quantity H-IC1 compares against
  `F_geo` (not yet run for `F_geo`, since the toy box does not contain its
  base-`B` structure at these sizes).

## 6. What was still missing to run H-IC1/H-IC2 properly (done in §7)

* The same toy on `F_geo` at matched `(m, r)` (needs `B^m >= r`, e.g.
  `r = 49`, `m = 2`, `B = 7`), to get the ratio of H-IC1.
* Three instance sizes with `r` prime (not a square — generalise the chain
  from squares to any odd-difference chain, as in the preprint's base-`Y`
  digit chain).
* Nothing else: the oracle, the lattice, the metric and the kill criteria
  above are complete.

## 7. H-IC1 / H-IC2 run (`icderive_run.py`, transcript `icderive_run_transcript.txt`)

Everything in §6 was done: the chain is any odd-difference chain
`0 < 1 < 4 < ... < k^2 < r` with `k` even (so `r` can be prime), the
instances are the smallest curve/point with prime order `r in {11, 23, 47, 97}`
(`p = 7, 17, 41, 79`; Prop. 3.2 support checked on `0..3r-1` each), and both
bases are searched by the same layer: candidates `|v_i| <= (B-1)/2` with `B`
the least odd integer with `B^m > 2r`, one query per sphere `|v|^2 = J` in
increasing `J`. `F_geo = (1, B, ..., B^{m-1})` is compared with 20 random
bases per `(r, m)`. The gain includes all accounting:
`Gain = (F_geo queries to its first relation) / (generic queries until the
certified relations have rank m-1 mod r)`.

| `r` | `m` | `B` | queries in box | `F_geo` queries to first | generic solved (rank `m-1` reached) / 20 | mean Gain (min, max) | isolation failures / relation-bearing spheres |
|---:|---:|---:|---:|---:|---:|---|---:|
| 11 | 2 | 5 | 5 | 4 | 14/20 | 1.43 | 0 / 20 |
| 11 | 3 | 3 | 3 | 3 | 4/20 | 1.25 | 0 / 13 |
| 23 | 2 | 7 | 9 | 8 | 16/20 | 1.46 | 0 / 16 |
| 23 | 3 | 5 | 9 | 5 | 15/20 | 0.84 | 0 / 41 |
| 47 | 2 | 11 | 19 | 13 | 18/20 | 1.26 (0.72, 3.25) | 0 / 19 |
| 47 | 3 | 5 | 9 | 8 | **1/20** | 1.00 | 0 / 18 |
| 97 | 2 | 15 | 33 | 32 | 14/20 | 1.82 (1.03, 4.57) | 0 / 16 |
| 97 | 3 | 7 | 18 | 5 | **7/20** | 0.41 (0.29, 1.00) | 0 / 31 |

False positives: 0 in every run (the certificate is sound).

**H-IC1 is killed.** No `(r, m)` cell has mean Gain above 2, let alone
above `m`, and the mean is computed on the *solved* draws only: at `m = 3`
a random base frequently fails to produce `m - 1` independent relations
inside the same candidate box at all (1/20 at `r = 47`, 7/20 at `r = 97`),
where `F_geo` always has its relation there by construction. The gains near
1 at `m = 2` are the order statistic of a few random relation radii against
one fixed radius, not a structural advantage, and they shrink to a loss as
`m` grows. Combined with §3.1 (query cost does not depend on the base), a
generic base is a reformulation of the preprint's search with the same
per-query cost and no fewer queries: **not a better index calculus**.

**H-IC2 survives.** With prime `r`, 0 isolation failures in 174
relation-bearing spheres across all sizes and bases (the 41 failures of §5
were at the composite order `r = 9`). So Mode B *works* on generic bases —
which is exactly why it brings nothing: it is the same oracle.

**H-IC3 closed by derivation.** The preprint's sums are over indices
because the unit exponents `prod_j U_j^{l v_j(x)}` are quadratic in the
index and the lattice-Gaussian routine needs a quadratic phase. A sum over
*points* in a box makes each point an independent unit `U_j(S)` with no
polynomial relation among the exponents of different points; the summand is
a product of independent theta functions with no quadratic coupling to
batch over, so the degeneration gives no bulk evaluation of Semaev-type
decompositions. The lab's #8527 net mode (one `S_m` verdict per point tuple)
is the correct and only net-side form of Mode A.

**Verdict for EXP-ENET-ICDERIVE.** With the definition of §1–§4, the
elliptic-net lead does not yield a better index calculus: the index-wise
oracle is base-agnostic in cost and no better in query count on a generic
base (H-IC1 killed, exact, four prime sizes), it is sound and well isolated
on generic bases (H-IC2), and it cannot be turned into a point-wise batch
oracle (H-IC3). The protocol can be closed on this record; what would
reopen it is a base family whose relation lattice has provably denser short
vectors than Minkowski's bound allows generically — none is known.
