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
`O(B²)` at `m = 3` (the general chain is implemented: naively `O(B^{m−1})` with branching at
general `m`), instead of allocating and
transitioning a `|G| ~ p` DP state space. This is a component change in the counting oracle,
not a cube-root result: at the cube-root arity the remaining enumeration is still exponential in
`m`, and the ETH network-value engine remains the scaling obligation.

**Prior-art boundary.** S3 quadratic pair oracles and chained-S3 root search are already recorded
(`research/notes/index-calculus/RESEARCH_RESIDUAL_WALKS.md` §10; `docs/ml-dataset/PRIME-ROOT-CHAIN.md`;
Semaev's chained construction, arXiv:1504.01175 §3). The defensible contribution here is narrower:
exact **ordered-generic, prefix-constrained counting** and its integration into the mirror's
lexLeast walk, with the external mirror vectors above. No novelty claim is made for S3 chaining
itself.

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

### Lead C — cross-prefix quadratic caching (implemented)

The lexLeast walk revisits the same `(x,t)` quadratic across many prefixes. The engine now carries a
content-addressed cache of `solve_quadratic(x,t)` (and, for `m = 3`, of the second quadratic per
intermediate `xS`). Cache hits are counted separately from fresh root computations; the returned
roots and counts are identical. This is an engineering lead, not an exponent lead. Acceptance:
identical counts and lexLeast strings with fewer fresh root computations across the full walk; kill
if cache lookup/allocation costs more than the saved computations. The measured panel is in §3.4.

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

### Lead F — count-guided greedy search (tested, negative)

The engine needs any decomposition, not necessarily the lexicographic minimum, so a greedy walk that
chooses the extension with the larger measured count is a plausible search-order lead. It was
implemented and compared with the canonical walk on identical targets, with separate cold engines.
The greedy walk is correct wherever a decomposition exists, but it is **more expensive on every
nonzero case** in the panel: it evaluates both extensions at every level and high-count branches do
not reduce the remaining work. Example (`p = 1019, m = 3`): canonical 18–19 oracle calls and
1,632–1,756 group adds; greedy 30 calls and 2,106 adds. The full 30-row panel is in
`raw-result.json` under `search_panel`. Decision: rejected for this oracle; retained as a negative
result, not as a future direction.

## 3. What was executed

Native crate: `research/prime_field_cube_root_leads_20261211/native/`.

```
cargo test --release   # 10/10 tests pass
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
x-collisions, off-target sums) return zero or reject as required. Cells where brute force was not
run carry `brute_count: null` and `brute_stats: null`, never a copied value.

**External mirror crosscheck.** The committed mirror binary
`research/kaarelson_mirror_20261210/engine_lexleast.rs` was compiled independently and run on eight
identical inputs. The new engine's lexLeast strings and decoded points match it exactly, including
`p = 251, B = 16` (the power-of-two case that pins the mirror's `Nat.size B` width). Output:
`native/runs/external-mirror-crosscheck.txt`; the same eight vectors are pinned in
`tests::mirror_encoding_vectors`.

### 3.2 Operation counts (all panel rows retained, including zero-count cases)

`sem_quad` = quadratic root computations; `sem_adds` = exact group additions used for verification;
`dp_adds`/`dp_trans` = the DP reference's additions/transitions.

| p | m | sem_quad | sem roots | sem_adds | dp_adds | dp_trans | brute tuples |
|--:|--:|--:|--:|--:|--:|--:|--:|
| 37 | 2 | 14 | 33 | 33 | 161 | 241 | 161 |
| 37 | 3 | 24 | 112 | 0 | 0 | 48 | 0 |
| 101 | 2 | 23 | 58 | 33 | 385 | 513 | 385 |
| 101 | 3 | 36 | 230 | 290 | 290 | 386 | 385 |
| 251 | 2 | 33 | 162 | 81 | 2,353 | 2,689 | 2,353 |
| 251 | 3 | 86 | 382 | 242 | 274 | 354 | 321 |
| 1019 | 2 | 65 | 346 | 81 | 11,969 | 12,673 | not run |
| 1019 | 3 | 220 | 2,238 | 2,114 | 12,994 | 13,218 | not run |
| 4093 | 2 | 129 | 658 | 41 | 42,497 | 43,825 | not run |
| 4093 | 3 | 494 | 6,882 | 5,890 | 54,922 | 55,354 | not run |

Descriptive five-size log–log fits (not asymptotic estimates):

| m | Semaev group-add exponent | DP group-add exponent | Semaev quadratic-solve exponent | DP transition exponent |
|--:|--:|--:|--:|--:|
| 2 | 0.0947 | 1.2347 | 0.4685 | 1.1542 |
| 3 | 1.6055 | 2.1557 | 0.6691 | 1.5187 |

The theoretically relevant columns are the quadratic-solve counts (`~B` at `m = 2`, `~B²` at
`m = 3`) and the DP's state-transition counts. **The Semaev totals are shared-cache panel totals**:
one engine is reused across all targets and prefixes in a cell, and `sem_quad` counts only fresh
computations (cache hits are reported separately in §3.4). They are not cold per-call costs. The
group-add columns are small because most
quadratic roots are rejected before a group addition; they are not a substitute for the solve cost.
The fits are reported descriptively over five different curve fixtures, not as a scaling theorem.

### 3.3 End-to-end toy recovery

The oracle drives the actual lexLeast walk, anchor relations, and target descent. The fixture uses
prime-order, **non-anomalous** curves found by a deterministic scan, a doubled factor-base box when
the minimal-coverage box is too small for full rank, and a direct discrete-log table **only as an
independent control**. The recovery path extracts factor-base logarithms from the full-rank relation
system and uses those recovered values for the target; the direct table is compared afterwards and
is never an input to the recovery. The target is presented to the recovery path by its coordinates;
the known scalar is used only for the final fixture equality check. Every returned relation is
checked by curve arithmetic and the final scalar by `[k]G = Q`. Anchor and target oracle statistics
are retained in `raw-result.json`.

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
| 37 | 31 | 6 | recovered; rank 4/4 after 5 attempts (general chain, cube-root arity) |

**9/9 recovery fixtures pass**, including the general-m algebraic chain at `m = 6`. The `m = 6`
fixture is deliberately confined to the smallest curve: its `O(B^{m−1})` candidate-chain growth is
recorded, not hidden by a larger run.

This is a correctness demonstration of the algebraic engine in the full toy pipeline, with the
factor-base logarithms recovered from the relation system and independently control-checked. It is
**not** a fully charged cold-cost comparison: the enlarged box is a fixture choice, the control
table is extra verification work, and no rho or wall-time claim is made.

### 3.4 Cross-prefix cache panel (Lead C)

Four targets per cell, each driven through the complete lexLeast walk. The shared arm reuses one
engine (and its root cache) across all four; the cold arm constructs a fresh engine per target.
`fresh computations` counts only actual quadratic root computations; `hits` are cache reads. Every shared
and cold lexLeast result is identical.

| p | m | shared fresh computations | shared cache hits | cold computations | identical |
|--:|--:|--:|--:|--:|:--|
| 101 | 2 | 19 | 65 | 38 | yes |
| 101 | 3 | 40 | 489 | 120 | yes |
| 251 | 2 | 32 | 32 | 64 | yes |
| 251 | 3 | 66 | 539 | 188 | yes |
| 1019 | 2 | 64 | 162 | 128 | yes |
| 1019 | 3 | 194 | 1,487 | 564 | yes |

The cache removes about half the fresh root computations at `m = 2` and about two-thirds at `m = 3`
on this panel, with no semantic change. This is a measured engineering component result; wall time
and memory are not claimed.

### 3.5 General-m enumeration panel

The general chain was also run at `m = 2,3,4,5,6` on all five curve fixtures, two targets each:
**50/50 exact count equality with the DP**. Zero-count targets are retained (several `m = 4` and
`m = 6` targets have no generic decomposition on these tiny boxes), so the panel is not a
positive-only selection. The per-cell quadratic-solve, group-add, and DP-transition counters are in
`raw-result.json` under `general_panel`; they are the baseline that any Lead-D compression must reduce.

### 3.6 Review corrections and counter limits

An independent static review of the first draft found four concrete defects, all fixed before this
report:

1. The prefix width initially used `bit_length(B−1)` while appending sign bits; the mirror uses
   `Nat.size B = bit_length(B)`. The engine now uses the mirror width and is pinned to the external
   mirror binary on eight vectors (§3.1). The upstream `netlib.py` x-only encoding is a different
   interface and is not silently mixed in.
2. The first fixture consumed directly tabulated factor-base logs. Recovery now extracts them from
   the relation system; the direct table is only an independent equality control (§3.3).
3. Not-run brute-force cells were serialized with the DP count. They are now explicit JSON nulls.
4. Unsupported oracle selections now raise an error instead of silently falling back to the DP.

Counter scope: quadratic root computations, group additions, DP transitions, and recursion leaves
are different unpriced units. Tonelli–Shanks work, inversions, hash-table operations, allocations,
factor-base construction, and memory are omitted. The fits aggregate mixed curve fixtures and
prefixes, clamp zero counters to one for logarithms, and describe direct counting calls rather than
complete walks. The brute-force recursion counter does not charge its curve additions. Accordingly
these are descriptive prototype measurements, not a component performance claim or an asymptotic estimate.

### 3.7 Search-order panel (Lead F, negative)

Thirty paired search cases at `m = 2,3,6` verify that the greedy walk returns a valid decomposition
exactly when the canonical walk does. On the nonzero `m = 2/3` cases the greedy arm uses more oracle
calls and more group additions throughout; the `m = 6` no-decomposition cases are retained but are
not informative about search cost. This falsifies Lead F for the present oracle.

## 4. Decision and remaining gap

- **Lead A/B/C: supported at component scope.** The algebraic S3-chain oracle is exact, prefix-aware,
  and changes the counting mechanism from a `p`-sized DP to quadratic root computations. The measured
  counters separate the mechanisms as predicted, and the cross-prefix cache preserves every result
  while removing repeated computations.
- **Not a cube-root solution.** The oracle still enumerates `B^{m−1}` candidates at general `m`; the
  practical `m = 6` gap and the ETH network-value evaluation remain open. No statement about a
  deployed curve, a matched-rho win, or a general asymptotic exponent is made.
- **Lead F: rejected.** Count-guided greedy search is correct but uniformly more expensive on the
  measured nonzero cases (§3.7).
- **Next discriminating steps:** (1) measure the general chain's branching and total field work at
  `m = 4..6`, not only its correctness; (2) test Lead D on the smallest `m = 3`/`m = 4` systems,
  killing it if elimination reproduces the candidate enumeration; (3) integrate Lead E's dilation
  schedule only after the oracle's per-model cost is measured; (4) profile the cache's
  allocation/memory cost before any wall-time claim.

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
- `source:3521256f8ad48be7bc21220f69ffa44f` — existing S3 root-finding record identified by the
  independent review; the local records below were read directly for the overlap boundary.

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
  (read as specification; no Python is used by the new engine);
- `research/notes/index-calculus/RESEARCH_RESIDUAL_WALKS.md` and `docs/ml-dataset/PRIME-ROOT-CHAIN.md`
  (prior S3 quadratic/chained root finding; the novelty boundary in §2, Lead A).

## 6. Reproduction

```sh
cd research/prime_field_cube_root_leads_20261211/native
cargo test --release
cargo run --release
python3 -m json.tool runs/raw-result.json >/dev/null  # optional JSON syntax check
```

The run is deterministic (seeded splitmix64 streams; fixed curve/prefix panel). No network, S3, or
external solver is used.
