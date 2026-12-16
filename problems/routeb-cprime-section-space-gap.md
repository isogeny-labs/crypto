# Route B: DL §6 C′ — section-space resolution found (C′ = {Q=0}); branch-structure/genus verification pending

- **Status:** `investigating` — construction RESOLVED (C′ = {Q=0} via
  F(C′) = F(X̃)^ι = k(t)(Z), subagent 2026-12-16 21:30Z); branch
  structure/genus 3 CONFIRMED on the instance (commit `592c6f4a01`);
  remaining gap is the plane-quartic model → descend n=7 → count → name π*.
- **Kind:** measurement gap (the construction is identified; its genus and
  branch structure are not yet verified on the instance)
- **Affected work:** Route B Donagi–Livne §6 construction (T-167, branch
  `g3-p2-round2-native-20261209`, PR #7731): C′ construction → plane-quartic
  model → descend n=7 → count vs frozen [41,2267,103469]/#Jac=90523 → name
  the compatible pairing π*; then correspondence Z, 4b.2 eval Ψ=Φ, 4b.4
  divisor reconstruction, gate runner on the frozen instance, validator/replay.
- **Next action owner:** parent OpenCode session (the previous subagent
  `ses_d80a87121ffezOnmjBrJc6ixG2` died on compaction after logging the
  resolution; a fresh subagent is dispatched for the branch measurement),
  parent reviews.
- **Last updated:** 2026-12-16

## Problem

C′ (the genus-3 curve of DL §6 Theorem 5, Jac(C)/L ≅ Jac(C′)) is now
identified: C′ = {Q=0}, the orbit-invariant quartic, via the section-space
resolution F(C′) = F(X̃)^ι = k(t)(Z) (see "Resolved" below). What is NOT yet
established on the instance is that {Q=0} has genus 3 with the DL branch
structure (f′: C′ → P¹(t) degree 4, 9 branch values, ramification
6×1+3×2 = 12) — the committed measurements said 60 branch values / genus
≥ 27, which the resolution attributes to over-counted branch values and a
lower-bound affine point count, but this must be re-measured before the
descent/count.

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
  - **Hasse-Weil refinement (2026-12-16) — RETRACTED 2026-12-16:** the
    claim "#{Q=0}(F_47) ≤ 4 < 7 ⟹ genus({Q=0}) ≥ 4 ⟹ {Q=0} ≠ C′" was an
    UNDERCOUNT. `trigonal_affine_count_f47` (routeb_canonical.rs:1189) is
    explicitly a LOWER bound: it skips every t where the Z⁴ leading
    coefficient vanishes (poles of the rational model) and omits t=∞, so
    points over the finitely many poles are missing. If the poles carry
    enough F_47 fibres, #{Q=0}(F_47) can be ≥ 7, consistent with genus 3.
    The genus of {Q=0} is decided by the branch structure (Riemann-Hurwitz),
    not by the affine count. The premise-narrowing (a)-(d) below is also
    superseded: the subagent's section-space resolution (next bullet) shows
    (b) deg f′ = 4, (c) ι fixes e₂, (d) distinct conjugates all HOLD, and
    the contradiction came from the genus measurement, not from (a)-(d).
  - **Structural note:** the frozen C is hyperelliptic (C_F: y²=f(x),
    counted by count_hyperelliptic in main.rs verify_p47_run), and the §6
    degree-4 map is f = h∘π₁ (h: P¹→P¹ deg 2 composed with the
    hyperelliptic double cover π₁: C→P¹) — a hyperelliptic specialization
    (§5 is "a degeneration of the general one"). The section-space
    structure / branch types may differ from the generic §6 picture; this
    is the leading candidate for which of (a)-(d) breaks.
- **RESOLVED (subagent, 2026-12-16 21:30Z entry; re-verified by parent):**
  X̃ is the ABSTRACT 8-sheeted etale section cover of U (a section = one lift
  of each of the 3 points of a g′ν′-fibre), NOT a subvariety of (νT̃′)³ with
  global slot coordinates. The S₃ monodromy of the fibre cubic permutes the
  slots, so the fibre-point coordinates uᵢ are NOT functions on X̃ (only
  locally defined) — this is what dissolves "6 ∤ 4": the splitting field
  does not sit inside F(C′) because the uᵢ are not in F(X̃) at all. The
  slot-symmetric functions sY = Y₁+Y₂+Y₃, Z = e₂ = Y₁Y₂+Y₁Y₃+Y₂Y₃,
  m = Y₁Y₂Y₃ ARE well-defined on X̃, with sY² = σ₁+2Z, m² = σ₃,
  sY·m = (Z²−σ₂)/2. Complementation ι flips sY and m, fixes Z, so
  F(C′) = F(X̃)^ι = k(t)(Z) and [F(C′):k(t)] = 4 = deg f′. CONSEQUENCE:
  C′ = {Q=0} birationally — the committed orbit-invariant quartic IS C′,
  not a resolvent. The "60 branch values / genus ≥ 27" and the Hasse-Weil
  lower bound were measurement artifacts (over-counted branch values;
  affine count is a lower bound). Remaining gap: confirm the branch
  structure of {Q=0} gives genus 3 (measurement, next step).
- **Missing capability:** the branch-structure measurement of {Q=0}
  (identify the geometric branch values of {Q=0} → P¹(t), compute Σ(e−1),
  confirm genus 3) and the descent/count of the resulting plane-quartic
  model.
- **What this evidence does not establish:** it does NOT establish that
  {Q=0} has genus 3 on the instance — the committed measurements (60 branch
  values, genus ≥ 27) predate the resolution and must be re-measured with
  the corrected branch interpretation before the descent/count.

## What would unblock it

Confirm on the instance that C′ = {Q=0} has genus 3 with the DL branch
structure, then descend and count.

- [ ] Branch-structure measurement (cprime_section_space_recon): for the
  committed quartic Q = Z⁴−2σ₂Z²−8σ₃Z+(σ₂²−4σ₁σ₃), identify the geometric
  branch values of the cover {Q=0} → P¹(t). Expected 9 = 6 g′ν′-ramification
  values + 3 node images (the σ₃ = D₁D₂D₃ zeros, since node identification
  forces g′ν′(w′₁) = g′ν′(w′₂) = g′(node)). Compute Σ(e−1) at each and
  confirm Riemann-Hurwitz gives genus 3 (Σ(e−1) = 12 = 6×1 + 3×2),
  reconciling with the 60-factor N radical (most of its F_{47^7} roots are
  expected to be poles / non-branching repeated roots, not branch values).
  Verified via fp7 staged gcds + squarefree_decomposition.
- [ ] Then: plane-quartic model → `model.rs::descend(t,·,·,7)` →
  `count.rs::count_quartic_fibre` vs frozen [41,2267,103469]/#Jac=90523 →
  name π* among {5,7,9,11,12,13} (the compatible pairing = the one whose
  C′ counts match; C′ ~ X by Torelli).

Meeting the first condition confirms C′ and unblocks the descent/count and
the downstream correspondence Z / 4b.2 / 4b.4 / gate runner /
validator-replay. These conditions are necessary (no genus-3 confirmation
means no count) and jointly sufficient for naming π*.

## Next discriminating step

- **Action or proof obligation:** fresh subagent implements
  `cprime_section_space_recon` in pairing_dictionary.rs (K-context,
  candidate 5, ruling 0): measure the branch structure of the committed
  quartic and confirm genus 3. Context: the parent session log entry
  2026-12-16T22:10Z and the subagent's 21:30Z entry in
  docs/session-logs/2026-12-15.md carry the resolution and the derivation.
- **Inputs and controls:** candidate 5 (pairing [[0,2],[1,5],[3,4]]),
  ruling 0, K-context alpha=[0,1,2,4]; controls: the ram=6 gate (known
  PASS), the section-invariant form match (known, 262a205edb), the
  Disc_Z(Q) = 2¹²·σ₃²·[(D₁−D₂)(D₁−D₃)(D₂−D₃)]² identity (verified on
  D=(1,2,3): 589824 both ways).
- **Execution limits and stop condition:** exp compute / exp build; if the
  branch structure cannot be made to verify genus 3 + 9 branch values,
  report the exact missing measurement and stop (do not invent a campaign).
- **Outcomes and next actions:** success → descent/count/name π*, then
  correspondence Z etc.; bounded negative → the obstruction narrows to the
  named missing piece, recorded here; the parent reviews either way.
- **Recheck trigger:** subagent idle report.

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
- 2026-12-16 (resolution): the subagent re-read DL §3/§6 from source and
  resolved the section space: X̃ is the abstract 8-sheeted etale section
  cover (uᵢ not global functions), F(X̃) = k(t)(sY, Z, m) with
  sY² = σ₁+2Z, m² = σ₃, sY·m = (Z²−σ₂)/2; ι: sY→−sY, Z→Z, m→−m, so
  F(C′) = k(t)(Z), [F(C′):k(t)] = 4 = deg f′, and C′ = {Q=0} birationally.
  The Hasse-Weil refinement above is RETRACTED (affine count is a lower
  bound; poles + t=∞ omitted). The subagent then died on compaction before
  the branch measurement. Parent re-verified the derivation and re-delegated
  the measurement (cprime_section_space_recon). Unresolved pending genus-3
  confirmation.
- 2026-12-16 (genus 3 CONFIRMED): the branch-structure measurement (commit
  `592c6f4a01`, `evidence/routeb_cprime_branch_structure_p47.log`) confirms
  {Q=0} → P¹(t) has 9 branch values — 6 pure-e=2 from the multiplicity-1
  part of N plus 3 node images (σ₃ zeros) with two shared e=2 points each —
  Σ(e−1) = 12 = 6×1+3×2, consistent with genus 3 (2g−2 = −8+12). The
  orbit-premise diagnostic (`cprime_section_orbit_premise_recon`, the renamed
  cprime_section_space_recon) passes 15/15: the orbit values ARE the 4
  distinct roots of Q → C′={Q=0} fibre-wise. The other 51 N-roots are
  shared-only (unramified), reconciling the 60-root radical. Remaining step:
  plane-quartic model → descend n=7 → count vs frozen [41,2267,103469]/
  #Jac=90523 → name π* (subagent `ses_d7f90ace0ffeQUVEoeWxpQ0JMr`).
  Unresolved pending the count / π* naming.