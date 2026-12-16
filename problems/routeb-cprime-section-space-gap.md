# Route B: the DL §6 orbit-invariant quartic is a resolvent, not C′ — section-space embedding reading contradicted

- **Status:** `investigating`
- **Kind:** proof gap + implementation gap (the section-space embedding
  reading of DL §3/§6 is wrong somewhere; the correct reading that yields
  C′ is not yet identified)
- **Affected work:** Route B Donagi–Livne §6 construction (T-167, branch
  `g3-p2-round2-native-20261209`, PR #7731): C′ construction → plane-quartic
  model → descend n=7 → count vs frozen [41,2267,103469]/#Jac=90523 → name
  the compatible pairing π*; then correspondence Z, 4b.2 eval Ψ=Φ, 4b.4
  divisor reconstruction, gate runner on the frozen instance, validator/replay.
- **Next action owner:** subagent `ses_d80a87121ffezOnmjBrJc6ixG2`
  (dispatched 2026-12-16 by the parent OpenCode session), parent reviews.
- **Last updated:** 2026-12-16

## Problem

We cannot yet construct C′ (the genus-3 curve of DL §6 Theorem 5,
Jac(C)/L ≅ Jac(C′)) because every candidate equation tried so far is the
auxiliary biquadratic resolvent of the section data, not C′ itself, and the
natural section-space embedding reading is internally contradictory.

Instance: the frozen p=47 genus-3 toy instance; X given by its compatible
g^1_4 f_u; the DL chain f → trigonal → bigonal → T′ (3 nodes at the w′ᵢ
pairs, arithmetic genus 4) → canonical embedding on the quadric Q (type
(3,3)) → ruling projection g′ → g′ν′: νT′ → P¹ (deg 3, ram 6, GATE PASSES
ram=6 both rulings, commit c6da405760) → trigonal construction #2 on
νT̃′ →(νπ′) νT′ →(g′ν′) P¹ should give C′ (f′: C′ → P¹ deg 4, genus 3,
9 branch values 6×1+3×2 = 12 ramification).

The orbit-invariant quartic Q = Z⁴−2σ₂Z²−8σ₃Z+(σ₂²−4σ₁σ₃), σᵢ = eᵢ(Dᵢ),
Dᵢ = section_constant(uᵢ)+2·section_linear(uᵢ)·zᵢ at the ruling-fibre
points, has the confirmed section-invariant FORM (CprimeQuartic.lean;
numerically equal to the committed quartic at every split fibre, all 6
candidates) — but its cover {Q=0} → P¹(t) is irreducible with 60 branch
values and genus ≥ 27, NOT genus 3. So {Q=0} is the resolvent, and C′ must
be constructed differently.

## Evidence and uncertainty

- **Observed:**
  - Genus puzzle closure (commits 14a95e1cfa, 15ae8ac49e): G_orig
    irreducible over F_{47^7}(t) (type-(4) fibres), 60 distinct geometric
    roots of N (Yun profile [6,42,0,9,0,3]), genus ≥ 27, affine F_47 count
    0 for all 6 candidates. Evidence: `evidence/routeb_trigonal_all_pairings.log`,
    `evidence/routeb_bigonal_full_suite.log`. [pcc:unverified]
  - Both-rulings discriminator (097f35fcf6): NEITHER ruling of the canonical
    quadric realizes DL g′ν′ via the chart fibre; both give 60 branch
    values / genus ≥ 27. Evidence: `evidence/routeb_ruling_choice_p47.log`.
  - True-fibre pencil diagnostic (d51d57d355,
    `evidence/routeb_true_fibre_pencil_p47.log`): the polar forms ap=A·p,
    ad=A·d lie in the SAME pencil as the chart forms H₀,H₁; the chart fibre
    IS the true g′ν′ morphism fibre (45/45 split-fibre points, 0 z
    mismatches, z²=B verified); the fibre cubic F(u,t) is IRREDUCIBLE over
    F_{47^7}(t) (Galois S₃: patterns [1,1,1]:15, [1,2]:22, [3]:10),
    splitting field degree 6. [pcc:unverified]
- **Derived or proved:** splitting field degree 6 does not divide
  [F(C′):F_{47^7}(t)] = deg f′ = 4. If the fibre-point coordinates uᵢ were
  functions on C′ (the reading "X̃ ⊂ (νT̃′)³ with uᵢ as slot coordinates,
  ι-invariant, descending to C′"), the splitting field would sit inside
  F(C′) and 6 | 4 — false. Also: e₂ = Y₁Y₂+Y₁Y₃+Y₂Y₃ is ι-invariant with
  minimal polynomial Q (degree 4, irreducible), so IF
  [F(C′):F_{47^7}(t)] = 4 then F(C′) = F_{47^7}(t)(e₂) and C′ = {Q=0} —
  genus ≥ 27 ≠ 3. Hence one of: deg f′ ≠ 4, C′ not irreducible over
  F_{47^7}, e₂ ∉ F(C′), or the complementation ι is not "flip all Yᵢ", or
  the embedding X̃ ⊂ (νT̃′)³ is wrong.
  - **Hasse-Weil refinement (2026-12-16):** #{Q=0}(F_47) ≤ 4 (affine F_47
    count 0 + ≤ 4 points over t=∞), but genus 3 over F_47 requires
    ≥ ceil(48 − 6√47) = 7 points, so genus({Q=0}) ≥ 4 — an INDEPENDENT
    confirmation {Q=0} ≠ C′, not relying on the 60-branch-value count
    (which over-counts: non-ramified double roots, ∂Q/∂t ≠ 0 at the
    repeated root, split into two e=1 places contributing 0 to Σ(e−1);
    the genus-puzzle "genus ≥ 27" was an over-count). Since Q irreducible
    and #{Q=0}(F_47) ≤ 4 are verified, at least one of these must be FALSE
    for this instance: (a) fibre of C′ = the 4 ι-orbits of the 8 lifts;
    (b) deg f′ = 4; (c) ι fixes e₂; (d) the 4 orbit values are distinct
    conjugates of e₂.
  - **Structural note:** the frozen C is hyperelliptic (C_F: y²=f(x),
    counted by count_hyperelliptic in main.rs verify_p47_run), and the §6
    degree-4 map is f = h∘π₁ (h: P¹→P¹ deg 2 composed with the
    hyperelliptic double cover π₁: C→P¹) — a hyperelliptic specialization
    (§5 is "a degeneration of the general one"). The section-space
    structure / branch types may differ from the generic §6 picture; this
    is the leading candidate for which of (a)-(d) breaks.
- **Suspected explanation:** the section space X̃ is NOT embedded in
  (νT̃′)³ with the fibre-point coordinates as functions; the correct
  embedding (per DL §3 "closure of X/U in X×X×X" — possibly X×X×X =
  E×E×E with the sections as graphs, or an abstract quotient) changes which
  functions descend to C′ and how deg f′ = 4 is realized. Distinguishing
  these requires re-reading DL §3/§6 exactly and constructing C′ directly.
- **Missing capability:** the correct section-space construction of C′
  (the equation of C′ as a plane quartic / (t,Z) model), and the verification
  that it has genus 3 + 9 branch values.
- **What this evidence does not establish:** it does NOT establish that C′
  does not exist or that DL §6 fails — the construction is correct in
  characteristic 0 / > 3 (DL) and the instance is generic; it establishes
  only that the orbit-invariant quartic route and the current embedding
  reading are wrong.

## What would unblock it

Identify the correct section-space reading of DL §3/§6 and construct C′
directly (not through the e₂ orbit-invariant quartic).

- [ ] Construct C′ = X̃/ι explicitly from the data (E: z²=B(u);
  g′ν′ = (α₀+β₀z)/(α₁+β₁z); νπ′: Y² = S(u)+2L(u)z; fibre = roots of
  F(·,t) + chart z; lifts Yᵢ = ±√Dᵢ), as a (t,Z) model or plane quartic.
  Acceptance: the constructed curve has genus 3 and f′: C′ → P¹(t) of
  degree 4 with exactly 9 branch values, ramification structure
  6·(2,1,1) + 3·(2,2) = 12 (verified via fp7 staged gcds +
  squarefree_decomposition), the 3 type-(2,2) branch values being the
  images under g′ of the identified pairs w′₁₂, w′₃₄, w′₅₆ (node images).
- [ ] Then: plane-quartic model → `model.rs::descend(t,·,·,7)` →
  `count.rs::count_quartic_fibre` vs frozen [41,2267,103469]/#Jac=90523 →
  name π* among {5,7,9,11,12,13} (the compatible pairing = the one whose
  C′ counts match; C′ ~ X by Torelli).

Meeting the first condition establishes C′ and unblocks the descent/count
and the downstream correspondence Z / 4b.2 / 4b.4 / gate runner /
validator-replay. These conditions are necessary (no C′ equation means no
count) and jointly sufficient for naming π*.

## Next discriminating step

- **Action or proof obligation:** subagent
  `ses_d80a87121ffezOnmjBrJc6ixG2` re-reads DL §3 (trigonal construction:
  "X̃/U represents the sheaf of sections of π: (fπ)⁻¹U → f⁻¹U ... X as the
  closure of X/U in X×X×X") and §6 from the fetched paper text
  (arXiv HTML alg-geom/9712027v1), pins down what X̃ is and which functions
  descend to C′, resolves the 6 ∤ 4 contradiction, and constructs C′
  computationally.
- **Inputs and controls:** candidate 5 (pairing [[0,2],[1,5],[3,4]]),
  ruling 0, K-context alpha=[0,1,2,4]; controls: the resolvent Q (known
  60 branches), the ram=6 gate (known PASS), the fibre identity (known).
- **Execution limits and stop condition:** exp compute / exp build; if the
  construction cannot be made to verify genus 3 + 9 branch values, report
  the exact missing lemma/definition and stop (do not invent a campaign).
- **Outcomes and next actions:** success → descent/count/name π*, then
  correspondence Z etc.; bounded negative → the obstruction narrows to the
  named missing piece, recorded here; the parent reviews either way.
- **Recheck trigger:** subagent idle report, or new evidence from DL §3/§6.

## Resolution and history

- 2026-12-16: record created after the true-fibre pencil diagnostic
  (d51d57d355) pinned the contradiction (spldeg 6 ∤ deg f′ = 4) and the
  C′ section-space construction was delegated to subagent
  `ses_d80a87121ffezOnmjBrJc6ixG2`. Unresolved.
- 2026-12-16 (refinement): Hasse-Weil independently confirms {Q=0} ≠ C′
  (genus ≥ 4, not 3; #{Q=0}(F_47) ≤ 4 < 7); contradiction narrowed to
  four testable premises (a)-(d); structural note: frozen C is
  hyperelliptic with f = h∘π₁ (a §5 specialization of §6). Refinement
  sent to the subagent. Unresolved.