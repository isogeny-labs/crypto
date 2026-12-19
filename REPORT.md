# REPORT — Theorem of the Square: standalone Lean formalization and native checks

Date: 2026-12-18 · Repository root: `~/work/wt-theta-square-20261218`
(branch `geometry/theta-square-20261218`, PR #8604)

## 1. The Lean declaration

- **Declaration name:** `TheoremOfTheSquare.theoremOfTheSquare`
  (theorem, inside `namespace TheoremOfTheSquare`).
- **File path:** `TheoremOfTheSquare.lean` (repository root; exists — verified).
- **Statement:** for an abelian group `J` (the Jacobian of a smooth plane
  cubic), a commutative group `B` (line bundles up to isomorphism), a
  `TranslationAction` `act` (with `t 0 = id` and `t x ∘ t y = t (x+y)`),
  all `x y : J` and all line bundles `L : B`:

  ```lean
  act.t x L * act.t y L = act.t (x + y) L * L
  ```

  i.e. `t_x^* L ⊗ t_y^* L ≅ t_{x+y}^* L ⊗ L`.

## 2. The two deduced consequences

1. **`TheoremOfTheSquare.theoremOfTheSquare_twoTorsion`** — for `x ∈ J[2]`
   (hypothesis `hx : x + x = 0`): `(t_x^* L)^{⊗2} ≅ L^{⊗2}`, i.e.
   `act.t x L * act.t x L = L * L`.
2. **`TheoremOfTheSquare.theoremOfTheSquare_fixes_iff`** — under the
  hypothesis `hstab : translationStabilizer act L = ⊥` (trivial translation
  stabilizer, e.g. for a principal polarization or `L = O(P)` in the model):
  `t_x^* L ≅ L ↔ x = 0`, i.e. `act.t x L = L ↔ x = 0`. The stabilizer
  `translationStabilizer` is proved to be an `AddSubgroup J` (the kernel of
  the delta map).

## 3. Remaining `sorry` / `axiom` assumptions (complete list)

**`sorry`: none.** A grep of `TheoremOfTheSquare.lean` finds no `sorry`,
`admit` or `native_decide`, and the `#print axioms` audit (§5) contains no
`sorryAx`.

**Axioms — exactly one user axiom:**

- `deltaIsHomomorphismAx` (declared in `TheoremOfTheSquare.lean`): the
  Mumford delta map `δ_L(x) = t_x^* L ⊗ L^{-1}` of a translation action is a
  group homomorphism `J → B`. This is the theorem of the square in delta
  form; classically it follows from the theorem of the cube plus the seesaw
  theorem (Mumford, *Abelian Varieties*, T.F. 1). It is the geometric input
  of the whole file; everything else is commutative algebra derived from it.
  It is checked natively on the three curves below via the chord–tangent law.

**Hypotheses that are not axioms (assumptions of statements):**

- `hstab : translationStabilizer act L = ⊥` in
  `theoremOfTheSquare_fixes_iff`. It holds in the intended model — for
  `L = O(P)` one has `δ_L(x) = O(−x)`, injective — and was verified
  exhaustively over `J` on all three curves below; it is necessary, since
  (3) fails for the trivial bundle.
- `hx : x + x = 0` in `theoremOfTheSquare_twoTorsion` (the defining
  hypothesis of `x ∈ J[2]`).

**Ambient context data (not constructed in this file, not axioms):**

- `J` as an `AddCommGroup` (chord–tangent group of the cubic), `B` as a
  `CommGroup` (Picard group of line bundles), and the `TranslationAction`
  structure with its two laws (`t_0 = id`, functoriality). The concrete
  model over a finite field is verified natively by `verify_tts.py` (§4).

## 4. Native checks — `python3 verify_tts.py`

Command: `python3 verify_tts.py` (run from the repository root; exit
status 0 = PASS). Deterministic: `SEED = 20261218`, 400 samples per
identity per curve, coefficient field `F_1009` (prime, `p ≡ 1 mod 4`).

Explicit plane cubics `y² = x³ + a·x² + b·x + c` (coefficients `(a, b, c)`):

| curve | polynomial | coefficients | status |
|---|---|---|---|
| C1 | `y² = x³ + 1` | `(0, 0, 1)` | smooth (Δ ≠ 0), `#C(F_1009) = 948` |
| C2 | `y² = x³ + x + 1` | `(0, 1, 1)` | smooth (Δ ≠ 0), `#C(F_1009) = 1034` |
| C3 | `y² = x³ + x²` | `(1, 0, 0)` | **degenerate**: node at `(0,0)`; identities checked on the smooth locus |

Group law: chord–tangent with origin `O` (point at infinity); line bundles
are divisor classes, compared by the Abel–Jacobi invariant; `t_x^* O(P) =
O(P − x)`, so the square identity reduces to `−(x+y) = (−x) + (−y)` under
the geometric law.

**Result: TOTALS: 26257 passed, 0 failed — EXIT: PASS.**

Per-check breakdown (all PASS):

| check | passed | failed |
|---|---:|---:|
| smoothness: no singular points (C1, C2) | 2 | 0 |
| Hasse bound `|#C(F_p) − (p+1)| ≤ 2√p` (C1, C2) | 2 | 0 |
| geometry: tangent third intersection on curve | 2987 | 0 |
| geometry: `p + p + R = O` (collinearity) | 2987 | 0 |
| geometry: line O-p meets curve again at −p | 2987 | 0 |
| geometry: vertical line p, −p, O collinear | 2987 | 0 |
| group law: identity O is two-sided | 3 | 0 |
| group law: closure | 1200 | 0 |
| group law: commutativity | 1200 | 0 |
| group law: associativity | 1200 | 0 |
| geometry: chord third intersection on curve | 1200 | 0 |
| geometry: `p + q + R = O` (collinearity) | 1200 | 0 |
| **(1) square identity: AJ of both sides agree** | **1200** | **0** |
| delta map: `−(x+y) = (−x) + (−y)` [deltaIsHomomorphismAx] | 1200 | 0 |
| corruption control: sign flip detected | 1197 | 0 |
| (2) `J[2]` nonempty (contains O) | 3 | 0 |
| **(2) `x ∈ J[2]`: `(t_x^*L)^2 = L^2`** | **512** | **0** |
| (2) corruption control: fails off `J[2]` | 1196 | 0 |
| **(3) `t_x^*L ≅ L ↔ x = O` (exhaustive over J)** | **2990** | **0** |
| (3) stabilizer of L is `{O}` [translationStabilizer = ⊥] | 3 | 0 |
| degenerate: singular locus is exactly the node (0,0) (C3) | 1 | 0 |

Corruption controls confirm the checks are discriminating: flipping the sign
of `y` changes the Abel–Jacobi invariant by `2y` and is detected whenever
`y` is not 2-torsion (1197/1197 samples where a flip can be detected; the
3 accidental agreements are exactly the 2-torsion cases, skipped), and
identity (2) fails off `J[2]` in every sampled case (1196/1196).

## 5. Lean build and axiom audit

- Toolchain: `leanprover/lean4:v4.35.0` (`lean-toolchain`); Mathlib pinned
  to revision `cfc55fc58714a59dc06e6e79edc6d1d95140d3c2`
  (`lake-manifest.json`, same revision as `~/work/crypto-lean`, whose
  prebuilt olean cache is reused via the `.lake/packages` symlink).
- Build: `lake build TheoremOfTheSquare` (via `exp build`, 20G cap) —
  **completed successfully** (658 jobs; only module-system style warnings).
- `#print axioms` audit (file `AxiomAudit.lean`, run with
  `lake env lean`):

  ```text
  'TheoremOfTheSquare.theoremOfTheSquare' depends on axioms: [propext, deltaIsHomomorphismAx]
  'TheoremOfTheSquare.theoremOfTheSquare_twoTorsion' depends on axioms: [propext, deltaIsHomomorphismAx]
  'TheoremOfTheSquare.theoremOfTheSquare_fixes_iff' depends on axioms: [propext, Quot.sound, deltaIsHomomorphismAx]
  'TheoremOfTheSquare.deltaHomomorphism' depends on axioms: [propext, deltaIsHomomorphismAx]
  ```

  `propext` and `Quot.sound` are standard Lean foundations; `deltaIsHomomorphismAx`
  is the single declared geometric axiom of §3. No `sorryAx`.

## 6. Verdict

The standalone formalization exists and is sound relative to its single
declared geometric axiom: the theorem of the square
(`TheoremOfTheSquare.theoremOfTheSquare`) and both deduced consequences
(`theoremOfTheSquare_twoTorsion`, `theoremOfTheSquare_fixes_iff`) build
against pinned Mathlib with no `sorry`, and `verify_tts.py` passes all
26,257 native checks (0 failures) on two explicit smooth plane cubics and
one degenerate nodal cubic over `F_1009`, including the delta-map axiom,
the square identity, the two-torsion square, the trivial stabilizer, and
their corruption controls.