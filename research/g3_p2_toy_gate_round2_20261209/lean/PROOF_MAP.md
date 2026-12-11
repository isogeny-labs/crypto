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
