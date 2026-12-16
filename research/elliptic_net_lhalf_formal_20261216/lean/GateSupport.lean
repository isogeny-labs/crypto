import ECIdentity.Telescope

/-!
# Proposition 3.2 in the paper's `Omega` notation

`ECIdentity.Telescope` already proves the division-free telescoping identity
and the support criterion for an arbitrary `NetLaw`.  This file records the
paper's expression (3.9) for `Omega(v)` verbatim and derives both the
regular identity and the support equivalence from the generic theorem.

What is supplied by the paper and not proved here:
* construction of the elliptic net `W` and the vanishing criterion
  `W_u = 0 ↔ R_u = O` (Lemma 3.1, in other `ECIdentity` modules / paper);
* the regularized quotient `C_{b,v}` and its leading-coefficient formula.
They enter as the hypotheses `hzero`, `hC`, `hform`, `hlead` below.
-/

namespace GateSupport

open ECIdentity.Telescope Finset

variable {A R S G : Type*} [AddCommGroup A] [AddCommGroup G] [CommRing R] [CommRing S]

/-- Paper (3.9): the gate weight along a chain `a 0 = 0, ..., a n = M`. -/
def Omega (W : A → R) (e V : A) (a : ℕ → ℕ) (C : ℕ → R) (n : ℕ) : R :=
  ∑ j ∈ range n, C (a (j + 1) - a j) *
    W ((a (j + 1) + a j) • V + (e + e)) *
    ∏ h ∈ rest n j, W (a h • V + e) ^ 2

theorem omega_eq_weighted (W : A → R) (e V : A) (a : ℕ → ℕ) (C : ℕ → R) (n : ℕ) :
    Omega W e V a C n = weighted W e V a C n := by
  unfold Omega weighted
  refine sum_congr rfl ?_
  intro j _
  rw [add_nsmul]

/-- Proposition 3.2, first clause: the telescoping identity for `Omega`. -/
theorem omega_identity [IsDomain R] {W : A → R} {e : A} (hw : NetLaw W e)
    {V : A} (hV : W V ≠ 0) {a : ℕ → ℕ} (ha : a 0 = 0)
    (n : ℕ) (hstep : ∀ i < n, a i ≤ a (i + 1))
    {C : ℕ → R} (hC : ∀ k : ℕ, W (k • V) = W V * C k) :
    Omega W e V a C n =
      C (a n) * W (a n • V + (e + e)) *
        ∏ j ∈ range n, W (a j • V + e) ^ 2 := by
  rw [omega_eq_weighted]
  exact regular_identity hw hV ha n hstep hC

/-- Proposition 3.2, second clause: support of the specialized gate weight. -/
theorem omega_support_iff [IsDomain R] [IsDomain S]
    {W : A → R} {e : A} (hw : NetLaw W e)
    {V : A} (hV : W V ≠ 0) {a : ℕ → ℕ} (ha : a 0 = 0)
    (n : ℕ) (hstep : ∀ i < n, a i ≤ a (i + 1))
    {C : ℕ → R} (hC : ∀ k : ℕ, W (k • V) = W V * C k)
    (σ : R →+* S) (π : A →+ G)
    (hzero : ∀ u, σ (W u) = 0 ↔ π u = 0)
    (hkill : a n • π V = 0) (he : π e ≠ 0) (h2e : π e + π e ≠ 0)
    (c : ℕ → R) (d : ℕ) (x : R)
    (hform : C (a n) =
      homogeneous c d (x * W V ^ 2 - W (V + e) * W (V - e)) (W V ^ 2))
    (hlead : σ (c d) ≠ 0) :
    Omega (σ ∘ W) e V a (σ ∘ C) n ≠ 0 ↔ π V = 0 := by
  rw [omega_eq_weighted]
  exact support_iff hw hV ha n hstep hC σ π hzero hkill he h2e c d x hform hlead

end GateSupport

#print axioms GateSupport.omega_eq_weighted
#print axioms GateSupport.omega_identity
#print axioms GateSupport.omega_support_iff
