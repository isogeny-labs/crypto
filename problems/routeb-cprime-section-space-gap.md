# Route B: DL §6 C′ — section-space resolution found (C′ = {Q=0}); genus 3 + 9 branch values confirmed; constructive equivalence: π* = candidate 7, UNIQUE (sweep complete: 5/9/11/12/13 STOP, 7 MATCH)

- **Status:** `investigating` — construction RESOLVED (C′ = {Q=0} via
  F(C′) = F(X̃)^ι = k(t)(Z), subagent 2026-12-16 21:30Z); branch
  structure/genus 3 CONFIRMED on the instance (commit `592c6f4a01`);
  h-ansatz searches exhausted (identity 0-for-6, permutation 0-for-6,
  diagonal existence-negative — do NOT rerun unchanged); the constructive
  route is IN FLIGHT: bitangent-pairing solver (H^T maps the 7 stored
  Aronhold covectors of the theta-built X (fbar) into the enumerated 28
  bitangents of G′, then G′ = μ·fbar(H·)) with three verified fixes
  (bt_restrict coefficient-baking, bt_biv_strip_y, bt_roots powmod seed;
  commits 7105010a8d, 666a6b37aa). fbar A/A control PASSES (28 enumerated,
  0 missing); solver A/A self-test PASSES (recovers a verified non-identity
  automorphism pairing) ⇒ candidate 5's STOP (1,965,600 candidates, no H)
  is a REAL negative: G′(5) ≇ fbar over F_47^28. Five-candidate sweep
  {7,9,11,12,13} COMPLETE (2026-12-17 17:56-19:10 PST): 7 MATCH, 9/11/12/13
  all STOP (each an exhaustive pairing-solve of 1,965,600 candidates, no H).
  Remaining gap: CLOSED — pi* = candidate 7 is UNIQUE among
  {5,7,9,11,12,13} (exactly one MATCH; no second MATCH, so no further
  discriminator needed). Candidate 7 MATCHed all five
  stages: log /tmp/opencode/cprime_cand7.log, 770.75s — H verified on all 7
  W-covectors into |V| = 28, mu square-verified, Frobenius ratio mu^46,
  descent n = 28, counts [41,2267,103469] and #Jac = 90523 = frozen.
- **Kind:** measurement gap (the construction is identified; genus 3 and
  the branch structure ARE verified on the instance; the count is blocked
  on naming the pairing π*, now via constructive projective equivalence)
- **Affected work:** Route B Donagi–Livne §6 construction (T-167, branch
  `g3-p2-round2-native-20261209`, PR #7731): C′ construction → plane-quartic
  model → constructive equivalence vs fbar (bitangent pairing) → descend
  n=7 → count vs frozen [41,2267,103469]/#Jac=90523 → name the compatible
  pairing π*; then correspondence Z, 4b.2 eval Ψ=Φ, 4b.4 divisor
  reconstruction, gate runner on the frozen instance, validator/replay.
- **Next action owner:** parent OpenCode session — bitangent solver rewrite
  + fbar control + self-test landed (commit `666a6b37aa`, pushed);
  candidate-7 MATCH verdict logged (commit `2c315be97d`); sweep of
  9/11/12/13 COMPLETE (19:10 PST, logs /tmp/opencode/cprime_cand<i>.log):
  9/11/12/13 all STOP (exhaustive pairing-solve, no H) ⇒ pi* = 7 UNIQUE.
  Finalizing now: PR #7731 body PATCH (lint-prose first), docs/ACTIVE.md
  line, full suite re-run with verdict recorded, commit + push. Then T4
  Weil-pairing gate (PORT decision recorded in session log 19:12 entry).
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
- [x] Stage-1 numerator space `canonical_embedding.rs::holomorphic_numerators`
  (NO LONGER an OPEN stub; implemented 2026-12-17, commits `56f8f4b8de`,
  `b1de2e15f6`, `2280f08e37`): the holomorphic-differential conditions
  P·dt/F_Z = 0 at the singular collision roots of M(t) = gcd(N,
  Res_Z(G, G_t)), imposed per k-irreducible component of rad(M) over
  k = F_47^7. The odd-squarefree condition system (one row per collision
  root) gave 63 rows / nullity 6 for all six candidates (recon5 sweep);
  the multiplicity hypothesis H4 (three triple-root fibers per candidate,
  T-167 fiber classification) was CONFIRMED family-wide by
  `cprime_multiplicity_diag` (63 + 3 = 66 rows at rank 66, nullity 3 =
  the checkpoint) and the main path now imposes the multiplicity-correct
  conditions (vanish to full Z-multiplicity, modulus
  h = gcd(gcd(G, G_Z), G_t); `use_h = true`).
- [x] Constructive equivalence verdict (π* = candidate 7, UNIQUE): the
   bitangent-pairing solver decides G′ ≅ fbar over F_47^28 by extracting H
   with H^T w_j = σ_j·v_π(j) (7 stored Aronhold covectors → 28 enumerated
   bitangents, gauge σ₃ = 1) and verifying G′ = μ·fbar(H·) exactly.
   Candidate 5 ELIMINATED (real negative, exhaustive verified search,
   1,965,600 candidates, 276.9s). **Candidate 7 MATCHed all five stages**
   (run 18:09 PST, `/tmp/opencode/cprime_cand7.log`, 770.75s: H verified on
   all 7 W-covectors into |V| = 28, μ extracted + square-verified; stage 3
   frob_proportional ratio = μ^46; stage 4 descent SUCCEEDED at n = 28;
   stage 5 counts [41,2267,103469] and #Jac = 90523 = frozen) ⇒ C′(7) ~ X
    by Torelli, π* = [[0,3],[1,4],[2,5]]. The sweep's other five candidates
    (5/9/11/12/13) all STOPped (exhaustive pairing-solve, 1,965,600
    candidates each, no H; solves 276.9-336.1s) ⇒ π* = 7 is UNIQUE among
    {5,7,9,11,12,13}. The counter machinery itself is VALIDATED
   (verify-p47 PASS: count_quartic_fibre on x_terms() reproduces the frozen
   counts, #J(F_47)=90523 prime); the blocker was naming the pairing, now
   resolved. The superseded discriminators (stages 2-4 of the h-ansatz
   sweep, L=K bridge) are recorded as exhausted in the history below.
- [x] Candidate-set re-derivation (SUPERSEDED by the alpha fix
  `4bdbb2fafa`): the live F_47^7-rational candidate set is
  {5,7,9,11,12,13} with the corrected alpha [0,1,2,4]; the drift to
  {1,4,5,7,8,9,10,11,12,14} was an alpha-convention slip, not a
  construction change. The sweep runs on the frozen six.

## Next discriminating step

- **Action or proof obligation:** five-candidate constructive-equivalence
  sweep (launched 2026-12-17 17:56 PST, background shell
  sh_286dd75e20017f6Q4Z3OHy7gD1): `exp compute -- env CPRIME_INDEX=<i>
  <binary> canonical_embedding::tests::cprime_constructive_equivalence_recon
  --exact --ignored --nocapture` for i ∈ {7,9,11,12,13}, logs
  /tmp/opencode/cprime_cand<i>.log. Each run: stages 1-2 (66 rows rank 66,
  numerator dim 3, elimination kernel dim 1, image quartic deg 4), fbar
  A/A control (28 enumerated, 0 missing), G′ enumeration, then the
  bitangent-pairing solver. A MATCH continues to stage 3 (frob ratio ==
  μ^46), stage 4 (descent n ∈ {7,28}), stage 5 (frozen counts).
  Candidate 5's verdict is already in: STOP, real negative (1,965,600
  candidates exhausted in 276.9s, solver self-tested PASS on the A/A case).
- **Inputs and controls:** the verified solver chain — bt_roots powmod fix
  (control: fbar 28/28 recovered, 0 missing), membership-table pruning,
  full W→V verification + quartic relation inside the solver, A/A
  self-test `bt_pairing_solve_selftest_fbar` (PASS, 771,513 candidates,
  121.1s, verified non-identity automorphism). Controls: the descent must
  reproduce #X(F_47^k) on the x_terms() model before any C′ count is
  trusted; the frozen-count discriminator ([41,2267,103469], #J = 90523)
  decides π*.
- **Execution limits and stop condition:** sequential `exp compute` runs,
  ~14 min each (~70 min total); if a candidate stops before the count,
  record the exact stage and obstruction (do not invent a campaign).
 - **Outcomes and next actions:** candidate 7's MATCH landed 18:09 PST
   (π* named: [[0,3],[1,4],[2,5]], C′ ~ X by Torelli — see the checklist
   above); the sweep completed 19:10 PST with 9/11/12/13 all STOP ⇒ π* = 7
   is UNIQUE. Next: finalize (PR #7731 body PATCH, docs/ACTIVE.md, full
   suite, push), then correspondence
   Z, 4b.2 eval Ψ=Φ, 4b.4 divisor reconstruction, gate runner,
   validator/replay; the five STOPs also eliminate those candidates by
   exhaustive verified search over F_47^28 (recorded here as the open
   obligation for each), and the larger tower / Route A remain the fallback
   if the C′ count were ever to fail (it does not — candidate 7 passes).
 - **Recheck trigger:** closed for the sweep (all six verdicts in). Reopen
   only if an owner decision pivots to Route A / the L=K bridge.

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
- 2026-12-17 (alpha fix): the candidate-set drift was an alpha-convention
  slip — corrected alpha [0,1,2,4] in K restores the frozen candidate set
  {5,7,9,11,12,13} (commit `4bdbb2fafa`). The sweep runs on the frozen
  six; the re-derivation checklist item above is superseded.
- 2026-12-17 (stage-1 numerator space implemented; recon5 STOP):
  `holomorphic_numerators` landed (commits `56f8f4b8de`, `9fc43545f3`)
  with the condition system over rad(M) components; splitter fix +
  hardening (`ce5fcdce58`, `726d3a9c8b`, `b1de2e15f6`: equal_degree_split
  into degree-exactly-j components; DDF on rad(M) = M/gcd(M, M') after
  H3 confirmed M = A²·B⁴, deg A = 42, deg B = 12, no multiplicity-1 part,
  `cprime_m_squarefree_diagnostic` PASS). The six-candidate sweep recon5
  (durable cprime-six-recon5, 486.13s, log /tmp/opencode/cprime_six_recon5.log)
  STOPped ALL SIX at numerator dim 6: every candidate rad(M) deg 54,
  exactly 63 condition rows, nullspace dim 6 over the 69-column space,
  zero splitter failures; π* NOT named. Uniformity identity: rows =
  Σ_c e_c·deg_c with e = deg_Z(odd-squarefree modulus), Σ_c deg_c = 54
  always, so 63 rows ⟺ Σ_c (e_c−1)·deg_c = 9 — rearrangement-invariant.
  Checkpoint is rank 66 (nullity 3): exactly 3 rows missing.
- 2026-12-17 (H4 CONFIRMED; main path flipped): the multiplicity
  hypothesis — the odd-squarefree modulus drops one Z-derivative
  condition per collision root of Z-multiplicity > 1, and each candidate
  carries exactly 3 triple-root fibers (T-167 fiber classification) —
  was CONFIRMED family-wide by `cprime_multiplicity_diag` (commit
  `2280f08e37`; log /tmp/opencode/cprime_multiplicity_diag.log, 487.12s):
  all six candidates rows_odd 63 → rows_h 66, rank_odd 63, rank_h 66,
  nullity_h 3; per candidate exactly three deg-1 components with e_odd 1
  vs e_h 2. Frozen rule (session log 2026-12-17 15:10Z) fired: main path
  now uses the multiplicity-correct h-modulus (`use_h = true`); suite
  re-green before the flip (97/0/57). Six-candidate sweep relaunch with
  the rebuilt binary pending; stages 2-4 run for the first time.
  Unresolved pending the sweep verdict / π*.
- 2026-12-17 (recon6 stage-2 VOID; reduction index bug fixed): the
  relaunched sweep cprime-six-recon6 reached stage 2 for the first time
  (candidate 5 passed the dim-3 checkpoint: 66 rows, nullspace dim 3,
  ~24 min of stage-2 elimination) and STOPped at "elimination kernel
  dim = 0" — theory predicts ≥ 5 (the 15 monomials P_0^aP_1^bP_2^c live
  in h⁰(4K), dim 10). Root cause: `reduce_mod_true_quartic` wrote the
  q-term of Z^d ≡ −pZ^{d−2} − qZ^{d−3} − rZ^{d−4} at index d−1 instead
  of d−3 (invisible at d = 4, wrong for every d ≥ 5; every monomial
  product reaches Z-degree ≥ 5, so all six candidates share the defect).
  The function was added in `a7faa03675` and never executed before
  recon6. Fix + regression test `reduce_mod_true_quartic_d5_plus`
  (exact remainders for Z⁵ and Z⁶ over the real Tower + divisibility
  certificate Z⁶ − rem = (Z²−2)·G), commit `8ab7c20a87`; suite GREEN
  98/0/57. All recon6 stage-2+ verdicts are VOID (stage-1 results
  stand). Sweep relaunched as durable cprime-six-recon7 on the fixed
  binary (log /tmp/opencode/cprime_six_recon7.log); π* verdict owed
  from it.
- 2026-12-17 (recon7 stage-3 obstruction; identity ansatz 0-for-4):
  with the fixed binary, candidates 5, 7, 9 and 11 all passed stages 1-2
  (66 rows rank 66, nullity 3; numerator dim 3; elimination kernel dim 1;
  image quartic degree 4) and STOPped at stage 3 with the same
  obstruction — `STOP G'^47 not proportional to G' with h = identity`
  (kernel dim 1 each, so no kernel-basis recombination room). The
  identity ansatz for the Frobenius matrix h is now 0-for-4; candidates
  12, 13 still running. If they also STOP, the obstruction is recorded
  as identity-ansatz family-wide and the next diagnostic is the
  Frobenius-matrix search: `frob_proportional` / `descend_pub` already
  accept a general h: Mat3, so only an h search is needed (exploiting
  the Hilbert-90 cocycle Hs[i+1] = h⁻¹·frob(Hs[i]), N = Hs[n] = c·I);
  no invariant machinery exists in the crate yet. π* NOT named.
- 2026-12-17 (recon7 COMPLETE; identity ansatz 0-for-6, obstruction
  family-wide): the six-candidate sweep finished (durable job
  cprime-six-recon7, test `cprime_count_all_six_recon` ok in 2601.41s).
  Candidates 12 and 13 joined 5, 7, 9, 11 at the same obstruction —
  every candidate STOPs at stage 3 with
  `STOP G'^47 not proportional to G' with h = identity`. All six pass
  stages 1-2 identically (numerator dim 3, 66 rows nullity 3,
  elimination kernel dim 1, image quartic degree 4), so stage 3 is the
  single failing stage family-wide. The identity-ansatz obstruction is
  recorded as family-wide: no candidate pairing admits h = identity in
  the descent contract, so the missing object is the transition matrix
  h itself. Next diagnostic (per the 16:38/16:42 session-log design):
  (1) test sigma-stability of the 3-dim numerator space — compute
  sigma(P_i) (coefficient-wise 47th power on the tower), solve
  sigma(P_i) = sum_j h_ij P_j for the transition matrix h over the
  tower, check `frob_proportional` with that h; (2) if unstable, solve
  the 15 proportionality equations directly; (3) monomial-subgroup
  search as last resort. Verification chain is self-contained: stage-3
  proportionality -> stage-4 Hilbert-90 cocycle descent -> stage-5
  frozen counts [41, 2267, 103469] + #Jac 90523 (already wired in
  `run_count_pipeline`); X_TERMS (verify_p47.py L43-49) gives an
  optional stronger projective-equivalence oracle for the finalist.
  π* NOT named.
- 2026-12-17 (sigma-stability carrier refuted for candidate 5; mod-ideal
  refinement vacuous; sweep launch bug; pivot to permutation h-search):
  the sigma-stability probe `cprime_sigma_stability_recon` (strict
  polynomial identity sigma(P_i) = sum_j h_ij P_j over the tower) FAILED
  for candidate 5 (76.76s; stage 1 numerator dim 3, then sigma(P0) outside
  the tower span). The mod-ideal refinement was proved VACUOUS before
  implementation: the numerators have Z-degree <= 2 (P = f^6 b0 + Z f^12
  b1 + Z^2 f^18 b2) and the trigonal quartic G = Z^4 + pZ^2 + qZ + r is
  monic in Z of degree 4, so every nonzero multiple of G has Z-degree
  >= 4 — congruence mod I IS equality for these polynomials, and the
  strict test was already the correct mod-ideal test. The six-candidate
  sigma-stability sweep also had a launch bug: `exp compute` DROPS
  environment variables (verified directly), so all six runs re-ran
  candidate 5 — the corrected ledger is candidate 5 FAILS, candidates
  7/9/11/12/13 UNKNOWN (the recon7 identity-ansatz 0-for-6 stands, its
  test loops internally). Pivot: direct structural h-search on g_poly,
  cheapest family first — permutation matrices h[s][pi(s)] = 1 have ZERO
  unknowns to solve (6 frob_proportional checks); test
  `cprime_h_perm_search_recon` written, built, candidate 5 running
  (/tmp/opencode/h_perm_c5.log). If 0-for-6: diagonal monomial solve
  (fractional roots; 47^28-1 exceeds u64, big-exponent square-and-
  multiply needed), then Track B (Frobenius-orbit label action on the
  six canonical points, the theta-path pattern). Future sweeps must
  launch as `exp compute -- env CPRIME_INDEX=<i> <binary> ...`. π* NOT
  named.
- 2026-12-17 (permutation h-search verdict: candidate 5 is 0-for-6;
  permutation family dead; next is diagonal monomial solve, then
  Track B): `cprime_h_perm_search_recon` ran for candidate 5
  (log /tmp/opencode/h_perm_c5.log, 439.94s, exit 0). Stages 1-2 PASSED
  (numerator dim 3, elimination kernel dim 1, image quartic degree 4) —
  identical to the six-candidate pattern. Stage 3: all six permutations
  of S_3 tested via `frob_proportional` (the check is a single
  proportionality test per candidate h, INDEPENDENT of the descent n),
  and ALL SIX report "not proportional". Final verdict line: "candidate
  5: STOP permutation h 0-for-6; next: diagonal monomial solve, then
  Track B (Frobenius-orbit label action)". Consequence: the permutation
  h family is dead for candidate 5 — the earlier cocycle-closure
  prediction (only transpositions close at n=28) is moot since none even
  passes stage-3 proportionality. Test wiring verified correct end-to-end
  (stage 1/2 mirror `run_count_pipeline`; h[s][j]=1 iff j=perm[s] encodes
  X_s |-> Y_{perm[s]}; all 6 permutations cover S_3 exhaustively).
  Existence of h is still guaranteed by descent theory; what is missing
  is the explicit transition matrix, and the permutation ansatz (0
  unknowns) was too rigid. Next per the settled pivot: (b) diagonal
  monomial solve — unequal monomial diagonals with fractional powers
  (47^28 - 1 exceeds u64, so big-exponent square-and-multiply is
  required); then (c) Track B — the Frobenius-orbit label action on the
  six canonical points (`frobenius_label_action`, theta.rs L464;
  stable-Aronhold-set pattern model.rs build_x L712-825), plus the
  sigma(I)=I diagnostic on trig.equation coefficients. π* NOT named.
- 2026-12-17 (diagonal monomial h-search design FINALIZED, pre-code):
  conventions verified from source (`frob_proportional` =
  proportional(f, subst(frob_poly(f), h)); `frob_poly` = coefficient^47;
  `subst` row s = linear form; `descend` cocycle Hs[i+1] =
  hinv·frob(Hs[i]), N = Hs[n] = c·I with c ∈ F_p, mu-cascade
  Norm(mu)=c, R-candidates until Pm invertible; `Field` has no `div`).
  Design: condition c_e = c·c_e^47·λ^e per monomial; total degree 4
  makes the solution set closed under λ ↦ μλ, so λ₀ = 1 WLOG (singular
  h dies at stage-4 inv3 anyway); the (b,c) projection is injective on
  total-degree-4 monomials (a = 4−b−c), so differences live in Z²;
  pivot + ratio equations λ₁^(Δb) λ₂^(Δc) = R_e; a unimodular pair
  (|det| = 1) of difference vectors gives λ₁, λ₂ by integer Cramer —
  the UNIQUE solution consistent with those relations, so full
  verification is decisive; exponents are tiny (≤ 8) so `tower.pow`
  suffices and NO discrete log / root extraction / big-exponent
  machinery is needed (the 47^28−1 limb helpers were only for a dlog
  fallback, which is rejected: F_{47^28}* factorization unknown).
  Improper difference lattice (no unimodular pair) ⇒ print lattice
  diagnostics (gcd of 2×2 minors = index) and fall through to Track B
  rather than grow an HNF+kernel-enumeration solve. Known-answer
  self-tests planned: support {(4,0,0),(2,1,1),(1,1,2)} (differences
  (1,1),(1,2), det +1) must return Some and agree with
  `frob_proportional`; a fourth inconsistent monomial must return
  None. π* NOT named.
**Implementation record (2026-12-17 09:45 PST, T-706).**
`diagonal_h_from_quartic` landed in canonical_embedding.rs per the design
above, with the Cramer formula in ROW form (difference vectors are rows of
A; A^-1 = (1/D)[[dc2,-dc1],[-db2,db1]], so l1 = R1^(dc2/D)R2^(-dc1/D),
l2 = R1^(-db2/D)R2^(db1/D); an earlier transposed variant was wrong).
Self-test fixture as implemented: support {(4,0,0),(2,1,1),(1,1,2)}, pivot
(1,1,2) (BTreeMap-min), differences (0,-1) and (-1,-2), det -1 — NOT the
(1,1),(1,2), det +1 draft above; the independent derivation is l2 = r1^-1,
l1 = r1^2/r2 with r1 = u(2,1,1)/u0, r2 = u(4,0,0)/u0. PASSED: positive case
recovered h exactly (all relations verified, frob_proportional accepts),
negative case (3,1,0) with c=5 rejected (fixture inconsistency r3 != l2^-2
asserted first, then solver None + frob_proportional None). Recon test
`cprime_h_diagonal_search_recon` (#[ignore], CPRIME_INDEX env) mirrors the
perm-search stages 1-2, then solver -> frob_proportional gate -> descend_pub
n in [7,28] -> frozen counts [41,2267,103469] / #Jac 90523. Full suite
101 passed / 0 failed / 60 ignored. π* NOT named yet; candidate-5 probe
next.
**Verdicts + next route (2026-12-17 09:58 PST, T-706).**
Diagonal h-search candidate 5: STOP stage 3 (existence NEGATIVE, not a
search miss) — stages 1-2 reproduced the expected pattern (numerator dim 3,
elimination kernel dim 1, image quartic degree 4, resultant 54.6s, M deg
132 / rad(M) deg 54, 7 DDF factors, 66 rows nullspace dim 3), but the image
quartic has the FULL degree-4 support (all 15 monomials), so the (beta,gamma)
difference lattice is unimodular and lambda_1,lambda_2 are uniquely pinned
by the pivot pair; exact verification failed at monomial (0,2,2)
(difference (2,-2)). With l0=1 WLOG (mu-scaling symmetry) and a unique
solution, NO diagonal monomial h descends candidate 5's image quartic.
h-search ansatz ledger: identity 0-for-6 family-wide (recon7); permutation
0-for-6 candidate 5 (family dead); diagonal 0-for-1 candidate 5
(existence negative). Do not rerun any of these unchanged.

Track B diagnostics `cprime_trackb_diagnostics_recon` (#[ignore],
CPRIME_INDEX env) implemented and swept family-wide (~8.2s/candidate):
the profile is IDENTICAL for all six candidates — (A) sigma(I)=I FAILS
(eq4 Frobenius ratios disagree, A != 1: no tower constant A with
sigma(Q)=A*Q; generator-independent since a different generator c*Q would
need A' = A*sigma(c)/c); (B1) label action on the 36 even characteristics
has cycle structure [1,7,7,7,7,7] (order 7, one fixed char), unique stable
Aronhold set, induced pi a single 7-cycle; (B2) Frobenius u -> u^47 sends
ALL SIX canonical u-coordinates OUTSIDE the six-point set, 0/6 F_47-fixed.
Suite green post-addition: 101 passed / 0 failed / 61 ignored.

Interpretation: the obstruction is family-wide, a property of the
coordinates/construction, not of any pairing. sigma(I)!=I does not decide
non-descendability by itself (h is a coordinate change on the plane-quartic
coordinates; the trigonal ideal can be non-sigma-stable while a semilinear
h still descends G'). The ansatz failures are consistent with "h exists but
is a general PGL_3 element". DECISION: stop searching h ansatz families;
the decisive experiment is the constructive route — decide projective
equivalence of G' and the theta-built X (f-bar, F_47-rational, count-
verified) and extract h = phi^{-1} up to scalar (G'^47 = f-bar^47 forces
the descent datum). First step: D1 coefficient-profile diagnostic — for
G''s 15 coefficients over F_47^28 test F_47-rationality, F_47^7-
rationality (c^(47^7) = c), and the ratio pattern c^47/c, to see whether
G' lives in a smaller subfield and the search space shrinks accordingly.
pi* NOT named.

**D1 verdict (2026-12-17 10:15 PST run, 14:4x PST record, T-706).**
`cprime_d1_coefficient_profile_recon` (#[ignore], CPRIME_INDEX env) ran on
candidate 5 (443.56s, /tmp/opencode/d1_c5.log): image quartic G' has 15
nonzero coefficients; ALL 15 are F_47^7-rational (c^(47^7) = c), but only
1/15 is F_47-rational (the Z^4 monomial), and the per-coefficient Frobenius
ratios disagree. Verdict: G' does not live in F_47; the F_47^7 subfield is
the correct coefficient field. h-search space shrinks from
PGL_3(F_47^28) (27^2 = 729 real unknowns) to F_47^7-linear maps
(~10 unknowns in F_47^7), consistent with Track B's order-7 label action.
Next: constructive equivalence solve — decide G' = mu * fbar o phi over
F_47^28 with phi F_47^7-linear, extract h = phi^-1 from the descent datum.
Suite green post-D1: 101 passed / 0 failed / 62 ignored. pi* NOT named.
- 2026-12-17 (constructive equivalence route; solver fixed 3x, control
  PASS; candidate 5 eliminated; five-candidate sweep launched): the
  h-ansatz era ended at the 09:58 PST decision; the bitangent-pairing
  solver (design recorded in the 17:19 PST session-log entry) was
  implemented in canonical_embedding.rs. Three pipeline bugs found and
  fixed, each verified on the fbar A/A control: (1) bt_restrict
  coefficient-baking (c^5 weighting), commit 7105010a8d; (2) bt_biv_strip_y
  before cols/upoly_resultant (true y-degs 6/4, resultant deg 84); (3)
  bt_roots hand-rolled square-and-multiply seeded the accumulator at x
  instead of 1 (computed x^(q+2^192), missed every F_q root) — replaced
  with the shared powmod_poly_limbs. The "7 == 7" control assertion was
  also wrong: a smooth plane quartic has 28 bitangents over the splitting
  field (all 28 F_47^28-rational here); built.bitangents is a
  Frobenius-stable Aronhold subset of 7. Control contract changed to
  missing == 0 && total == 28. bt_pairing_solve rewritten for the subset
  case |V| >= |W| (first independent W-triple frame, ordered V-triple x
  extra x image-candidate search, HashSet membership pruning, full W→V
  verification + quartic relation, gauge sigma_3 = 1); bt_pairing_triples
  (64-triple cap) deleted. Commit 666a6b37aa (pushed). VERDICTS: fbar
  control PASS (28 enumerated, 0 missing, /tmp/opencode/bt_fbar_control4.log,
  24.6s); candidate 5 probe STOP — stages 1-2 green, A/A control green,
  G′ enumerated 28, 1,965,600 pairing candidates exhausted in 276.9s with
  no H (/tmp/opencode/cprime_constructive2.log, 820.1s); solver A/A
  self-test bt_pairing_solve_selftest_fbar PASS (recovers a verified
  NON-identity automorphism pairing, mu != 1, 771,513 candidates, 121.1s,
  /tmp/opencode/bt_selftest.log) ⇒ candidate 5's STOP is a REAL negative:
  G′(5) ≇ fbar over F_47^28. Five-candidate sweep {7,9,11,12,13} launched
  17:56 PST (background shell sh_286dd75e20017f6Q4Z3OHy7gD1, logs
  /tmp/opencode/cprime_cand<i>.log). pi* NOT named; verdict owed from the
  sweep.

- 2026-12-17 (SWEEP COMPLETE; π* = candidate 7 UNIQUE): the five-candidate
  constructive-equivalence sweep finished 19:10 PST (driver PID 725660, all
  exit 0). Verdicts of record, read from the logs: candidate 7 MATCH (all
  five stages, 770.75s); candidates 9/11/12/13 all STOP (stages 1-2 green,
  pairing solve exhausted 1,965,600 candidates with no H — solves 336.1s /
  — / 301.5s / 294.5s, logs /tmp/opencode/cprime_cand{9,11,12,13}.log).
  Combined with candidate 5's earlier STOP, exactly one of the six
  candidates {5,7,9,11,12,13} MATCHes ⇒ π* = candidate 7 ([[0,3],[1,4],
  [2,5]]) is UNIQUE; no second MATCH, so no further discriminator is
  needed. The obstruction for the five STOPs is named: G′(π) is not
  projectively equivalent to fbar over F_47^28 under an exhaustive verified
  search. Downstream now unblocked: correspondence Z, 4b.2 eval Ψ=Φ, 4b.4
  divisor reconstruction, gate runner, validator/replay. T4 Weil-pairing
  gate proceeds in parallel on the J(C)-side machinery (pi*-independent);
  port-vs-reinvent decision = PORT (hec_weil13 pairing recipe + g6 Cantor
  arithmetic re-based onto ff.rs El4), recorded in the 19:12 session-log
  entry.
