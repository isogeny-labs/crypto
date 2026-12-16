# Route B: DL §6 C′ — section-space resolution found (C′ = {Q=0}); genus 3 + 9 branch values confirmed; count blocked on the plane-quartic model

- **Status:** `investigating` — construction RESOLVED (C′ = {Q=0} via
  F(C′) = F(X̃)^ι = k(t)(Z), subagent 2026-12-16 21:30Z); branch
  structure/genus 3 CONFIRMED on the instance (commit `592c6f4a01`);
  count INFEASIBLE on the constructed model (cleared (t,Z) coefficients
  live in F_47^7 — 2/197 in F_47 for every pairing; cleared model
  degenerate over the 24 roots of Q; commits `1c4d4da7d2`, `b57b1e6a80`);
  remaining gap is the plane-quartic canonical model (holomorphic-
  differential local analysis + elimination + Frobenius matrix) →
  descend n=7 → count → name π*.
- **Kind:** measurement gap (the construction is identified; genus 3 and
  the branch structure ARE verified on the instance; the count is blocked
  on the missing plane-quartic model)
- **Affected work:** Route B Donagi–Livne §6 construction (T-167, branch
  `g3-p2-round2-native-20261209`, PR #7731): C′ construction → plane-quartic
  model → descend n=7 → count vs frozen [41,2267,103469]/#Jac=90523 → name
  the compatible pairing π*; then correspondence Z, 4b.2 eval Ψ=Φ, 4b.4
  divisor reconstruction, gate runner on the frozen instance, validator/replay.
- **Next action owner:** parent OpenCode session — branch measurement
  finished (`592c6f4a01`); count-feasibility subagent
  `ses_d7f90ace0ffeQUVEoeWxpQ0JMr` handed back its verdict (commits
  `1c4d4da7d2`, `b57b1e6a80`); alpha-convention subagent
  `ses_d7f4d2646ffe1MU4JUfPmLOvOb` resolved the alpha slip (commit
  `4bdbb2fafa`: corrected alpha [0,1,2,4] in K restores candidate set
  {5,7,9,11,12,13}); the plane-quartic model work is now owned by count
  subagent `ses_d7f44ccd9ffe9W6NYWWsvgfXWb` (in flight).
- **Last updated:** 2026-12-17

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

Genus-3 confirmation is DONE (history below). The count is infeasible on
the constructed (t,Z) model; it is unblocked by building the plane-quartic
canonical model of C′ first.

- [x] Branch-structure measurement (DONE, commit `592c6f4a01`,
  `evidence/routeb_cprime_branch_structure_p47.log`): {Q=0} → P¹(t) has
  9 branch values — 6 pure-e=2 (multiplicity-1 N-roots) + 3 node images
  (σ₃ zeros, two shared e=2 points each) — Σ(e−1) = 6×1+3×2 = 12,
  genus 3 consistent (2g−2 = −8+12); the other 51 N-roots are shared-only
  (unramified), reconciling the 60-root radical.
- [ ] Plane-quartic canonical model of C′ (THE missing piece;
  `canonical_embedding.rs::holomorphic_numerators` is the OPEN stub):
  (i) local valuation analysis at the special points — the 12
  t-ramification points, the 4 points over t=inf, the degenerate fibres
  over the 24 roots of Q (c_4 = Q², deg Q = 24, S_i = n_i/Q simple poles,
  dominant balance Z ~ (t−t₀)^(−1/2), two e=2 Z=inf places, no affine
  points), and the zeros of F_Z on C′ (zero-divisor degree 240, only 12
  of which are the t-ramification points) — giving the 3-dim space of
  numerators P with P·dt/F_Z holomorphic; (ii) elimination of (t,Z) to
  the image plane quartic G over F_47^7; (iii) the Frobenius matrix h
  with G^(47) proportional to G(h·); (iv) `model.rs::descend(t,G,h,7)` +
  `count.rs::count_quartic_fibre` over F_47^k, k=1,2,3 vs frozen
  [41,2267,103469]/#Jac=90523 → name π* (C′ ~ X by Torelli). The counter
  machinery itself is VALIDATED (verify-p47 PASS: count_quartic_fibre on
  x_terms() reproduces the frozen counts, #J(F_47)=90523 prime); the
  blocker is the C′-side model, not the counter. Alternative discriminator
  L=K is ALSO blocked: the bridge iota carrying L0(π) to K/<α> is the
  Recillas trigonal isomorphism Φ : Prym(T~/T)[2] → Jac(C)[2] ("build Φ"
  thread), so neither discriminator can name π* until one of the two is
  built.
- [ ] Candidate-set re-derivation before counting: the live F_47^7-rational
  pairing set is {1,4,5,7,8,9,10,11,12,14} (10), NOT the brief's
  {5,7,9,11,12,13} — 13 is no longer F_47^7-rational and 1,4,8,10,14 are
  newly so (the ruling-construction fix c6da405760 changed the
  construction; the stale assertion in compatible_pairing_cover_recon_diagnostic
  no longer matches). Re-derive the candidate list from the live profile
  (or the L=K filter) before counting.

## Next discriminating step

- **Action or proof obligation:** build the plane-quartic canonical model
  of C′: implement the holomorphic-differential numerators
  (`canonical_embedding.rs::holomorphic_numerators`, currently an OPEN
  stub) via local valuation analysis at the special points listed above,
  eliminate (t,Z) to the image plane quartic G over F_47^7, compute the
  Frobenius matrix h, then `model.rs::descend(t,G,h,7)` +
  `count.rs::count_quartic_fibre` over F_47^k and compare against the
  frozen [41,2267,103469]/#Jac=90523. Context: the count-feasibility
  verdict and the exact missing piece are in the subagent's entry in
  docs/session-logs/2026-12-15.md and
  evidence/routeb_cprime_count_feasibility_p47.log.
- **Inputs and controls:** the verified counter (verify-p47 PASS on
  x_terms()); the section-space construction C′ = {Q=0} with
  F(C′) = k(t)(Z); the Lean-verified relations
  (`section_space_lift_relations`, `cprime_quartic_discriminant`;
  proof gate 23 thm / 0 trusted). Controls: the descent must reproduce
  #X(F_47^k) on the x_terms() model before any C′ count is trusted;
  re-derive the candidate set from the live F_47^7 profile
  ({1,4,5,7,8,9,10,11,12,14}) before counting.
- **Execution limits and stop condition:** exp compute / exp build; if
  the local valuation analysis cannot be made to produce the holomorphic
  space, report the exact obstruction and stop (do not invent a campaign).
- **Outcomes and next actions:** success → counts matching the frozen
  values name π*, then correspondence Z, 4b.2 eval Ψ=Φ, 4b.4 divisor
  reconstruction, gate runner, validator/replay; bounded negative → the
  obstruction narrows to the named missing piece, recorded here.
- **Recheck trigger:** the plane-quartic model subagent's report, or an
  owner decision to build the Recillas Φ bridge instead (the L=K route).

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
- 2026-12-16/17 (count feasibility ASSESSED — infeasible on the constructed
  model): the count-feasibility subagent established: every pairing's
  cleared (t,Z) equation has exactly 2/197 coefficients in F_47 (the rest
  F_47^7), so the naive F_47 fibre count is 0 for every pairing (vs frozen
  41); cleared F = Q²·G (deg Q = 24, S_i = n_i/Q) is degenerate over the
  24 roots of Q; verify-p47 PASS validates the counting machinery on
  x_terms(), so the blocker is the C′-side model; the F_47^7-rational
  candidate set drifted to {1,4,5,7,8,9,10,11,12,14}; the L=K discriminator
  is also blocked on the open Recillas Φ. Route chosen: plane-quartic
  canonical model → descend → count (both brief routes hit the same
  descent wall); handed back rather than half-built. Evidence:
  `evidence/routeb_cprime_count_feasibility_p47.log` (commits 1c4d4da7d2,
  b57b1e6a80). Unresolved pending the plane-quartic model / π*.