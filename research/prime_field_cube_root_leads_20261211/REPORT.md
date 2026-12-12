# New leads for the prime-field cube-root ECDLP algorithm

Date: 2026-12-11. Conductor: T-194. Branch: `research/prime-field-cube-root-leads-20261211`.
PR: #7867. Tier: **toy**. Every measured value below is `[pcc:unverified]`.

## 1. Question and honest answer

The user asked to **derive new leads and solve the ECDLP prime-field cube-root algorithm**.

The recorded lane already establishes the precise obstruction: for an `m`-fold index-calculus
relation source with `|FB| = r^{1/m}`, a cube-root total needs relation-finding time
`T(m) ≤ r^{1/3−1/m}`. At the practical `m = 6` balance the generic balanced 3+3 MITM engine costs
about `p^{1/2}` per residual, not the required `p^{1/6}`; the end-to-end native solver recovers
scalars but remains build/scan dominated. The Kaarelson mirror supplies a formal counting-engine
route, with a partial-sum DP oracle and a lexLeast walk implemented at moderate `p`; the efficient
ETH network-value evaluation is the remaining scaling piece.

This report derives new leads against that gap and executes the first one. **It does not establish
a general cube-root algorithm.** It supplies a new, exact algebraic counting oracle, validates it
against the mirror's DP and brute-force references, and uses it in the actual lexLeast walk and in
end-to-end toy scalar recovery. The remaining exponent gap is stated explicitly.

## 2. Derived leads

### Lead A — algebraic S3-chain counting oracle (implemented)

Replace the mirror's `O(p·|F|)` partial-sum DP by direct use of the Semaev equations. For
`y² = x³ + a x + b`, the three-point relation is

```
S3(x, z, t) = (xz + xt + zt − a)² − 4(xzt + b)(x + z + t) = 0.
```

For fixed `x` and target abscissa `t`, this is a quadratic in `z`. With `s = x+t`, `c = xt`,
`a0 = c−a`, the exact coefficients are

```
A = s² − 4c,
B = 2 s a0 − 4(c s + b),
C = a0² − 4 b s.
```

So a two-point decomposition count needs one quadratic solve per admissible `x1`, followed by exact
sign/group verification. A three-point count chains `S3(x1,x2,xS)` and `S3(xS,x3,xR)` through the
intermediate sum abscissa `xS`, with the second quadratic's roots cached per `xS`.

**Cost model.** `B = ⌈p^{1/m}⌉`. The algebraic chain uses `O(B)` quadratic root computations at `m = 2` and
`O(B²)` at `m = 3` (naively `O(B^{m−1})` with branching at general `m`), instead of allocating and
transitioning a `|G| ~ p` DP state space. This is a component change in the counting oracle,
not a cube-root result: at the cube-root arity the remaining enumeration is still exponential in
`m`, and the ETH network-value engine remains the scaling obligation.

**Falsification.** Any count mismatch against the DP or brute-force reference, any accepted
non-generic tuple, or any failure of the planted full-prefix control invalidates the mechanism. A
cost claim would additionally require the quadratic-solve count to fail to scale as `B`/`B²` on the
measured panel.

### Lead B — prefix-aware root filtering (implemented with A)

The lexLeast encoding fixes leading x bits and then sign bits. Each prefix therefore induces an
x-interval and an optional sign condition per point. The oracle applies those conditions **before**
group verification: roots outside the interval are discarded, and only the permitted ordinate sign
is tested. Empty boxes return zero without a DP allocation.

**Discriminator.** A prefix that fixes a complete tuple must return exactly the brute-force
lexicographic minimum; a prefix with no completion must return zero. The panel includes empty,
one-bit, two-bit, and full planted prefixes. Failure of any of these controls kills the prefix
composition even if the unprefixed count is right.

### Lead C — cross-prefix quadratic caching (next implementation)

The lexLeast walk revisits the same `(x,t)` quadratic across many prefixes. A content-addressed
cache of `solve_quadratic(x,t)` (and, for `m = 3`, of the second quadratic per intermediate `xS`)
should remove repeated root work without changing the count. This is an engineering lead, not an
exponent lead. Acceptance: identical counts and lexLeast strings with fewer quadratic root computations across
the full walk; kill if cache lookup/allocation costs more than the saved computations.

### Lead D — resultant or character-sum compression of the chain (open)

The chain's per-step quadratic structure suggests eliminating intermediate `xS` variables by
resultants, or summing the quadratic-residue indicator of each discriminant, instead of enumerating
the first `m−1` abscissae. The required object is a **count**, not just a root set: the number of
prefix-constrained generic tuples. A viable successor must compute that count without materializing
the `B^{m−1}` candidates. The recorded Holant/basis-change lead is a different proposal (a basis
change on the bond spaces); this lead is direct elimination/character summation. Kill condition:
resultant degree or character-sum evaluation still requires the candidate enumeration, or the
generic/sign filter cannot be preserved exactly.

### Lead E — model-dilated acceptance integrated with the oracle (open)

Kaarelson's Theorem-3 coverage is model-averaged over isomorphic dilations. The lab's native
coverage work measures generic coverage around 0.364–0.390 at the paper's small reference sizes,
far above the rigorous lower bound. Integrating the algebraic oracle with the dilation schedule is
necessary for any end-to-end engine claim: the oracle must answer on the presented model, and the
scalar must be transported back and checked. Acceptance requires measuring acceptance over the
models (not only the base curve), charging every dilation and map evaluation, and verifying the
final `[k]G = Q`. No such end-to-end claim is made here.

### Lead E′ — special-structure filters are not assumed

Low-bit/quotient filters, Coppersmith small roots, 3-torsion/descent, and special-`j` shortcuts are
not reused as new leads: the cited barrier and lattice records close or sharply bound those scopes.
Any revival must name the new structure and its measured discriminator.

## 3. What was executed

Native crate: `research/prime_field_cube_root_leads_20261211/native/`.

```
cargo test --release   # 6/6 tests pass
cargo run --release    # all hard checks pass
```

Artifacts: `native/runs/raw-result.json` (schema `prime-field-cube-root-leads/v1`) and
`native/runs/run-output-20261211.txt`.

### 3.1 Correctness panel

Five curve fixtures `(p,a,b) = (37,2,5), (101,3,7), (251,1,9), (1019,5,11), (4093,7,3)`, both
`m = 2` and `m = 3`, arbitrary curve-point targets, empty/one-bit/two-bit prefixes, and a planted
full-prefix control. **129/129 oracle cases agree exactly** between the algebraic oracle, the
partial-sum DP, and (where run) brute-force enumeration. The lexLeast walk matches brute-force
lexicographic minima on the test cases. Negative controls (no-completion prefixes, non-generic
x-collisions, off-target sums) return zero or reject as required.

### 3.2 Operation counts (all panel rows retained, including zero-count cases)

`sem_quad` = quadratic root computations; `sem_adds` = exact group additions used for verification;
`dp_adds`/`dp_trans` = the DP reference's additions/transitions.

| p | m | sem_quad | sem roots | sem_adds | dp_adds | dp_trans | brute tuples |
|--:|--:|--:|--:|--:|--:|--:|--:|
| 37 | 2 | 53 | 33 | 33 | 161 | 241 | 161 |
| 37 | 3 | 180 | 96 | 0 | 0 | 16 | 0 |
| 101 | 2 | 93 | 58 | 33 | 385 | 513 | 385 |
| 101 | 3 | 307 | 230 | 290 | 290 | 386 | 385 |
| 251 | 2 | 113 | 90 | 57 | 1,345 | 1,537 | 1,345 |
| 251 | 3 | 611 | 382 | 242 | 274 | 354 | 321 |
| 1019 | 2 | 225 | 258 | 65 | 8,977 | 9,505 | not run |
| 1019 | 3 | 1,811 | 2,238 | 2,114 | 12,994 | 13,218 | not run |
| 4093 | 2 | 449 | 426 | 33 | 27,649 | 28,513 | not run |
| 4093 | 3 | 3,491 | 4,838 | 4,290 | 43,610 | 43,914 | not run |

Descriptive five-size log–log fits (not asymptotic estimates):

| m | Semaev group-add exponent | DP group-add exponent | Semaev quadratic-solve exponent | DP transition exponent |
|--:|--:|--:|--:|--:|
| 2 | 0.0443 | 1.1443 | 0.4423 | 1.0638 |
| 3 | 1.5480 | 2.1139 | 0.6560 | 1.6499 |

The theoretically relevant columns are the quadratic-solve counts (`~B` at `m = 2`, `~B²` at
`m = 3`) and the DP's state-transition counts. The group-add columns are small because most
quadratic roots are rejected before a group addition; they are not a substitute for the solve cost.
The fits are reported descriptively over five different curve fixtures, not as a scaling theorem.

### 3.3 End-to-end toy recovery

The oracle drives the actual lexLeast walk, anchor relations, and target descent. The fixture uses
prime-order, **non-anomalous** curves found by a deterministic scan, a doubled factor-base box when
the minimal-coverage box is too small for full rank, and a direct discrete-log table for the
factor-base setup. Every returned relation is checked by curve arithmetic and the final scalar by
`[k]G = Q`.

| p | subgroup order n | m | result |
|--:|--:|--:|---|
| 37 | 31 | 2 | recovered; rank 8/8 after 29 anchor attempts |
| 37 | 31 | 3 | recovered; rank 4/4 after 14 attempts |
| 101 | 83 | 2 | recovered; rank 20/20 after 33 attempts |
| 101 | 83 | 3 | recovered; rank 12/12 after 24 attempts |
| 251 | 271 | 2 | recovered; rank 32/32 after 103 attempts |
| 251 | 271 | 3 | recovered; rank 10/10 after 34 attempts |
| 1019 | 997 | 2 | recovered; rank 52/52 after 185 attempts |
| 1019 | 997 | 3 | recovered; rank 16/16 after 65 attempts |

This is a correctness demonstration of the algebraic engine in the full toy pipeline. It is **not**
a fully charged cold-cost comparison: the direct log table and the enlarged box are fixture choices,
and no rho or wall-time claim is made.

## 4. Decision and remaining gap

- **Lead A/B: supported at component scope.** The algebraic S3-chain oracle is exact, prefix-aware,
  and changes the counting mechanism from a `p`-sized DP to quadratic root solving. The measured
  counters separate the mechanisms as predicted.
- **Not a cube-root solution.** The oracle still enumerates `B^{m−1}` candidates at general `m`; the
  practical `m = 6` gap and the ETH network-value evaluation remain open. No statement about a
  deployed curve, a matched-rho win, or a general asymptotic exponent is made.
- **Next discriminating steps:** (1) implement Lead C caching and measure a full lexLeast walk;
  (2) extend the chain counter to general `m` with explicit branching/cost accounting; (3) test Lead D
  on the smallest `m = 3`/`m = 4` systems, killing it if elimination reproduces the candidate
  enumeration; (4) integrate Lead E's dilation schedule only after the oracle's per-model cost is
  measured.

## 5. Sources checked (KB and primary/lab records)

KB: revision `d47bbc4827ae4884b5df841f6110b2f2`, last_refresh 2026-11-20 (stale for December
records; local committed records were read directly). Queries covered prime-field cube root,
decomposition oracle, additive energy, Coppersmith small roots, Semaev counting/lexLeast, and
Holant/basis-change routes.

Accepted KB sources:

- `source:ec1a01421b8dd0ee16615f52d5382f79` —
  `crypto-autoresearcher:knowledge/leads/ecdlp/exotic/LEAD-EXO-holant-decomposition-count-network.yaml`
  (the transfer-matrix/Holant lead; basis change, not this direct quadratic oracle).
- `source:00b370a23944294a5295e364ef4c6b10` —
  `crypto-autoresearcher:knowledge/leads/ecdlp/exotic/LEAD-EXO-gag-holant-semaev-chain.yaml`
  (the GAG/Holant chain and its proposed falsifiers).

Lab/primary records read directly:

- `research/cuberoot_barrier_20261202/{BARRIER,NO_GO,DOORS,SUB_RHO,THETA,TORSION3,CLOSURES}.md`;
- `research/cuberoot_engine_mitm_20261208/README.md` (the measured generic MITM gap);
- `research/ecdlp_cuberoot_fp_20261206/REPORT.md` (the end-to-end native m=6 solver);
- `research/ecdlp-ic-frontier-20261204/{GOAL_LOWMEM_CUBEROOT,MITM_BENCH}.md`;
- `research/prime_field_lead_assessment_20261208/REPORT.md` and
  `research/prime_field_new_leads_20261210/REPORT.md` (the ranked existing routes);
- `research/kaarelson_mirror_20261210/{RESULTS,T3-CLAIM-STATUS,T3-REVIEW,ENGINE-SEARCH-SCOPE,
  EXTRACTION-T3-OBLIGATION1}.md` (the DP oracle, lexLeast walk, and remaining ETH engine);
- `research/kaarelson_coverage_20261118/RESULT.md` (model-averaged coverage);
- upstream `fast-ecdlp` reference `scripts/network/{netlib.py,check_network.py,brute_force.py}`
  (read as specification; no Python is used by the new engine).

## 6. Reproduction

```sh
cd research/prime_field_cube_root_leads_20261211/native
cargo test --release
cargo run --release
python3 -m json.tool runs/raw-result.json >/dev/null  # optional JSON syntax check
```

The run is deterministic (seeded splitmix64 streams; fixed curve/prefix panel). No network, S3, or
external solver is used.
