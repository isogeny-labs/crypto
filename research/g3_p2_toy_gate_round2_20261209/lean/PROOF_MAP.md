# Bigonal Lean proof map

Toolchain `leanprover/lean4:v4.35.0`; Mathlib `cfc55fc58714a59dc06e6e79edc6d1d95140d3c2`, matching the crypto-lean checkout at `d3eb3b2a661637f7ee708cb247935cafb0fb10e6` used for the local dependency cache.

| Mathematical statement | Lean declaration | Exact scope / verification |
| --- | --- | --- |
| If `v_i^2 = delta_i`, then `(v_1*v_2)^2 = delta_1*delta_2`. | `G3P2Round2.Bigonal.section_product_sq` | Generic `CommRing`; PASS: `lake build Bigonal` and repository proof gate (9 theorems, 0 trusted); standard axioms only [pcc:unverified]. |
| If `v_i^2 = delta_i`, then `(v_1+v_2)^2 = delta_1+delta_2+2*v_1*v_2`. | `G3P2Round2.Bigonal.section_sum_sq` | Generic `CommRing`; PASS: `lake build Bigonal` and repository proof gate (9 theorems, 0 trusted); standard axioms only [pcc:unverified]. |
| Complementary selection fixes the product, negates the sum, and is involutive. | `complement_product`, `complement_sum`, `complement_complement` | Generic `CommRing` on `R × R`; PASS: `lake build Bigonal` and repository proof gate (9 theorems, 0 trusted); standard axioms only [pcc:unverified]. |
| If `z^2=N`, `(S+2z)(S-2z)=S^2-4N`. | `section_factors_product` | Generic `CommRing`; PASS: `lake build Bigonal` and repository proof gate (9 theorems, 0 trusted); standard axioms only [pcc:unverified]. |
| Riemann–Hurwitz for a quartic double cover gives genus 1; six simple branch points over genus 1 give genus 4. | `genus_one_of_quartic_double_cover`, `genus_four_of_six_point_double_cover` | Proved only from the explicitly supplied integer Riemann–Hurwitz equations; PASS: `lake build Bigonal` and repository proof gate (9 theorems, 0 trusted); standard axioms only [pcc:unverified]. |

## Instance/inheritance table

The `lean-instance-gate` skill is not installed in this runtime, so the required structure check was performed manually. KB theorem search (`bigonal trace norm complementary section discriminant`) found no bigonal declaration; its trace/norm hits were `source-only` and are not used as proof dependencies.

| Object | Existing structure applied | Missing bridge |
| --- | --- | --- |
| Section coordinates | `CommRing R`, with `ring` and rewriting | None for the stated algebraic identities. |
| Complementary selection | Function `R × R → R × R` | None for the stated involution identities. |
| Genus consequences | Linear integer arithmetic over `ℤ`, with `omega` | The Riemann–Hurwitz equations are hypotheses. |

The full geometric theorem is **not formalized**. Missing definitions are smooth projective curves and normalizations over the finite-field tower, function-field double covers, ramification divisors and their orders, and the Riemann–Hurwitz theorem for these covers. Consequently the Lean file does not assert that the Rust polynomials define smooth curves or that their computed branch points satisfy the geometric hypotheses; those remain native exact checks. No `sorry`, custom axiom, `native_decide`, or kernel bypass is used.

## Receipt

- `lake build Bigonal`: PASS; `#print axioms` reports only `propext` and `Quot.sound` [pcc:unverified]. Log: `../evidence/routeb_bigonal_lean.log`.
- `tools/lean/proof-gate.sh research/g3_p2_toy_gate_round2_20261209/lean`: **PASS, 9 theorems, 0 trusted** [pcc:unverified]. Log: `../evidence/routeb_bigonal_lean_gate.log`.
- `lean4checker --fresh`: not run because `lean4checker` is not installed in this runtime. This is an unavailable optional check, not a claimed verification.

## Route B bridge / pairing dictionary (`pairing_dictionary.rs`) — formalization status

The 2026-12-14/15 increments — the K/<alpha> pairing→L0 dictionary, the
Donagi–Livne §6 bridge reduction (`nu~* ∘ pi* ∘ nu_* = nu pi*` base change plus
`ker(nu~*|Prym(T~/T)[2]) = <alpha>`, whence `L(pi) = pi^* nu_*(L0(pi)) + <alpha>`),
and the compatible-pairing selection criterion (`L(pi) = K`, then `C' ~ X` by
Torelli) — are **not formalized**. They are native exact checks in Rust
(`pairing_dictionary.rs`, exercised by `dictionary_shape_diagnostic`,
`lagrangian_l0_all_pairings_diagnostic`, and `bridge_data_extraction_diagnostic`):
[pcc:unverified].

The blocker is missing geometric machinery in the Lean environment, which so far
holds only the `CommRing` algebra and integer arithmetic of `Bigonal.lean`.
Concretely missing for a formalization are: smooth projective curves and their
Jacobians over the finite-field tower; the Prym variety `Prym(T~/T)`; the
2-torsion `Jac(C)[2] ≅ (Z/2)^6` with its Weil pairing `(-1)^{|A cap B|}` on the
even-subset model; the pullback/pushforward homomorphisms on divisor classes
(`nu~*`, `pi*`, `nu_*`, `nu pi*`); the normalization isogeny `nu*` with kernel
`<L(b_1)-L(b_2)> = <alpha>`; and the symplectic structure on 2-torsion. The one
feasible piece — the F2 combinatorics of the even-subset 2-torsion model — is
textbook content, which the anti-gate-inflation rule keeps as a native check
rather than a standalone Lean file. No `sorry`, custom axiom, `native_decide`,
or kernel bypass is used; the finite-instance facts remain native exact checks.

## Genus-puzzle resolution (T-167, 2026-12-15/16) — formalization status

> **Supersession note (2026-12-16):** the conclusion below that the committed model is "not C′" was superseded by the section-space resolution (session log 2026-12-16T21:30Z): C′ = {Q=0}, and the "60 branch values / genus >= 27" measurement was an overcount — the true branch structure is 9 values with sum(e-1) = 12 (6x1 + 3x2), genus 3 (native measurement `592c6f4a01`, `evidence/routeb_cprime_branch_structure_p47.log`). The GenusPuzzle.lean theorems below remain valid numerical Riemann–Hurwitz corollaries; what was superseded is their application to the committed quartic.

The genus-puzzle increment — the committed `(t,Z)` model `G_orig` is
irreducible over F_{47^7}(t) with 60 distinct branch values, so tame
Riemann–Hurwitz forces geometric genus >= 27 and the model is NOT the DL §6
genus-3 C' — has two feasible Lean pieces, formalized in `GenusPuzzle.lean`:

| Mathematical statement | Lean declaration | Exact scope / verification |
| --- | --- | --- |
| A degree-4 cover of P^1 with at least 60 ramified branch values has geometric genus at least 27. | `G3P2Round2.GenusPuzzle.genus_ge_27_of_degree_four_cover_with_sixty_branch_values` | Numerical Riemann–Hurwitz corollary only: the cover equation `2*g - 2 = 4*(2*0 - 2) + ram` and `60 <= ram` are explicit hypotheses, as in `Bigonal`. PASS: `lake build GenusPuzzle`; axioms `propext`, `Quot.sound` only [pcc:unverified]. |
| A polynomial over `K[t]`, monic in `Z`, with one irreducible fibre (at `t0`) is irreducible in `K[t][Z]`. | `G3P2Round2.GenusPuzzle.irreducible_of_monic_of_one_irreducible_fibre` (with `specHom`: the evaluation-at-`t0` fibre specialisation `K[t] -> K`) | Instantiates Mathlib's `Monic.irreducible_of_irreducible_map` at `R = Polynomial K`, `S = K`, `φ = specHom t0` — applied as stated, no re-derivation. PASS: `lake build GenusPuzzle` and repository proof gate (16 theorems, 0 trusted); axioms `propext`, `Quot.sound` only [pcc:unverified]. |
| The DL §6 genus the construction must realize: a degree-3 map to P^1 ramified over exactly 6 simple branch points has genus-1 source (g'nu' : nu T' -> P^1, DL §6 "2 - 2g(nu T') = 0 = 3(2 - 2g(P^1)) - n"). | `G3P2Round2.GenusPuzzle.genus_one_of_degree_three_cover_with_six_simple_branch_points` | Numerical Riemann–Hurwitz corollary only: the cover equation `2*g - 2 = 3*(2*0 - 2) + ram` and `ram = 6` are explicit hypotheses, as in `Bigonal`. This is the genus of nu T' in the correct construction; the committed (t,Z) auxiliary model instead has genus >= 27 (the row above), which is why it is not the C' input. PASS: `lake build GenusPuzzle` and repository proof gate (17 theorems, 0 trusted); axioms `propext`, `Quot.sound` only [pcc:unverified]. |
| The genus that the DL §6 curve C' = {Q=0} realizes: the section-invariant quartic {Q=0} -> P^1(t) is a degree-4 cover with tame ramification sum_P (e_P - 1) = 12 = 6*1 + 3*2 (native measurement 592c6f4a01, evidence/routeb_cprime_branch_structure_p47.log), so Riemann–Hurwitz 2g-2 = 4*(2*0-2) + ram with ram = 12 gives g = 3. | `G3P2Round2.GenusPuzzle.genus_three_of_degree_four_cover_with_twelve_ramification` | Numerical Riemann–Hurwitz corollary only: the cover equation `2*g - 2 = 4*(2*0 - 2) + ram` and `ram = 12` are explicit hypotheses, as in `Bigonal`. The branch-value count (9) and the ramification value (12) are native exact checks; the ramification-divisor machinery that would derive them from the cover geometry remains open. PASS: `lake build GenusPuzzle` and repository proof gate (24 theorems, 0 trusted); axioms `propext`, `Quot.sound` only [pcc:unverified]. |

lean-instance-gate: the skill is not installed in this runtime (as for
`Bigonal`); the genus corollary is an instance of integer linear arithmetic
over `ℤ` discharged by `omega` (the structure the existing Bigonal genus
corollaries use), and the irreducibility lemma applies the existing Mathlib
theorem as stated — the instance-gate rule in its strongest form — with the
manual structure check recorded here in its place.

Receipt: `lake build GenusPuzzle` PASS under toolchain
`leanprover/lean4:v4.35.0` with Mathlib `cfc55fc58714a59dc06e6e79edc6d1d95140d3c2`;
`#print axioms` reports `propext` and `Quot.sound` only for all three theorems;
`tools/lean/proof-gate.sh research/g3_p2_toy_gate_round2_20261209/lean` PASS,
17 theorems, 0 trusted (the gate discovers sources via `git ls-files`, so the
module must be tracked for the count to include it) [pcc:unverified].

Not formalized (native exact checks / open, [pcc:unverified]): the
finite-instance computations — the type-(4) fibre and the 60-factor radical
(`fp7.rs` staged Frobenius gcds, `pairing_dictionary.rs::fiber_ramification_recon`).
The transfer from irreducibility in `K[t][Z]` to the rational-function field
`K(t)[Z]` is Gauss's lemma (monic => primitive); no Mathlib interface for
that transfer was located (searched `fractionRing`/`Primitive` in
`Algebra/Polynomial`), so it is recorded as open. The
discriminant/ramification-divisor machinery for the covers themselves
remains open (the same geometric gap as `Bigonal`). No `sorry`, custom
axiom, `native_decide`, or kernel bypass is used.

Deferred Lean target (flagged by the canonical-model audit, commit
`3cb5422462`, 2026-12-16): "the DL genus-4 nodal T' (geometric genus 1 via
3 nodes) has canonical image of type (3,3) on its canonical quadric, and the
ruling projection is degree 3" — needs the geometric interface above (smooth
curves, canonical maps, quadrics, ruling projections), so it is deferred,
not dropped. The audit's conjugate-artifact / eliminant facts are executable
attestations (`canonical_model_audit_recon`), not Lean targets; the genus-1
consequence of the corrected degree-3 g'nu' is already formalized above
(`genus_one_of_degree_three_cover_with_six_simple_branch_points`).

## C' section-invariant quartic + section-space resolution (T-167, 2026-12-16) — formalization status

The C' equation confirmed by `262a205edb` (`cprime_section_invariant_recon`:
the committed quartic IS the section-invariant quartic of the section
discriminants D_i on every split fibre, all 6 candidates) has its algebraic
core formalized in `CprimeQuartic.lean`. The section-space resolution
(session log 2026-12-16T21:30Z: X~ is the abstract 8-sheeted etale section
cover, NOT a subvariety of (nu T~')^3, so the fibre-point coordinates u_i
are not global functions; the slot-symmetric functions sY = Sum Y_i,
Z = e_2(Y), m = Prod Y_i with sY^2 = sigma_1 + 2Z, m^2 = sigma_3,
sY*m = (Z^2 - sigma_2)/2 give F(X~) = k(t)(sY, Z, m), and complementation
iota (sY -> -sY, Z -> Z, m -> -m) fixes Z, so F(C') = F(X~)^iota = k(t)(Z)
and [F(C'):k(t)] = 4 = deg f'; hence C' = {Q=0} birationally) is formalized
by the lift relations and the discriminant identity:

| Mathematical statement | Lean declaration | Exact scope / verification |
| --- | --- | --- |
| For lifts `v_i^2 = delta_i`, the product of `(Z - e_2)` over the four even-sign section classes `secA..secD` equals `Z^4 - 2*sigma_2*Z^2 - 8*sigma_3*Z + (sigma_2^2 - 4*sigma_1*sigma_3)` with `sigma_i = e_i(delta)`. | `G3P2Round2.CprimeQuartic.cprime_quartic_section_invariant` (auxiliary: `secA_add_secB`, `secC_add_secD`, `secA_mul_secB`, `secC_mul_secD`) | Generic `CommRing` — a pure ring identity, no geometry. PASS: `lake build CprimeQuartic` and repository proof gate; axioms `propext`, `Quot.sound` only [pcc:unverified]. |
| For lifts `Y_i` with `Y_i^2 = delta_i`, the slot-symmetric functions `sY = Y_1+Y_2+Y_3`, `Z = e_2(Y)`, `m = Y_1Y_2Y_3` satisfy `sY^2 = sigma_1 + 2Z`, `m^2 = sigma_3`, and `2*(sY*m) = Z^2 - sigma_2` (the relations making `F(X~) = k(t)(sY,Z,m)` a degree-8 extension with `iota : sY -> -sY, Z -> Z, m -> -m`, hence `F(C') = k(t)(Z)`). | `G3P2Round2.CprimeQuartic.section_space_lift_relations` | Generic `CommRing` — pure ring identities under the `Y_i^2 = delta_i` hypotheses; the algebraic core of the section-space resolution. PASS: repository proof gate; axioms `propext`, `Quot.sound` only [pcc:unverified]. |
| The discriminant of the C' section-invariant quartic (`p = -2*sigma_2`, `q = -8*sigma_3`, `r = sigma_2^2 - 4*sigma_1*sigma_3`) equals `2^12 * sigma_3^2 * ((delta_1-delta_2)(delta_1-delta_3)(delta_2-delta_3))^2` — pins the branch values of `{Q=0} -> P^1(t)` at the node images (`sigma_3 = 0`) and the coincidences `delta_i = delta_j`. | `G3P2Round2.CprimeQuartic.cprime_quartic_discriminant` (with `depressedDiscr`, `sig1`, `sig2`, `sig3`) | Generic `CommRing` — `simp only` unfold + `ring`; verified numerically on 6 integer triples incl. 2 degenerate. PASS: repository proof gate; axioms `propext`, `Quot.sound` only [pcc:unverified]. |

lean-instance-gate: the skill is not installed in this runtime (as for
`Bigonal`/`GenusPuzzle`); the proofs are `ring` normalization plus rewriting
with the `Y_i^2 = delta_i` hypotheses — the same `CommRing` structure the
existing Bigonal identities use — so the manual structure check applies
unchanged.

Receipt: `lake build CprimeQuartic` PASS under toolchain
`leanprover/lean4:v4.35.0` with Mathlib `cfc55fc58714a59dc06e6e79edc6d1d95140d3c2`;
`#print axioms` reports `propext` and `Quot.sound` only;
`tools/lean/proof-gate.sh research/g3_p2_toy_gate_round2_20261209/lean`
PASS, 0 trusted [pcc:unverified].

Not formalized (native checks / open, [pcc:unverified]):
- the field-theory conclusion `F(C') = F(X~)^iota = k(t)(Z)` from the lift
  relations (needs the function-field / Galois-descent interface: the
  degree-8 extension `k(t)(sY,Z,m) / k(t)`, the `iota`-action, and the
  invariant-field identification);
- which discriminants are the section discriminants over the DL g'nu' :
  nu T' -> P^1 fibres (native: `cprime_section_space_recon`, now
  `cprime_section_orbit_premise_recon`, confirms the orbit values ARE the
  4 distinct roots of Q on every split fibre, 15/15);
- the genus 3 + 12-ramification corollary for C' (native measurement
  `592c6f4a01` confirms 9 branch values, sum(e-1) = 12 = 6x1 + 3x2, genus
  3; the Lean ramification-divisor machinery above remains open).
- the π* naming via holomorphic-numerator reconstruction over k = F_47^7
  (native, T-706): the six-candidate sweep stopped at stage 1 for all six
  candidates (numerator dims 18, 27, 11, 19, 10, 14 vs the dim-3 checkpoint;
  log /tmp/opencode/cprime_six_recon2.log, committed 8c4c4a4309). Root cause
  identified at the gcd site `gcd(F, D'_t) in E_j[Z]` (canonical_embedding.rs):
  E_j = k[y]/(g_j) is a product ring (reducible pushed g_j), and zero
  divisors break `ej_inv`/`divmod_ej`; the DDF loop itself verified correct
  (standard distinct-degree; diagnostic test f44bc2b290). Fix: each pushed
  g_j is split into its k-irreducible components (`equal_degree_split`,
  unit-tested `equal_degree_split_over_k`) and the conditions evaluated per
  component over the field ring, with genuine-pole components skipped under
  site labels. The π* verdict awaits the sweep re-run (native exact checks;
  no Lean statement for the factorisation itself).
## Xside — X-side Frobenius dictionary over F_2 (lean/Xside.lean)

Namespace `G3P2Round2.Xside`. Source of the instance: `routeb_xside.rs`
(X-side dictionary, commit `97db1f805c`); G extracted 2026-12-18T16:57Z and
pinned entrywise by the native test
`routeb_xside::tests::frobenius_linear_entries_pinned` (PASS 2026-12-18).

lean-instance-gate: the skill is not installed in this runtime (as above);
the policy here is explicit PORT of named Mathlib theorems — no new
arithmetic laws invented. Inheritance table:

| Lean declaration | Mathlib theorem instantiated (PORT) |
| --- | --- |
| `phi7_mul_X_plus_one` | none (polynomial identity over `ZMod 2`; `simp only [Phi7]` + `ring` + `C_0`) |
| `phi7_eval_one` | none (`norm_num; decide`, kernel-checked) |
| `charpoly_phi7_imp_pow_seven` | `Matrix.aeval_self_charpoly`, `Polynomial.aeval_mul`, `Polynomial.aeval_add`, `Polynomial.aeval_X_pow`, `Polynomial.aeval_one`, `eq_sub_of_add_eq` |
| `det_one_sub_G_eq_one` | `Matrix.eval_charpoly`, `Matrix.scalar_apply`, `Matrix.diagonal_one` |
| `charpoly_phi7_imp_ker_trivial` | `Matrix.sub_mulVec`, `Matrix.one_mulVec`, `Matrix.mulVec_mulVec`, `Matrix.mulVec_zero`, `Matrix.adjugate_mul`, `one_smul`, `sub_eq_zero` |
| `G_pinned_pow_seven`, `G_pinned_ne_one`, `G_pinned_ker_trivial` | kernel-checked `decide` only (matrix power, matrix disequality, 64-vector kernel exhaustiveness) |
| `orderOf_G_pinned` | `orderOf_dvd_of_pow_eq_one`, `Nat.dvd_prime`, `orderOf_eq_one_iff`, `Nat.Prime 7` by `decide` |
| `newton_p1/p2/p3`, `newton_e2/e3`, `L_coeff_a4/a5/a6`, `L_eval_one` | `norm_num` only (integer identities mirroring `lpoly_from_counts`, routeb_xside.rs:184-203) |
| `conditional_frobenius_pow_seven` | instantiation of `charpoly_phi7_imp_pow_seven` |

| Mathematical statement | Lean declaration | Exact scope / verification |
| --- | --- | --- |
| `(X+1) * Phi_7 = X^7 + 1` over `Polynomial (ZMod 2)` (Phi_7 = X^6+...+X+1). | `G3P2Round2.Xside.phi7_mul_X_plus_one` | Concrete identity over `ZMod 2`; PASS: `lake build Xside`; standard axioms only [pcc:unverified]. |
| `Phi_7.eval (1 : ZMod 2) = 1`. | `G3P2Round2.Xside.phi7_eval_one` | `norm_num; decide`; PASS: `lake build Xside` [pcc:unverified]. |
| Any `G in M_6(ZMod 2)` with `G.charpoly = Phi_7` satisfies `G^7 = 1`. | `G3P2Round2.Xside.charpoly_phi7_imp_pow_seven` | Generic over `G` with the charpoly hypothesis EXPOSED; Cayley-Hamilton (`Matrix.aeval_self_charpoly`) + the polynomial identity; PASS: repository proof gate [pcc:unverified]. |
| Any `G` with `G.charpoly = Phi_7` has `det(1 - G) = 1`. | `G3P2Round2.Xside.det_one_sub_G_eq_one` | Via `Matrix.eval_charpoly` at `t = 1` and `scalar_apply`/`diagonal_one`; PASS: repository proof gate [pcc:unverified]. |
| Any `G` with `G.charpoly = Phi_7` has trivial kernel: `(G - 1) *v v = 0 -> v = 0`. | `G3P2Round2.Xside.charpoly_phi7_imp_ker_trivial` | Adjugate route: `Matrix.adjugate_mul` + `det_one_sub_G_eq_one` + `mulVec` lemmas; PASS: repository proof gate [pcc:unverified]. |
| The pinned G (`G_pinned`, routeb_xside label action) has `G^7 = 1`, `G != 1`, trivial kernel, and `orderOf G = 7`. | `G3P2Round2.Xside.G_pinned_pow_seven`, `G_pinned_ne_one`, `G_pinned_ker_trivial`, `orderOf_G_pinned` | Kernel-checked `decide` for the first three (matrix power, disequality, 64-vector exhaustiveness); order via `orderOf_dvd_of_pow_eq_one` + `Nat.dvd_prime` + `orderOf_eq_one_iff`; native cross-check: `frobenius_linear_entries_pinned` PASS [pcc:unverified]. |
| Newton/Weil arithmetic for `L(T)` from frozen counts `[41, 2267, 103469]`: `p_1 = 7`, `p_2 = -57`, `p_3 = 355`, `e_2 = 53`, `e_3 = 375` (exact divisions), `a_4 = 2491`, `a_5 = -15463`, `a_6 = 103823`, `L(1) = 90523`. | `G3P2Round2.Xside.newton_p1`, `newton_p2`, `newton_p3`, `newton_e2`, `newton_e3`, `L_coeff_a4`, `L_coeff_a5`, `L_coeff_a6`, `L_eval_one` | `norm_num` integer identities mirroring `lpoly_from_counts` exactly (routeb_xside.rs:184-203); divisions exact and positive, so `Int.ediv` floors = Rust truncation [pcc:unverified]. |
| Conditional instance: if the native bridge `charpoly G = L mod 2 = Phi_7 mod 2` holds, then `G^7 = 1`. | `G3P2Round2.Xside.conditional_frobenius_pow_seven` | Hypothesis `h : G.charpoly = Phi7` EXPOSED explicitly per AGENTS.md; native side verifies the bridge via `charpoly_matches_frozen_counts_p2` (routeb_xside.rs) [pcc:unverified]. |
| Any NONZERO additive homomorphism between additive groups of equal prime cardinality is bijective (prime-order generator shortcut, additive to match the Jacobian group law). | `G3P2Round2.Xside.bijective_of_ne_zero_of_prime_card` | Additive mirror of `Subgroup.eq_bot_or_eq_top_of_prime_card` (GroupTheory/SpecificGroups/Cyclic/Subgroup.lean:84, to_additive); bottom case via `AddMonoidHom.ker_eq_bot_iff` + `Fintype.bijective_iff_injective_and_card`; top case refutes `f != 0` via `AddMonoidHom.ker_eq_top_iff`; PASS: repository proof gate [pcc:unverified]. |
| Multiplication by a nonzero scalar in a prime field `ZMod p` is bijective, stated at FUNCTION level. | `G3P2Round2.Xside.zmod_mul_bijective` | Direct PORT of `mulLeft_bijective₀` (Algebra/GroupWithZero/Units/Equiv.lean:38); not via `MonoidHom.mulLeft`, which would force the scalar to be 1 [pcc:unverified]. |
| `Nat.Prime 90523` (native premise of the shortcut: #J(C)(F_47) = #J(X)(F_47) = 90523, prime) and its `Fact` instance. | `G3P2Round2.Xside.prime_90523`, `zmod_90523_fact` | `norm_num` primality plugin (`decide` hits maxRecDepth on this input); `Fact (Nat.card (ZMod 90523)).Prime` via `Nat.card_zmod` (SetTheory/Cardinal/Finite.lean:247) [pcc:unverified]. |
| The general theorem instantiates at 90523: `AddMonoidHom.id (ZMod 90523)` is bijective and nonzero. | `G3P2Round2.Xside.zmod_90523_id_bijective` | Instantiates `bijective_of_ne_zero_of_prime_card` with `hcard := rfl`; nonzero witness evaluates `h : id = 0` at `1` (`congrArg` + defeq reduction of `AddMonoidHom.id`/`0`) and `decide` `(1 : ZMod 90523) != 0` [pcc:unverified]. |

Receipt: `lake build Xside` PASS under toolchain
`leanprover/lean4:v4.35.0` with Mathlib `cfc55fc58714a59dc06e6e79edc6d1d95140d3c2`;
`tools/lean/proof-gate.sh research/g3_p2_toy_gate_round2_20261209/lean`
PASS, 49 theorems, 0 trusted [pcc:unverified].

Not formalized (native checks / open, [pcc:unverified]):
- the bridge `charpoly G_pinned = Phi_7 mod 2` itself (native exact check
  `charpoly_matches_frozen_counts_p2`; `decide` hits maxRecDepth on `det`/
  `charpoly`, so the symbolic `eval_charpoly` route carries the Lean side);
- the geometric interface: G is the linear part of the theta label action on
  `J(X)[2] = (Z/2)^6` (base-point cancellation); the full theta-characteristic
  shift action and the T1–T6 gate remain native;
- the DL §5 correspondence `Z` assembly and the evaluation map Ψ (native,
  routeb.rs / routeb_z.rs);
- the identification of `J(C)(F_47)` and `J(X)(F_47)` with additive groups of
  order 90523 and the wiring of the actual Ψ evaluation: the PrimeOrderShortcut
  section formalizes the group-theoretic step only; the native side carries
  `prime_order_shortcut_premises` + `prime_order_mul_exhaustive_with_zero_control`
  (routeb_eval.rs).
No `sorry`, custom axiom, `native_decide`, or kernel bypass is used.
