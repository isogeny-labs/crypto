import PlaneSmooth
import Generators
noncomputable section
open Polynomial
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K)

/-- Reversal neither creates nor removes nonzero roots. -/
theorem reflect_root (a : K) (h : a ≠ 0) (n : ℕ) (p : K[X]) (hp : p.natDegree ≤ n) :
    (reflect n p).eval a = 0 ↔ p.eval a⁻¹ = 0 := by
  let _ := invertibleOfNonzero (inv_ne_zero h)
  have e := eval₂_reflect_eq_zero_iff (RingHom.id K) a⁻¹ n p hp
  rw [invOf_eq_inv,inv_inv] at e
  exact e

theorem reflect_linear (b : K) : reflect 1 (X - C b) = 1 - C b * X := by
  have e : reflect 1 (X : K[X]) = 1 := by
    simp
  rw [reflect_sub,e,reflect_C,pow_one]

theorem linear_root (b : K) (g : K[X]) :
    (derivative ((X - C b)*g)).eval b = g.eval b := by
  simp [derivative_mul]

theorem simple_reciprocal (a : K) (root : (reflect 6 c.f).eval a = 0) :
    (derivative (reflect 6 c.f)).eval a ≠ 0 := by
  by_cases h : a = 0
  · rw [h,← coeff_zero_eq_eval_zero,coeff_derivative,coeff_reflect,revAt_le (by decide)]
    simpa [show 6 - (0+1) = 5 by decide,c.quintic,leadingCoeff] using
      (leadingCoeff_ne_zero.mpr (nonzero c))
  have r := (reflect_root a h 6 c.f (by rw [c.quintic]; decide)).mp root
  have d := c.simple _ r
  obtain ⟨g,e⟩ := dvd_iff_isRoot.mpr (show c.f.IsRoot a⁻¹ from r)
  rw [e,linear_root] at d
  have gn : g ≠ 0 := by intro hz; simp [hz] at d
  have dg : g.natDegree ≤ 5 := by
    have w := c.quintic
    rw [e,natDegree_mul (X_sub_C_ne_zero _) gn,natDegree_X_sub_C] at w
    omega
  have z := mt (reflect_root a h 5 g dg).mp d
  rw [e,show 6 = 1+5 from rfl,reflect_mul _ _ (by simp) dg,reflect_linear,derivative_mul]
  simpa [h,inv_mul_cancel₀,derivative_mul] using mul_ne_zero (neg_ne_zero.mpr (inv_ne_zero h)) z

variable [IsAlgClosed K]

theorem reflected_coprime : IsCoprime (reflect 6 c.f) (derivative (reflect 6 c.f)) := by
  rw [isCoprime_iff_aeval_ne_zero_of_isAlgClosed K K]
  intro a
  exact or_iff_not_imp_left.mpr (fun h => simple_reciprocal c a (not_not.mp h))

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.reflected_coprime
