# Formalization roadmap: from `ECSolve.Verification` to Theorem 1.2

Date: 2026-12-15. Scope: `extension/formal/` only; upstream was not modified.

## 1. What the two Lean artifacts currently say

### 1.1 Archived machine-checked theorem (Theorem 1.1)

Specification: `upstream/kzoacn-lean/lean/ec-dlog-lean/certified/ECSolve/Specification.lean`.

Relevant definitions (all in `namespace ECSolve.Specification`):

* `Bits`, `digits`, `number`, `pair`, `output` — exact input/output bit code.
* `rate t c` — two clauses:
  `Tendsto (log (t q) / √(log q * log (log q))) atTop (nhds c)` and
  `∀ ε > 0, ∀ᶠ q, t q ≤ exp ((c+ε) √(log q * log (log q)))`.
* `halts M w v t` — Mathlib `TM0.Machine`, starting in state `0` on `tape w`,
  reaching `tape v` in some `j ≤ t` steps and then taking a halting step.
* `SearchAt c`, `OrderAndSearchAt c` — existential over finite alphabet/state
  size `a,s`, a fixed `TM0.Machine`, and a clock `t`, with uniform correctness
  on every valid `CurveInput` (including fields, curves, points, order).

Proved in `certified/ECSolve/Verification.lean`:

* `ECSolve.elliptic_discrete_logarithm : ∃ c > 0, SearchAt c`
* `ECSolve.order_and_logarithm : ∃ c > 0, OrderAndSearchAt c`
* `ECSolve.single_tape`, `ECSolve.multi_tape`, `ECSolve.all_finite_fields`.

The constant `c` is an unspecified existential upper bound produced by the
algorithm/compiler (`Algorithm.pair_program Gauss.polynomial`). The tuned
result `ECSolve/TunedResult.lean` proves constants `k * √2` for a natural `k`
from the same main program (still existential in `k`). It does **not** prove a
numerical bound such as `√12` for that machine.

### 1.2 Supplemental formalization for the explicit-constant paper (Theorem 1.2)

Location: `upstream/kzoacn-math/lean/ec-dlog-sqrt12/`.

* `ECIdentity/Rate.lean`: rounded parameters (`raw`, `dim`, `width`, `radix`,
  `bits`, `scale`, `lScale`), cost profiles, `twoCosts`, and limit lemmas.
* `RateSqrtTwelve.lean`:
  * `dim d`, `a`, `g`, `k`, `A`, `B`, `Y`, `work`, `total`, `outerOps`, `scan`,
    `nodes`, `nodeTime`.
  * `Charges` (list of actual step counts split into global/local steps) and
    `Charges.total_le` (`t ≤ total (2*C) n`).
  * `Schedule` (five stage-size bounds plus an assumed `elapsed` inequality
    for single-tape transitions).
  * `Schedule.total_le` (`t ≤ total (5*C) n`).
  * `exact_clock`: from eventual `Schedule (bits q) C (time q) ...`, the
    clock `clock time q = max (time q) ⌈exp (√12 * lScale q)⌉` satisfies both
    clauses of `ECSolve.Specification.rate` with constant `√12`, and dominates
    `time`.
  * `field_limit`, `upper_bound`, `from_count`, `optimum`, `below_four`.
* `LocalTape.lean`: `run`, `position`, `Reads`, `Frame`, `local_run`,
  `local_prefix`, `local_halt`, `replay`, `return_home`, `left_return`,
  `buffer_return`. All are **conditional** on the address/read-window bound
  (`Reads M a n W` or an explicit position bound). They do not prove that any
  particular algorithm stays in a window.
* `AgainstV1.lean`: imports the real `ECSolve.Specification` and proves
  `SqrtTwelveInterface.rate_at_v1` (clock matches the archived `rate`) and
  `halts_at_v1` (LocalTape run agrees with archived `halts`). This file needs
  the 508-module v1 object tree and is optional.

### 1.3 The exact relationship / missing links

The two papers promise the **same mathematical predicate** on the **same
encoding and TM0 model**:
Theorems 1.1 and 1.2 both claim existence of a fixed deterministic one-tape
machine with `SearchAt c` / `OrderAndSearchAt c`, differing only in that
Theorem 1.1 leaves `c` existential while Theorem 1.2 claims `c = √12` with a
different algorithm (sphere/elliptic-net algorithm vs prefix-query algorithm).

The current Lean development proves:

1. `∃ c > 0, SearchAt c` and `∃ c > 0, OrderAndSearchAt c` for the archived
   prefix-query machine (and tuned variants `k√2`).
2. A conditional clock theorem: if some actual machine/time satisfies
   `Schedule (bits q) C (time q) ...` eventually, then the explicit clock has
   `rate ... √12`.
3. A conditional tape-locality theorem: changing tape outside the read window
   preserves a confined run and its halting.
4. A compatibility interface between the local supplement and the archived
   specification (`AgainstV1.lean`, not built in this workspace).

It does **not** yet prove `SearchAt (√12)` or `OrderAndSearchAt (√12)` for any
concrete machine. The missing pieces, in dependency order:

| # | Missing formal object | Where in paper | Status / notes |
|---|---|---|---|
| G1 | Definition of the sphere algorithm as a `TM0.Machine` (finite control and alphabet), uniform in `p,m,f,a_i,P,Q` | Thm 1.2, §§3–10 | Not defined anywhere in Lean |
| G2 | Correctness of the elliptic-net gate weight `Ω(v)` and nonvanishing support | §3, Prop 3.2 | Generic algebra now in `Telescope` + our `GateSupport.lean`; existence/vanishing of the specific net `W_v` and regularized quotient `C_{b,v}` still needs the new net construction (some related algebra exists in the 37 `ECIdentity` modules, but not connected to this algorithm) |
| G3 | Primary decomposition, choice of centers/radii/sphere sums, digit recovery, shortest representation isolation | §4 | Not formalized |
| G4 | Tate/theta deformation, projection, interpolation data, base change to residue field | §5, §7, §8 | Partially adjacent in `ECIdentity/*`, not for this algorithm |
| G5 | General shell-weight Lemma 6.1 (`A ≥ 2` even, `h ≥ 1`, `H_h=⌊h N_0^2/12⌋`, rational weights `c_j`) | §6, Lemma 6.1 | **Not proved generally**. Uses theta functions on a finite quadratic module, Weil representation, valence formula. Only the concrete Example 6.2 instance is now checked in `ShellWeights.lean` |
| G6 | Digit induction / reflection involution and equality modulo `t^{K+1}` (Lemma 6.4) | §6 | Not formalized |
| G7 | Exact arithmetic over `R = Z/p^m` (damped congruences, CRT interpolation, Fourier/quadratic phases, rational approximation/rounding) | §8–§9 | Not formalized for this algorithm (a different arithmetic stack is in the certified project) |
| G8 | Stage cost bounds `G ≤ … Y^8`, `S ≤ … Y^2`, `N ≤ … Y^2`, `L ≤ … Y^4 n^{d/2}`, `S0 ≤ …` (Lemmas 10.1–10.3) | §10 | `Schedule` merely assumes them |
| G9 | Construction of the one-tape simulation and proof of its transition bound `Schedule.elapsed` from the two-zone implementation (Lemma 10.4) | §10 | `LocalTape` checks invariance under confinement, not the simulation cost or existence of a confined program |
| G10 | Establish the read/confinement bound for that concrete TM0 run | §10 | `LocalTape.Reads` assumption not discharged |
| G11 | Tie into archived spec with `C` and explicit clock | `AgainstV1`, `SphereBridge` | Assembly theorem now in `SphereBridge.lean`; adapter to archived `ECSolve.Specification` written in `ECSolveAdapter.lean` but not compiled locally (needs v1 object tree) |

## 2. Formal artifacts added in `extension/formal/lean/`

All files compiled against the locally available Lean 4.31.0 + cached Mathlib
(`keyai-lean-verification/repo/.lake/packages`, Mathlib rev
`fabf563a7c95a166b8d7b6efca11c8b4dc9d911f`). No 508-module build was run.

### 2.1 `ExplicitSpec.lean` (checked)

A standalone copy of the pure, presentation-independent part of
`ECSolve.Specification`:

* exact copies of `Bits`, `digits`, `number`, `pair`, `output`, `tape`,
  `halts`, `rate` (with `outputPair` added);
* `MachineProblem` and `MachineProblem.At c` parameterized over arbitrary
  input/output types;
* `SearchAt {Input} size encodeInput correct c` and
  `OrderAndSearchAt {Input} size encodeInput correctPair c` which are
  definitionally the archived predicates when instantiated with
  `CurveInput`, `fun D => D.q`, `input`, `correct`, `correctPair`;
* `halts_mono`: increasing the time allowance preserves `halts`.

### 2.2 `SphereBridge.lean` (checked)

Imports `ExplicitSpec`, `RateSqrtTwelve`, `LocalTape`.

* `halts_iff_local`: `ExplicitSphere.halts` ↔ `LocalTape.run` + final halt.
* `charged_machine_at`: given any `MachineProblem P`, fixed finite
  `M : TM0.Machine`, raw time `time`, correctness for every input, and eventual
  `Schedule (bits q) C (time q) ...`, proves `P.At (√12)` with the same `M`
  and clock `SqrtTwelveRate.clock time`.
* `charged_searchAt` / `charged_orderAndSearchAt`: specializations exactly to
  the archived `SearchAt`/`OrderAndSearchAt` shapes.
* `rate_clock_of_schedule`: unpacks the explicit clock predicates.
* `sqrt12_parameter_optimum`: proves the displayed parameter algebra
  `10/√12 < √12` and `6/√12 + √12/2 = √12`.

This is the clean bridge statement: **the only remaining hypotheses for
`SearchAt √12` are exactly machine existence, correctness, and the eventual
`Schedule` bounds** (and, if one wants a machine built from a record-level
implementation, the simulation/cost/locality lemmas discharging `Schedule`).

### 2.3 `GateSupport.lean` (checked)

Imports the upstream generic `ECIdentity.Telescope`.

* Defines the paper's (3.9) `Omega W e V a C n` literally.
* `omega_eq_weighted`: agrees with `ECIdentity.Telescope.weighted`.
* `omega_identity`: division-free telescoping identity for `Omega` from
  `NetLaw`, `W V ≠ 0`, `a 0 = 0`, monotone chain, edge quotients `C_k`
  satisfying `W(k•V) = W(V) C_k`.
* `omega_support_iff`: under specialization `σ`, group map `π`, the net-vanishing
  hypothesis `hzero : σ(W u)=0 ↔ π u=0`, annihilator `a n • π V = 0`,
  nonzero shift conditions, homogeneous quotient form `hform`
  (`C(a n) = homogeneous ...`), and nonzero leading coefficient `σ(c d) ≠ 0`,
  proves `Omega (σ∘W) ... ≠ 0 ↔ π V = 0`. This is Proposition 3.2 in the
  paper's notation; the net construction/vanishing and quotient hypotheses are
  explicit assumptions, not re-proved here.

### 2.4 `ShellWeights.lean` (checked; pure Lean core, no Mathlib)

Formalizes the finite content of Example 6.2 (`A=2`, `h=2`, `B=5`, `H_2=66`):

* enumerates all coordinate pairs `(v,w) ∈ [-8,8]^2` using shifted `Nat`
  indices; proves via an invariant over `foldl insertPair` that the computed
  table equals `coordCount n r` for `n < 67`, `r < 5`, and kernel-checks the
  table against its explicit 67×5 values;
* defines the norm-split shell count
  `shellCount j z0 z1 = ∑_{n≤j} coordCount n z0 * coordCount (j-n) z1`;
* proves `example_counts`: for all `z0,z1 < 5`,
  * `(z0,z1) = (0,0)`: `(a_0,a_2,a_66) = (1,0,0)`;
  * otherwise `(a_0,a_2,a_66) = (0,1,48)`;
* proves `example_shell_weights`: for all `z0,z1 < 5`,
  `3*a_0 + a_66 = 3 + 45*a_2`, i.e. the cleared-denominator form of
  `a_0 - 15 a_2 + a_66/3 = 1`.

Limit of this artifact: it proves **only** the `A=2,h=2` concrete instance,
not the general modular-forms Lemma 6.1 for arbitrary `h`/bound `H_h`.

### 2.5 `ECSolveAdapter.lean` (written, NOT compiled locally)

Optional integration file for a full `ec-dlog-lean-v1` object tree. Contains
`ECSolveAdapter.searchAt_iff`, `orderAndSearchAt_iff` (definitional packaging
against `ECSolve.Specification`) and
`searchAt_sqrt12_of_charged` in archived notation. It cannot be built in this
workspace without the archived 4.30.0-rc2/Mathlib-`5450b53...` objects and the
50-module local closure of `ECSolve.Specification`; it is intentionally kept
out of `check.sh`.

### 2.6 Compatibility patch for local check

`patches/upstream-4.31-compat.patch` (applied only to staged copies, never to
`upstream/`):

1. `ECIdentity/Rate.lean` `dim_tuning`: add `unfold dim` before `simpa`.
2. `LocalTape.lean` `buffer_return`: replace `by dsimp; omega` with
   `by constructor <;> omega`.

Both are Lean 4.31 tactic-portability edits; they do not change statements.

## 3. Proved vs assumed (explicit)

**Proved in Lean (kernel checked; axioms `propext`, `Classical.choice`,
`Quot.sound` only):**

* `ExplicitSphere.halts_mono`.
* `SphereBridge.halts_iff_local`, `charged_machine_at`, `charged_searchAt`,
  `charged_orderAndSearchAt`, `rate_clock_of_schedule`,
  `sqrt12_parameter_optimum`.
* `GateSupport.omega_eq_weighted`, `omega_identity`, `omega_support_iff`
  (relative to the stated generic net hypotheses).
* `ShellWeights.example_counts`, `ShellWeights.example_shell_weights`
  (finite Example 6.2, via kernel reduction).

**Assumed / not proved by these artifacts:**

* Existence and correctness of the sphere-algorithm TM0 machine (G1–G8, G10).
* The five stage bounds and the scan/elapsed inequality inside `Schedule`
  except as hypotheses; `Schedule.total_le`/`exact_clock` are upstream and
  conditional.
* That a concrete tape run satisfies `LocalTape.Reads` / remains in a window.
* The general shell-weight Lemma 6.1 and Lemma 6.4 induction.
* The net construction `W_v` and regularized quotient `C_{b,v}` for the new
  algorithm (the generic algebraic support theorem is proved, its geometric
  inputs are assumed).
* `ECSolveAdapter.lean` (not locally typechecked).

## 4. Roadmap to full formalization of Theorem 1.2

Ordered to maximize reusable progress and keep each milestone checkable:

1. **Integrate bridge in pinned environment (small).**
   Build `ECSolveAdapter.lean` with the archived 508-module object tree
   (Lean 4.30.0-rc2, Mathlib `5450b53...`), or substitute its pure interface
   in the main project. Result: `charged_searchAt` in `ECSolve.Specification`
   notation; no new math.

2. **Formalize the record/cost model of Section 10 (medium).**
   Define short records, record operations, node calls, and the local/outer
   loops in Lean; prove the counting lemmas (Lemmas 10.1–10.3) to construct
   the `G,S,N,L,S0` values and discharge `Schedule.globalOps` etc. This turns
   `Schedule` from an assumption into a consequence of a concrete record
   program.

3. **Formalize Lemma 10.4 single-tape compilation and `Schedule.elapsed`
   (large).**
   Build the two-zone machine with fixed track alphabet and positional counter,
   prove (i) the step bound
   `(1+R0)^O(1) [(G+N+1)(1+S+S0)+N(L+1)(1+S0)]` and (ii) the confinement
   hypothesis needed by `LocalTape.local_halt`/`return_home`. This is the
   missing link between `LocalTape` (locality) and `RateSqrtTwelve.Schedule`
   (elapsed bound).

4. **Formalize the algebraic core of the sphere search (large, splittable).**
   * Connect `GateSupport.omega_support_iff` to the new `W_v`/`C_bv`
     construction (or port the needed parts of the 37 `ECIdentity` modules).
   * Formalize primary decomposition and sphere isolation (Section 4), plus
     digit recovery.
   * Formalize Lemma 6.4's finite digit/reflection identity using arbitrary
     shell weights; this is mostly finite sums/involutions and is independent
     of modular forms.

5. **General shell-weight lemma (research-level formalization).**
   State Lemma 6.1 as an abstract existence theorem; formal proof needs finite
   quadratic modules, theta series, Weil matrices, `Γ_1(N_0)` multiplier and
   valence formula. Consider first formalizing the finite linear-algebra
   reduction (`1` in the span of the count vectors implies weights exist) and
   the constructive elimination; then the analytic nonvanishing input.

6. **Node evaluation / arithmetic / Gaussian solver (large).**
   Formalize the exact-arithmetic interpolation/CRT/Fourier/interval/Gaussian
   pipeline of §§8–9 and Appendix A. This is the biggest engineering block and
   is largely independent of the net/search layers; the certified project's
   `Gauss*.lean`/`HKZ*.lean` files are reusable design references, not the
   same algorithm.

7. **Final theorem.**
   After steps 2–6 instantiate `SphereBridge.charged_searchAt` (and
   `charged_orderAndSearchAt`) and optionally `Coverage.all_fields` to obtain:
   `ECSolve.Specification.SearchAt (Real.sqrt 12)` and
   `ECSolve.Specification.OrderAndSearchAt (Real.sqrt 12)`; combined with the
   existing existential theorem this upgrades the bound from
   `∃ c, SearchAt c` to `SearchAt √12` (and could also derive
   `∃ 0 < c ∧ c ≤ √12 ∧ SearchAt c`).

## 5. Commands and recorded results

Environment found:

* toolchains under `~/.elan/toolchains`: 4.19.0, 4.31.0, 4.34.1, 4.35.0,
  4.35.0-rc4, 4.36.0. The archived pin 4.30.0-rc2 is not installed.
* cached Mathlib builds exist for 4.19, 4.31
  (`keyai-lean-verification/repo/.lake/packages`, rev `fabf563...`, 8.8G .lake)
  and 4.35; no build at the archived `5450b53...` revision. We used the 4.31
  cache and the two tiny compatibility edits above; no fresh Mathlib build.

Compilation commands (staged copies; upstream untouched). Logs are in
`extension/formal/results/`:

```sh
# base env
export LEAN=/home/adamburan/.elan/toolchains/leanprover--lean4---v4.31.0/bin/lean
export PACKAGES=/home/adamburan/work/keyai-lean-verification/repo/.lake/packages
export LIBS=$(for p in "$PACKAGES"/*; do [ -d "$p/.lake/build/lib/lean" ] && printf '%s:' "$p/.lake/build/lib/lean"; done)
export LIBS=${LIBS%:}
# staged files in /tmp/opencode/formal-probe31 (upstream copies + our four files)
cd /tmp/opencode/formal-probe31
export LEAN_PATH="$PWD:$LIBS" LEAN_NUM_THREADS=1
$LEAN -DwarningAsError=true -o ECIdentity/Rate.olean ECIdentity/Rate.lean      # Rate.log
$LEAN -DwarningAsError=true -o Telescope.olean Telescope.lean                  # Telescope.log
$LEAN -DwarningAsError=true -o LocalTape.olean LocalTape.lean                  # LocalTape.log
$LEAN -DwarningAsError=true -o RateSqrtTwelve.olean RateSqrtTwelve.lean        # RateSqrtTwelve.log
$LEAN -DwarningAsError=true -o ExplicitSpec.olean ExplicitSpec.lean            # ExplicitSpec.log
$LEAN -DwarningAsError=true -o GateSupport.olean GateSupport.lean              # GateSupport.log
$LEAN -DwarningAsError=true -o SphereBridge.olean SphereBridge.lean            # SphereBridge.log
$LEAN -DwarningAsError=true -o ShellWeights.olean ShellWeights.lean            # ShellWeights.log
```

All modules exited 0 with `-DwarningAsError=true`. `#print axioms` in all logs
shows only `propext`, `Classical.choice`, `Quot.sound`.

Reproducible wrapper: `extension/formal/check.sh` stages the upstream files,
applies the compatibility patch to the staged copies, compiles all eight
modules, and audits the `#print axioms` lines. It can use prebuilt upstream
objects with `OBJECT_CACHE=/tmp/opencode/formal-probe31`. A full `exp build`
attempt hit extreme host contention (load average ~150) and did not complete
within the session; the individual module logs above were produced on the
same machine/cache and are the checked evidence. `bash -n check.sh` passes.
On a less loaded host run:

```sh
cd /home/adamburan/work/ecdlp-net-extend-20261215
exp build -- bash extension/formal/check.sh
# or with the cached upstream oleans:
OBJECT_CACHE=/tmp/opencode/formal-probe31 exp build -- bash extension/formal/check.sh
```

No `upstream/` or other `extension/` subdirectory was modified.
