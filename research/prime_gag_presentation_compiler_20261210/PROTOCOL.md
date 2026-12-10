# Frozen protocol: prime-field GAG presentation compiler

Protocol ID: `prime-gag-presentation-compiler-20261210-v1`  
State: **frozen before implementation and before any solver invocation on a
bound split-graph fixture**  
Claim class: bounded component experiment; `[pcc:unverified]`

## 1. Question and scope

The primary question is whether automatic exact presentation planning lowers
the fully charged cost of the same prime-field two-summand decomposition
predicate. The planner may select a contraction and a monomial variable order;
it may not change the factor base, targets, relation distribution or witness
set.

This is not an ECDLP complexity claim. A pass can retain a relation-oracle
component for a later end-to-end index-calculus model. It cannot establish a
new exponent until the family invariant, relation yield, matrix construction,
linear algebra and scalar-recovery costs are all included.

No SAT backend is exercised in this protocol. SAT remains a separate exact
predicate backend; this experiment tests the higher-ranked unresolved
presentation/F4 discriminator on the already frozen prime-field systems.

## 2. Evidence premise and provenance correction

The sibling study at `crypto-autoresearcher` commit
`7a2f858f43e431ff110a28eb5d7ce6113d16dea0` has these directly checked
artifacts:

- export SHA-256
  `d0c965705ba554a2899140d924596884711948190f7308fba1d9078409237dcb`;
- analysis SHA-256
  `4be344327ad6cffb1c8b183cdc8101bb03f09f08b3c441616a12673ecf0f85e6`;
- independent review SHA-256
  `bee56c7b2dd70a60c7ad9095b99cf44093e0c08864493f50bf700bb42022f1d8`.

That record supports `0.110104169766377` monolithic/chain median F4 matrix
cells and `1.094600828098479` tree/chain cells for 30 `n=m=3` systems over
three extension fields, using msolve 0.6.5. It explicitly supports no
prime-field, ECDLP, scaling, wall-time or other-solver claim.

The values `0.308`, `0.842` and `0.933` printed in
`research/prime_field_new_leads_20261210/REPORT.md` were not present in that
export, analysis or review. They are an unresolved citation mismatch. They are
not priors, thresholds, observations or acceptance inputs in this study.

## 3. Canonical typed IR

For a prime field `F_p`, short-Weierstrass curve
`E: y^2 = x^3 + a*x + b`, oriented interpolation polynomial `h`, public
target `R=(r,s)` and two factor-base coordinates, the source IR has typed
nodes:

1. `Field(p)` and `Curve(a,b)`;
2. `Abscissa(x)` and `Abscissa(z)`;
3. `Membership(u): h(u)^2 - (u^3+a*u+b) = 0`;
4. public `Sign(epsilon)` and `Sign(eta)` selectors in `{+1,-1}`;
5. `OrientedPoint(u,sign): (u, sign*h(u))`;
6. public `Target(r,s)`;
7. `Slope(m)` and `SumToTarget(left,right,target)`;
8. equality nodes over `F_p`.

Constants, variables, additions, multiplications, powers and equalities have
stable canonical encodings. Commutative children are sorted, coefficients are
reduced modulo `p`, zero terms are removed, and every IR plus lowering gets a
SHA-256 identity.

### 3.1 Retained-wire lowering

For each of the four public `(epsilon,eta)` branches, retain `m` and emit the
frozen secant equations

```text
m^2 - x - z - r = 0
x*z - r*m^2 - 2*s*m - r^2 - a = 0
epsilon*h(x) - m*x + m*r + s = 0
eta*h(z)     - m*z + m*r + s = 0.
```

The two membership equations are also emitted for controls whose interpolant
has extra curve intersections; they are omitted only when the frozen fixture
marks the graph complete and the compiler independently proves the exact
membership polynomial identity.

### 3.2 Contracted-wire lowering

Eliminate the slope/sign wire and emit

```text
Membership(x) = 0
Membership(z) = 0
S3(x,z,r) = 0,
```

where `S3` is regenerated from `(p,a,b,r)` by the same explicit formula as the
frozen ladder source. No fixture polynomial is trusted merely because it was
serialized: both lowerings must be regenerated from the source IR and match
the bound fixture after canonicalization.

### 3.3 Bidirectional semantic bridge

For every target group:

- projecting the union of all four retained-wire solution sets to `(x,z)`
  must equal the contracted-wire solution set;
- every contracted root must lift to at least one retained branch and all
  lifts, including multiplicity and failed sign attempts, are counted;
- every lifted witness is replayed with an independent extended-Euclid curve
  implementation and must sum to the public target;
- the resulting signed relation multiset and its rank modulo the curve group
  order must be identical.

The F17 fixture is exhaustively enumerated. On F83/F101/F127, the frozen exact
group-reference sets, polynomial replay, symbolic lowering identities and
independent group replay form the bridge. A solver exit or quotient dimension
is never treated as a proof of semantic equivalence by itself.

## 4. Legal search space and controls

The legal candidates are exactly:

- contracted-wire with both permutations of `(x,z)`;
- retained-wire with all six permutations of `(x,z,m)`, charged across all
  four sign branches.

No equation deletion, target-specific factor, secret selector, planted root or
unlisted rewrite is legal. Equation order is canonical and is not optimized.

For each family the study retains:

- the canonical variable order;
- every legal order during development;
- the development-selected order frozen in `plan.json`;
- one deterministic random legal order selected from SHA-256 of the public
  support signature and seed `20261210`, with identical equations and
  monomial support;
- a byte-identical A/A replay on a frozen subset.

Planner features may contain only `p` bit length, `d`, family, variable and
equation counts, degree/term multisets, polynomial-variable incidence, support
cuts and candidate variable order. Coefficients, target index, expected roots,
signs of planted witnesses, relation presence and solver results from a
holdout cell are forbidden planner inputs. The runner must serialize the
actual feature vector and reject any forbidden field.

## 5. Frozen inputs and sealed split

All 14,040 systems and every target are retained. The input generator manifest
has SHA-256
`c92986cf316d11312bb0a4847756b4d13b8c8aa0162d14d011f7707f3d3a45ee`.
The nine `systems.json` hashes are normative in `protocol.json`.

Development cells, which may be opened only by `develop`, are:

- F83 at `d=3,4,5`;
- F101 at `d=3,4`.

Holdout cells, which `develop` must refuse to read, are:

- F101 at `d=5`;
- F127 at `d=3,4,5`.

The holdout command requires the SHA-256 of a committed `plan.json` generated
from development results. It refuses a dirty tree, a missing plan commit, a
plan not ancestral to `HEAD`, any changed source/protocol/tool hash, or a path
whose bound role is not `holdout`. Holdout diagnostics may evaluate all legal
orders, but the primary candidate and decision rule remain the frozen plan;
no post-hoc replacement is allowed.

## 6. Solver qualification and invocation

The bound backend is msolve 0.6.5 source commit
`5e72b9d99eaea55fe87eb8ac945ec9e914a69327`, built for `x86-64-v4` with one
thread. The qualified binary SHA-256 is
`c8720062a75b83333b79b679fa7acab6d26b77153180a8a0ab786847f4291b92`.
Its local FLINT shared object SHA-256 is
`755316507aa3e311d42b8ed441fc4b0e3321a135692962980e2504b22fe3aaa6`.
Package/source hashes and flags are in `toolchain.json`.

Before any fixture row, the runner must pass:

1. inconsistent `{x-1,x-2}` over F17 gives `[-1]` with `-c 0`;
2. `{x^2-1,y^2-1}` over F17 reports quotient dimension four with the
   prescribed `-c 2` genericity recovery;
3. the exhaustive F17 decomposition fixture has identical solver/replayed
   roots in both lowerings;
4. a parser fixture with hand-counted F4 rounds reproduces exact cells;
5. binary, shared-object and input hashes match.

Measured invocations use `-t 1 -v 2 -P 1`. Start with `-c 0`; a genericity
failure is retained and charged, then at most one `-c 2` recovery is allowed.
Both attempts' F4 cells, rounds, wall, CPU and peak RSS are charged. Timeout,
OOM, signal, malformed output, positive dimension or a second failure is
`INCOMPLETE`, never unsatisfiable and never a zero-cost miss.

## 7. Measurements and accounting

For every candidate and target group record:

- IR nodes and hash; variables, equations, terms and exact operations;
- maximum total degree and degree multiset;
- incidence edges, degree sequence, cut sizes and min-fill induced width for
  the candidate order;
- rendering and planner operations/time;
- all msolve attempts, F4 rounds, sum of `rows*columns`, maximum degree,
  maximum matrix, reduced rows, zero reductions, CPU, wall and peak RSS;
- parameterization/quotient degree where available;
- every projected candidate, failed lift, extra fiber, recovered sign and
  exact group verification;
- relation multiset and modular rank;
- cold, 64-target, 1,024-target and complete-cell totals.

Contracted cost includes one solve, enumeration of every lift/sign fiber and
all relation checks. Retained-wire cost includes all four branches, including
empty branches and retries. Deduplication happens only after exact witness
recovery. Setup and planner construction are charged once per public support
shape and amortized explicitly; no half-table, pair table, expected root or
secret scalar enters either arm.

F4 matrix cells are a solver-work proxy, not field operations. Results report
the full cost vector rather than converting cells to curve additions. A
pricing-band pass requires componentwise dominance: for every nonnegative
weighting of recorded charged components, the candidate/reference ratio is at
most the worst component ratio.

## 8. Development selection and heldout scaling

Development measures all eight legal plans. For each `d` and family, select
the order with the lowest median branch-summed F4 cells across development
fields; ties use total charged attempts, induced width and lexicographic order
in that order. Family selection uses complete cold/64/1,024 totals, not an
individual solver row. The resulting feature table, selected family/order,
random controls and source hashes are frozen in `plan.json` and committed
before holdout.

Four increasing-size semantic/performance points are required: exhaustive
F17 plus `d=3,4,5` at F127. Performance scaling is judged on the three F127
degrees and cross-checked on the independent F101/d5 holdout. With only three
performance degrees, any slope is diagnostic rather than asymptotic evidence.

## 9. Decision rule

All decisions require zero semantic, hash, parser, mutation, relation or rank
failure.

`RETAIN_COMPONENT_LEAD` requires all of:

1. frozen-plan total F4 cells, attempts, lift/recovery operations and peak RSS
   are each at most `0.90` of the canonical reference in every holdout cell at
   cold, 64, 1,024 and complete-cell accounting;
2. the upper endpoint of a paired target bootstrap for total F4-cell ratio is
   at most `0.90` in every holdout cell;
3. the F127 `d=3,4,5` log-cost Theil--Sen slope is no worse than the reference;
4. the selected plan beats its deterministic matched-support random control,
   or the report explicitly attributes the result to family contraction rather
   than planning;
5. no extra fiber, failed branch, plan construction or witness recovery
   restores the reference cost.

`ENGINEERING_ONLY` applies when exact F4 or wall constants improve but the
complete componentwise gate, query count or heldout slope does not. This does
not advance an index-calculus complexity claim.

`KILL_PRESENTATION_LEAD` applies when the frozen plan exceeds `0.90` in any
required holdout accounting point, semantic conversion changes the relation
set/rank, extra fibers cancel the reduction, or the development choice fails
to generalize.

`INCOMPLETE` applies to missing cells, solver/tool failure or an unopened
holdout. It is not evidence for or against the hypothesis.

Even `RETAIN_COMPONENT_LEAD` advances only to the next obligation: prove the
family invariant and insert measured relation collection, sparse linear
algebra and scalar recovery into the complete prime-field IC/rho model.

## 10. Mutation controls

The implementation must reject at least:

1. one flipped secant sign coefficient;
2. one deleted sign branch;
3. one changed `S3` coefficient;
4. an incorrect inverse variable permutation;
5. an injected expected-root/planted-index planner feature;
6. one modified matrix dimension in a parser fixture;
7. one extra and one missing projected root;
8. a changed holdout role or plan hash;
9. a relation-rank row mutation.

## 11. Custody and storage

The original deterministic fixture tree remains local and hash-bound; it is
regenerable from committed native source. Compact source, plans, metrics,
receipts, logs needed to audit parser decisions and result manifests are
committed to Git. Large raw stdout is summarized with sampled raw logs and
whole-run hashes. No S3 operation is authorized or required.

Every result remains `[pcc:unverified]` until independently replayed and
reviewed.
