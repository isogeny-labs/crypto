# Binary Koblitz ECDLP (K-163, ECC2K-130): novel leads, round 2

**Date:** 2026-12-14. **Scope:** leads beyond the seven in
`research/koblitz_ecdlp_leads_review_20261214/REPORT.md` (round 1, PR #8272),
after a fresh search of the 2025-2026 literature, a read of the laboratory's
newest lanes, and a check of structure-specific mechanisms against the
record. Public challenge curves and publications only. Nothing here was
independently verified, and no measurement is reported except where a run is
described. [pcc:unverified]

## 1. Bottom line

1. The structure of these two curves offers nothing further. Every mechanism [pcc:unverified]
   I examined that uses their specific shape is already in the record as
   closed (section 4).
2. One direction is new for binary curves: the 2026 preprints that claim a
   subexponential algorithm for prime-field curves all stop at prime fields,
   and one says the extension-field case is open. The laboratory has a small
   prototype of the method on ECC2K-130. Its open problem is precise, and it
   has a cheap test (section 3, lead N1).
3. That direction is theoretical. By the authors' own constants none of the
   three algorithms beats Pollard rho near 131 or 163 bits, and all three rest
   on an unreviewed external result.
4. Two known open questions can now be tested with `msolve`, which was
   installed on this machine on 2026-12-14 (leads N2 and N3). One test is
   running.
5. Round 1 overstated one lead and understated another; both are corrected in
   section 5.

## 2. What changed since round 1

- **2026 preprints.** Three claim subexponential time for the discrete [pcc:unverified]
  logarithm on prime-field curves: Akshima et al. (ePrint 2026/3187), Liu,
  Zhang and Ren (ePrint 2026/3020) and Kaarelson ("A Fast Algorithm for
  Elliptic-Curve Discrete Logarithms", version 2). Each assumes a tensor or
  counting engine from an unrefereed industry preprint. Saroha (ePrint
  2026/3145, abstract only) answers 2026/3020 by saying that, as specified, it
  is slower than exhaustive search for every prime of practical size.
- **The laboratory's rho campaign.** Buran and Nguyen, ePrint 2026/2469,
  reports a GPU rho campaign on ECC2K-130 at `2^56.68` iterations, 5.4% of the
  expected work. Round 1's first lead is therefore under way, not open.
- **The laboratory's newest binary lane.** `research/koblitz_pure_ic_20261213/`
  ("Binary Koblitz curve Pure Index Calculus") ran 115 verified recoveries on
  five toy curves up to `n = 37`, against its own baseline only, with no rho
  arm.
- **Nothing new on point decomposition.** The literature search found no new
  solver, factor base or measurement for binary curves after 2020. That is a
  failed search, not proof of absence.
- **Challenge status.** ECC2K-130 and ECC2K-163 are unsolved. The largest
  completed discrete logarithm on a binary curve is the 117.35-bit computation
  of Bernstein et al. (2016), as the reviewer reported it.

## 3. Leads

| Lead | What it would establish | Honest prior |
|:--|:--|:--|
| N1. Binary version of the contraction-based relation search | whether binary curves of prime degree have a conditional subexponential algorithm, and what it would need | theoretical only; conditional on an unreviewed result; no gain at real sizes by the authors' own constants |
| N2. The laboratory's Koblitz systems in `msolve` | an external check of the laboratory's own solver degrees | useful as a cross-check whatever it finds; running |
| N3. Hamming-ball base with three-point relations, `msolve` as the engine | whether the laboratory's negative result for this base changes at higher arity | low: the laboratory expects it to get harder |
| N4. The pure index-calculus lane against matched rho at the `m = 83` gate | where that lane stands in the repository's own ranking | it will not beat rho; the value is a ranked baseline |

### N1. Binary version of the contraction-based relation search

**What the 2026 papers do.** Each reduces the discrete logarithm to counting
or sampling solutions of a Boolean network: hashed factor bases joined by
copies of an encoding of one group addition, contracted by an engine that is
assumed to run in time `2^(O(s / sqrt(log s)))` in the number of edges `s`.

**Why none of them covers a binary curve.** The reviewer read all three in
full and listed, per step, what needs a prime field:

| Step | Needs | Holds over GF(2^n)? |
|:--|:--|:--|
| Curve model | short Weierstrass form with `p > 3`; inverses of `2y` | no |
| Small addition gadget | integer multiplication on canonical words modulo `q`; coordinates in `[0, p)` | not shown; carry-less multiplication is never encoded |
| Factor-base definition | integer intervals, a parity split on `y`, or a sign bit on `y` | no |
| Coverage of the factor base | sometimes only "a group of bit strings" (Akshima et al., Lemma 10) | yes for that form; the other two use a Weil bound over `F_p` |
| Contraction engine | field-free | yes |

Kaarelson's paper states that "an analogue over extension fields" is open.
The OpenAI preprint that supplies one engine does not mention characteristic
2, elliptic curves or discrete logarithms.

**What the laboratory already has.** `research/btn_ecdl_20261029/` is a
prototype of this method on the ECC2K-130 curve:

- the relation `A1 + A2 = R` with both summands in a hashed factor base is
  encoded as a network of local predicates;
- the count of solutions agrees with brute force at `n = 5` (three targets)
  and `n = 7` (112 against 112), and a full two-point index calculus recovers
  a planted logarithm on a group of order 11;
- at `n = 131` the network for one addition and two curve-membership checks
  has 105,062 variables, 104,801 predicates and 524,008 edges, with the
  factor-base predicates left out;
- the contractor is plain bucket elimination, a stand-in for the assumed
  engine. The elimination width is 23 at `n = 5` and 34 at `n = 7`.

The repository's native implementation of the method
(`docs/hashed-ecdl.md`, the `hashed-ecdl-tensor` crate) is for prime fields
and does not extend the binary prototype. The prototype is Python, which the
repository's rules no longer allow for new research runs.

**The open problem, stated.** A binary analogue needs a Boolean encoding of
one curve addition over `GF(2^n)`, including inversion in the field, with
`O(n)` edges and low degree, and a factor-base coverage argument that uses
neither integer order nor a Weil bound over a prime field.

**Why the edge count decides it.** The assumed engine's time is
`2^(O(s / sqrt(log s)))`. With `s` of order `n` that is `2^(o(n))`, below
rho's `2^(n/2)`. If the encoding needs `s` of order `n^2`, the time is
`2^(O(n^2 / sqrt(log n)))`, far above rho, even if the engine exists.

**Cheapest falsifier (desk, done by reading the prototype's source).** The
prototype avoids inversion: its addition gadget introduces the slope as a
variable and imposes `slope * (x1 + x2) = y1 + y2`, which costs one
multiplication. Its multiplication gadget is Horner's rule, with `n` steps of
`n` constraints each, so one multiplication costs about `n^2` constraints. A
relation with one addition and two curve-membership checks uses about six
multiplications. That predicts about `6 n^2` predicates, and the recorded
network at `n = 131` has 104,801, which is `6.1 n^2`. The elimination width
grows from 23 to 34 between `n = 5` and `n = 7`. This count is derived from
reading the source (`research/btn_ecdl_20261029/btn.py`, `relation.py`); it
was not re-measured. [pcc:unverified]

- **Result of the falsifier.** The prototype needs order `n^2` edges per
  relation. With the assumed engine that gives time
  `2^(O(n^2 / sqrt(log n)))`, far above rho's `2^(n/2)`. As built, the binary
  version of this method cannot beat rho even if the engine exists. [pcc:unverified]
- **What remains open.** Whether any encoding of one addition over `GF(2^n)`
  has `o(n * sqrt(log n))` edges. That is a question about the smallest
  Boolean circuits for multiplication in `GF(2^n)`, and I did not find a
  source that answers it. Settling it, in either direction, is the whole
  content of this lead.
- **If a near-linear encoding exists.** Port the prototype to the native
  tensor crate so the binary and prime-field paths share one contractor, and
  write the conditional proposition with its hypotheses. That is a theorem
  about an assumed engine, not an attack.

**Standing it must respect.** The repository's hardness record says no such [pcc:unverified]
speed-up may be assumed, and a claimed break is reviewed only by its
breakthrough reviewers. This lead is a conditional statement plus a
falsifier, and should be labelled that way.

### N2. The laboratory's Koblitz systems in `msolve`

- **Mechanism.** The repository's rules require its Gröbner engines to be
  compared with `msolve` on the same inputs, and `examples/gb_cas_export.rs`
  already writes its Boolean decomposition systems in `msolve`'s input format.
  `msolve` 0.9.4 was installed here on 2026-12-14.
- **Cheapest falsifier.** Export the workloads, run each Boolean system in
  `msolve`, and compare its solving degree and answer with what the
  repository's engine recorded.
- **Status.** Running as a separate task; its table is to be added here.
- **Kill for the larger question.** This is a cross-check, so it cannot be
  killed. If `msolve` agrees with the repository's engines on every system,
  that raises confidence in them. If it disagrees, the repository's recorded
  degrees for those systems need re-examination.

### N3. Hamming-ball base with three-point relations

- **Record.** `research/notes/index-calculus/RESEARCH_HAMMING_IDEAL_PDP.md`
  tested the weight-bounded factor base with two-point relations at
  `n = 11` to `19`. The algebra finished only after nearly all of one
  summand's coordinates were fixed, and cost more than enumeration. The note
  names three unsettled things: three or more points, a stronger engine, and
  larger `n`.
- **Cheapest falsifier.** Run the root system of the three-point case at the
  smallest recorded size in `msolve`, and record the degree at which it
  finishes and the matrix size.
- **Kill.** The root system needs a degree whose matrix has more columns than
  the machine can hold at the smallest size, or finishes no higher in the
  search tree than the two-point case did.

### N4. The pure index-calculus lane against matched rho

- **Record.** The lane's relations come from enumerating factor-base pairs
  and looking the result up in a table, which the repository's two-track rule
  classes as generic decomposition. It reports gains only against its own
  baseline, up to `n = 37`, with no rho arm.
- **Cheapest falsifier.** Run its best configuration at the repository's
  `m = 83` gate against the matched rho and the registered Koblitz baseline,
  with every phase charged.
- **Kill.** A cold cost above rho at `n = 83`, which is the expected outcome.
- **Value.** It gives the generic-decomposition track a ranked row at the
  gate size instead of an internal comparison. One of its findings belongs
  with it: at `n = 131` the polynomial basis gives about half the quadratic
  terms of a type-II normal basis for the summation polynomial.

## 4. Mechanisms checked and not proposed

| Mechanism | Why not |
|:--|:--|
| Relations of the form `R = (1 + tau^j) P` with `x(P)` in a Frobenius-stable base | the compact-orbit and Frobenius-invariant bases; closed in round 1 |
| Using the small rational torsion points and the cofactor cosets | `research/notes/ecdlp-general/RESEARCH_TORSION_AUXILIARY_INPUTS.md`; coset filtering is recorded as proposal `IDEA-20260926-ae8f0a` |
| Compressing the Boolean system by the cyclic Frobenius symmetry | the action splits as a trivial part plus irreducibles of dimension `ord_n(2)`, which is `n - 1` here; hypothesis `H-FROB-24f425` and proposal `IDEA-20260922-b19793` cover it |
| Solving-degree bounds for Weil-restricted systems | `RESEARCH_ECC2K130_IC_LITERATURE.md` records the bound of Caminata, Ceria and Gorla as certifying nothing useful here |
| Summation polynomials in elementary-symmetric coordinates | already implemented: `src/cryptanalysis/koblitz_sym_s4.rs` |
| Reusing a precomputed Macaulay basis across targets | experiments `EXP-SBRG-60c55e` and `EXP-PRECOMP-001` |
| Restricting the factor base to one trace class | the trace-class structure in `RESEARCH_FACTOR_BASE_SHAPE_SEARCH.md` |
| Lifting to characteristic zero | needs a curve with trace one; these have orders `4r` and `2r` |
| Abelian-FGLM for the symmetric systems | needs a group of odd order; the symmetric and 2-torsion groups have even order |
| Transfer of the laboratory's exotic prime-field lanes | their formulas assume a short Weierstrass form with `p > 3` and exclude characteristic 2 by construction |

## 5. Corrections to round 1

- **Hamming-ball base (round 1, lead L5).** Round 1 called it undecided and
  proposed a yield test. The laboratory had already run it: the question is
  solver cost, and the result at two points is negative (lead N3 above).
- **ECC2K-130 by rho (round 1, lead L1).** Round 1 presented it as an open
  lead. A campaign is in progress at 5.4% of the expected work.
- **Literature.** Round 1's literature review stopped around 2020 and did not
  include the 2026 preprints or the laboratory's own campaign paper.

## 6. Gaps

- **Curve catalogue.** Unavailable throughout both rounds.
- **Sibling repository.** Read only through the knowledge base at its
  2026-11-20 refresh; the local checkout is encrypted.
- **Primary sources.** ePrint blocks automated downloads. The 2026 preprints
  were read from author-hosted copies; Saroha's response was read as an
  abstract only; the claimed Lean verification of 2026/3020 was not checked.
- **Not run.** The desk falsifier of lead N1 and the test of lead N3.

## 7. Sources checked

**Repository**

- `research/notes/index-calculus/RESEARCH_HAMMING_IDEAL_PDP.md`
- `research/hamming_ideal_pdp_20260930/` (the solver crate and its results)
- `research/btn_ecdl_20261029/README.md`
- `docs/hashed-ecdl.md`
- `research/koblitz_pure_ic_20261213/` (README, protocol, results) and
  `docs/ACTIVE.md` lines for the exotic-smoothness and Koblitz pure
  index-calculus lanes
- `examples/gb_cas_export.rs` (header)
- `research/notes/ecc2k130/RESEARCH_{TRIMOSKA_BENCHMARKS,IC_LITERATURE}.md`
- `research/notes/ecdlp-general/RESEARCH_TORSION_AUXILIARY_INPUTS.md`,
  `research/notes/index-calculus/RESEARCH_FACTOR_BASE_SHAPE_SEARCH.md`

**Knowledge base**, revision `d47bbc4827ae4884b5df841f6110b2f2` (2026-11-20),
`crypto-autoresearcher`. Source IDs are abbreviated to eight hex digits.

- Open problem on the Hamming-ideal base (`a99f04d8`)
- `LEAD-EXO-hashed-factor-base-tensor-ecdl` (`7e5d98af`), literature note on
  Akshima et al. (`91404307`)
- `LEAD-ICE-gag-contraction-planner` (`957bdffd`)
- Open problem on a Frobenius canonicaliser (`279e84a5`)
- Hypotheses `H-FROB-24f425`, `H-BINSTD-74b002`; proposals
  `IDEA-20260922-b19793`, `IDEA-20260926-ae8f0a`, `EXP-SBRG-60c55e`,
  `EXP-PRECOMP-001`

**External**, with reading depth

- Akshima et al., ePrint 2026/3187 (full text, author copy)
- Liu, Zhang, Ren, ePrint 2026/3020 (full text, author copy)
- Kaarelson, "A Fast Algorithm for Elliptic-Curve Discrete Logarithms", v2
  (full text, author copy)
- OpenAI, "The Exponential Time Hypothesis is False" (full text)
- Saroha, ePrint 2026/3145 (abstract only)
- Buran and Nguyen, ePrint 2026/2469 (as reported by the reviewer)
- Garn and Kan, arXiv 2503.02984 (abstract)
- La Scala, Marchesin, Tiwari, "Hamming ideals and Gröbner bases for ISD-like
  syndrome decoding", 2026
- Faugère et al., ISSAC 2013; Caminata, Ceria, Gorla, J. Algebra 621 (2023);
  Smart, J. Cryptology 1999; Silverman's lifting survey (2009)
