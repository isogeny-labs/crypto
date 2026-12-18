/-
X-side Frobenius dictionary for the Donagi--Livne §6 (2,2,2)-isogeny
on the frozen p = 47 genus-3 instance (routeb_xside.rs, commit 97db1f805c).

The X-side Jacobian J(X)(F_47) has prime order 90523, so J(X)[2](F_47) = {0}
and the Frobenius linear part G on the 64 theta characteristics is a 6x6
matrix over F_2. This file formalizes:

(a) General theorem over F_2: any G in M_6(F_2) with charpoly = Phi_7 mod 2
    satisfies G^7 = I (Cayley-Hamilton + (X+1)*Phi_7 = X^7+1 polynomial
    identity via aeval ring-hom), and ker(G - I) = {0} via
    det(1-G) = Phi_7.eval 1 = 1 + adjugate_mul.

(b) Concrete G_pinned (extracted from routeb_xside.rs 2026-12-18T16:57Z)
    with kernel-checked `decide` facts: G^7 = 1, G != 1, exhaustive kernel
    triviality, orderOf = 7. The charpoly = Phi_7 bridge stays a
    native-verified hypothesis (charpoly_matches_frozen_counts_p2 in Rust).

(c) Newton/L(T) arithmetic as explicit integer identities mirroring
    `lpoly_from_counts` in routeb_xside.rs exactly.

(d) The conditional bridge theorem exposing charpoly_G = Phi_7 as an
    explicit hypothesis.

Port-vs-reinvent: PORT of Mathlib theorems (Matrix.aeval_self_charpoly,
Matrix.adjugate_mul, Matrix.eval_charpoly, Matrix.charpoly_one,
orderOf_dvd_of_pow_eq_one, orderOf_eq_one_iff, Nat.dvd_prime, aeval simp
lemmas). No new arithmetic laws invented.
-/
import Mathlib

open Matrix Polynomial

namespace G3P2Round2.Xside

/-- Phi_7 mod 2 = X^6 + X^5 + X^4 + X^3 + X^2 + X + 1. -/
noncomputable def Phi7 : Polynomial (ZMod 2) :=
  X^6 + X^5 + X^4 + X^3 + X^2 + X + 1

/-- The cyclotomic identity (X+1) * Phi_7 = X^7 + 1 over ZMod 2.
    In char 2 all middle coefficients are 2 = 0. -/
lemma phi7_mul_X_plus_one :
    (X + 1 : Polynomial (ZMod 2)) * Phi7 = X^7 + 1 := by
  have h2 : (2 : Polynomial (ZMod 2)) = 0 := by
    have hc : (2 : ZMod 2) = 0 := by decide
    have hcast : (2 : Polynomial (ZMod 2)) = Polynomial.C (2 : ZMod 2) := rfl
    rw [hcast, hc, Polynomial.C_0]
  simp only [Phi7]
  calc (X + 1 : Polynomial (ZMod 2)) * (X^6 + X^5 + X^4 + X^3 + X^2 + X + 1)
      = X^7 + (2 : Polynomial (ZMod 2)) * X^6 + (2 : Polynomial (ZMod 2)) * X^5
          + (2 : Polynomial (ZMod 2)) * X^4 + (2 : Polynomial (ZMod 2)) * X^3
          + (2 : Polynomial (ZMod 2)) * X^2 + (2 : Polynomial (ZMod 2)) * X + 1 := by
        ring
    _ = X^7 + 1 := by rw [h2]; ring

/-- Phi_7 evaluated at 1 is 1 (sum of seven ones in ZMod 2). -/
lemma phi7_eval_one : Phi7.eval (1 : ZMod 2) = 1 := by
  show Polynomial.eval (1 : ZMod 2)
    (X^6 + X^5 + X^4 + X^3 + X^2 + X + 1 : Polynomial (ZMod 2)) = 1
  norm_num
  decide

/-- (a) General theorem: any G in M_6(ZMod 2) with charpoly = Phi_7
    satisfies G^7 = 1. -/
theorem charpoly_phi7_imp_pow_seven {G : Matrix (Fin 6) (Fin 6) (ZMod 2)}
    (h : G.charpoly = Phi7) : G ^ 7 = 1 := by
  have h1 : aeval G Phi7 = 0 := by
    rw [← h]
    exact Matrix.aeval_self_charpoly G
  have h2 : (X + 1 : Polynomial (ZMod 2)) * Phi7
      = (X ^ 7 + 1 : Polynomial (ZMod 2)) :=
    phi7_mul_X_plus_one
  have h3 : aeval G (X ^ 7 + 1 : Polynomial (ZMod 2)) = 0 := by
    calc aeval G (X ^ 7 + 1 : Polynomial (ZMod 2))
        = aeval G ((X + 1) * Phi7) := by rw [h2]
      _ = aeval G (X + 1) * aeval G Phi7 := by rw [Polynomial.aeval_mul]
      _ = aeval G (X + 1) * 0 := by rw [h1]
      _ = 0 := mul_zero _
  have h4 : aeval G (X ^ 7 + 1 : Polynomial (ZMod 2)) = G ^ 7 + 1 := by
    rw [Polynomial.aeval_add, Polynomial.aeval_X_pow, Polynomial.aeval_one]
  have h5 : G ^ 7 + 1 = 0 := by
    rw [← h4]
    exact h3
  have h6 : G ^ 7 = (0 : Matrix (Fin 6) (Fin 6) (ZMod 2)) - 1 :=
    eq_sub_of_add_eq h5
  have h7 : (0 : Matrix (Fin 6) (Fin 6) (ZMod 2)) - 1
      = (1 : Matrix (Fin 6) (Fin 6) (ZMod 2)) := by decide
  rw [h7] at h6
  exact h6

/-- det(1 - G) = 1 when charpoly G = Phi_7, via eval_charpoly. -/
lemma det_one_sub_G_eq_one {G : Matrix (Fin 6) (Fin 6) (ZMod 2)}
    (h : G.charpoly = Phi7) : (1 - G).det = 1 := by
  have h1 : G.charpoly.eval (1 : ZMod 2)
      = (Matrix.scalar (Fin 6) (1 : ZMod 2) - G).det :=
    Matrix.eval_charpoly G (1 : ZMod 2)
  have hsc : Matrix.scalar (Fin 6) (1 : ZMod 2)
      = (1 : Matrix (Fin 6) (Fin 6) (ZMod 2)) := by
    rw [Matrix.scalar_apply, Matrix.diagonal_one]
  rw [hsc] at h1
  rw [h] at h1
  rw [phi7_eval_one] at h1
  exact h1.symm

/-- (a) General theorem: any G in M_6(ZMod 2) with charpoly = Phi_7
    has trivial kernel G - 1. -/
theorem charpoly_phi7_imp_ker_trivial {G : Matrix (Fin 6) (Fin 6) (ZMod 2)}
    (h : G.charpoly = Phi7) :
    ∀ v : Fin 6 → ZMod 2, (G - 1) *ᵥ v = 0 → v = 0 := by
  intro v hv
  -- (G-1)*v = 0 implies (1-G)*v = 0
  have h1 : (1 - G) *ᵥ v = 0 := by
    have h2 : (1 - G) *ᵥ v
        = (1 : Matrix (Fin 6) (Fin 6) (ZMod 2)) *ᵥ v - G *ᵥ v := by
      rw [Matrix.sub_mulVec]
    rw [h2, Matrix.one_mulVec]
    have h3 : G *ᵥ v = v := by
      have h4 : (G - 1) *ᵥ v = 0 := hv
      have h5 : (G - 1) *ᵥ v
          = G *ᵥ v - (1 : Matrix (Fin 6) (Fin 6) (ZMod 2)) *ᵥ v := by
        rw [Matrix.sub_mulVec]
      rw [h5, Matrix.one_mulVec] at h4
      exact sub_eq_zero.mp h4
    rw [h3]
    exact sub_self v
  -- adjugate route: v = adjugate(1-G) * ((1-G) * v) = adjugate * 0 = 0
  have hdet : (1 - G).det = 1 := det_one_sub_G_eq_one h
  have h7 : Matrix.adjugate (1 - G) * (1 - G)
      = (1 - G).det • (1 : Matrix (Fin 6) (Fin 6) (ZMod 2)) :=
    Matrix.adjugate_mul (1 - G)
  rw [hdet, one_smul] at h7
  have h9 : (1 : Matrix (Fin 6) (Fin 6) (ZMod 2)) *ᵥ v
      = (Matrix.adjugate (1 - G) * (1 - G)) *ᵥ v := by
    rw [h7]
  rw [Matrix.one_mulVec] at h9
  have h10 : (Matrix.adjugate (1 - G) * (1 - G)) *ᵥ v
      = Matrix.adjugate (1 - G) *ᵥ ((1 - G) *ᵥ v) := by
    rw [Matrix.mulVec_mulVec]
  rw [h10] at h9
  rw [h1] at h9
  rw [Matrix.mulVec_zero] at h9
  exact h9

/-- The pinned X-side Frobenius linear part G (routeb_xside.rs,
    extracted 2026-12-18T16:57Z). Block-diagonal with
    A = [[0,1,1],[0,0,1],[1,0,0]] and B = [[0,1,0],[0,1,1],[1,0,0]];
    charpoly A = x^3+x+1, charpoly B = x^3+x^2+1, product = Phi_7 mod 2. -/
def G_pinned : Matrix (Fin 6) (Fin 6) (ZMod 2) :=
  !![0,1,1,0,0,0;
     0,0,1,0,0,0;
     1,0,0,0,0,0;
     0,0,0,0,1,0;
     0,0,0,0,1,1;
     0,0,0,1,0,0]

/-- (b) G_pinned^7 = 1 (kernel-checked `decide`). -/
lemma G_pinned_pow_seven : G_pinned ^ 7 = 1 := by decide

/-- (b) G_pinned != 1 (kernel-checked `decide`). -/
lemma G_pinned_ne_one : G_pinned ≠ 1 := by decide

/-- (b) G_pinned has trivial kernel G - 1, by exhaustive `decide`
    over the 64 vectors in (Fin 6 -> ZMod 2). -/
lemma G_pinned_ker_trivial :
    ∀ v : Fin 6 → ZMod 2, (G_pinned - 1) *ᵥ v = 0 → v = 0 := by decide

/-- (b) orderOf G_pinned = 7. -/
lemma orderOf_G_pinned : orderOf G_pinned = 7 := by
  have hpow : G_pinned ^ 7 = 1 := G_pinned_pow_seven
  have hne : G_pinned ≠ 1 := G_pinned_ne_one
  have hdvd : orderOf G_pinned ∣ 7 := orderOf_dvd_of_pow_eq_one hpow
  have h7 : Nat.Prime 7 := by decide
  rcases (Nat.dvd_prime h7).mp hdvd with h | h
  · exact absurd (orderOf_eq_one_iff.mp h) hne
  · exact h

-- (c) Newton arithmetic for L(T) from frozen point counts
-- [#X(F_47), #X(F_47^2), #X(F_47^3)] = [41, 2267, 103469].
-- Mirrors `lpoly_from_counts` in routeb_xside.rs lines 184-203 exactly.

/-- p_1 = 48 - 41 = 7. -/
lemma newton_p1 : (48 : ℤ) - 41 = 7 := by norm_num

/-- p_2 = 47^2 + 1 - 2267 = -57. -/
lemma newton_p2 : (47 : ℤ)^2 + 1 - 2267 = -57 := by norm_num

/-- p_3 = 47^3 + 1 - 103469 = 355. -/
lemma newton_p3 : (47 : ℤ)^3 + 1 - 103469 = 355 := by norm_num

/-- e_2 = (e_1*p_1 - p_2)/2 = (7*7 + 57)/2 = 53 (division exact). -/
lemma newton_e2 : ((7 : ℤ) * 7 - (-57)) / 2 = 53 := by norm_num

/-- e_3 = (p_3 - e_1*p_2 + e_2*p_1)/3 = (355 + 399 + 371)/3 = 375
    (division exact). -/
lemma newton_e3 : ((355 : ℤ) - 7 * (-57) + 53 * 7) / 3 = 375 := by norm_num

/-- L coefficient a_4 = e_2 * 47 = 53 * 47 = 2491. -/
lemma L_coeff_a4 : (53 : ℤ) * 47 = 2491 := by norm_num

/-- L coefficient a_5 = -e_1 * 47^2 = -7 * 2209 = -15463. -/
lemma L_coeff_a5 : (-(7 : ℤ)) * 47^2 = -15463 := by norm_num

/-- L coefficient a_6 = 47^3 = 103823. -/
lemma L_coeff_a6 : (47 : ℤ)^3 = 103823 := by norm_num

/-- L(1) = 1 - 7 + 53 - 375 + 2491 - 15463 + 103823 = 90523 = #J(X)(F_47). -/
lemma L_eval_one :
    (1 : ℤ) - 7 + 53 - 375 + 2491 - 15463 + 103823 = 90523 := by norm_num

/-- (d) Conditional bridge: if charpoly G = Phi_7 (verified natively via
    charpoly_matches_frozen_counts_p2 in routeb_xside.rs), then G^7 = 1.
    The charpoly hypothesis is exposed explicitly; the native side supplies
    the bridge. -/
theorem conditional_frobenius_pow_seven {G : Matrix (Fin 6) (Fin 6) (ZMod 2)}
    (h : G.charpoly = Phi7) : G ^ 7 = 1 :=
  charpoly_phi7_imp_pow_seven h

section PrimeOrderShortcut

/-!
### Prime-order generator shortcut (4b.2)

The rational-class evaluation of the genuine Psi = Phi on J(C)(F_47) is
certified by a SINGLE nonzero class: #J(C)(F_47) = #J(X)(F_47) = 90523 is
prime and J[2](F_47) = {0} on both sides, so any nonzero F_47-rational
homomorphism J(C)(F_47) -> J(X)(F_47) is an isomorphism (routeb_eval.rs
`prime_order_shortcut_premises`). This section formalizes that group-theoretic
step. The Jacobian group law is ADDITIVE, so the general theorem and the
90523 instance pin are stated additively (AddMonoidHom / AddSubgroup, via
to_additive); the ZMod field-multiplication bijection is a direct PORT of
Mathlib's `mulLeft_bijective₀`.

PORT note (lean-instance-gate): no new arithmetic laws are invented; every
step applies an existing Mathlib theorem as stated. Inheritance table
(Mathlib rev cfc55fc58714a59dc06e6e79edc6d1d95140d3c2):

| new declaration | inherited from |
| --- | --- |
| `bijective_of_ne_zero_of_prime_card` | `Subgroup.eq_bot_or_eq_top_of_prime_card` (GroupTheory/SpecificGroups/Cyclic/Subgroup.lean:84, to_additive) ; `AddMonoidHom.ker_eq_bot_iff` (Algebra/Group/Subgroup/Ker.lean:323) ; `AddMonoidHom.ker_eq_top_iff` (Ker.lean:316) ; `Fintype.bijective_iff_injective_and_card` (Data/Fintype/EquivFin.lean:269) ; `AddMonoidHom.mem_ker` (Ker.lean:249) |
| `zmod_mul_bijective` | `mulLeft_bijective₀` (Algebra/GroupWithZero/Units/Equiv.lean:38) |
| `prime_90523` / `zmod_90523_fact` | `norm_num` (primality plugin; `decide` hits maxRecDepth) ; `Nat.card_zmod` (SetTheory/Cardinal/Finite.lean:247, @[simp]) |
| `zmod_90523_id_bijective` nonzero witness | `congrArg` evaluation at 1 + defeq reduction of `AddMonoidHom.id`/`0` (`AddMonoidHom.coe_id`, Algebra/Group/Hom/Defs.lean:778; `DFunLike.congr_fun` also available but not needed) |
-/

variable {G H : Type*} [AddGroup G] [AddGroup H] [Fintype G] [Fintype H]

/-- General prime-order shortcut (additive, matching the Jacobian group law):
a nonzero homomorphism between additive groups of equal prime cardinality is
bijective. -/
theorem bijective_of_ne_zero_of_prime_card
    (hp : Fact (Nat.card G).Prime)
    (hcard : Fintype.card G = Fintype.card H)
    (f : G →+ H)
    (hf : f ≠ 0) : Function.Bijective f := by
  haveI : Fact (Nat.card G).Prime := hp
  obtain hbot | htop := (AddMonoidHom.ker f).eq_bot_or_eq_top_of_prime_card
  · rw [AddMonoidHom.ker_eq_bot_iff] at hbot
    rw [Fintype.bijective_iff_injective_and_card]
    exact ⟨hbot, hcard⟩
  · exfalso
    exact hf ((AddMonoidHom.ker_eq_top_iff).mp htop)

/-- ZMod specialization at function level: multiplication by a nonzero scalar
in a prime field is bijective. Direct PORT of `mulLeft_bijective₀`. Stated on
the underlying function (not via `MonoidHom.mulLeft`, which does not exist for
general scalars since `map_one'` would force the scalar to be 1). -/
theorem zmod_mul_bijective {p : ℕ} [hp : Fact p.Prime] (m : ZMod p) (hm : m ≠ 0) :
    Function.Bijective (fun x : ZMod p => m * x) :=
  mulLeft_bijective₀ m hm

/-- 90523 = #J(C)(F_47) = #J(X)(F_47) is prime (native premise of the
shortcut, re-derived from the frozen counts in routeb_xside.rs). -/
theorem prime_90523 : Nat.Prime 90523 := by norm_num

instance zmod_90523_fact : Fact (Nat.card (ZMod 90523)).Prime :=
  ⟨by rw [Nat.card_zmod]; exact prime_90523⟩

/-- The general theorem is applicable at 90523: the identity endomorphism of
ZMod 90523 is bijective and nonzero. This certifies that the prime-order
shortcut's hypotheses hold for the concrete Jacobian orders. -/
theorem zmod_90523_id_bijective :
    Function.Bijective (AddMonoidHom.id (ZMod 90523)) :=
  bijective_of_ne_zero_of_prime_card
    zmod_90523_fact
    rfl
    (AddMonoidHom.id (ZMod 90523))
    (by
      intro h
      have h1 : (1 : ZMod 90523) = 0 := by
        have h2 : (AddMonoidHom.id (ZMod 90523)) (1 : ZMod 90523)
            = (0 : ZMod 90523 →+ ZMod 90523) (1 : ZMod 90523) :=
          congrArg (fun g : ZMod 90523 →+ ZMod 90523 => g (1 : ZMod 90523)) h
        exact h2
      exact absurd h1 (by decide))

end PrimeOrderShortcut

end G3P2Round2.Xside
