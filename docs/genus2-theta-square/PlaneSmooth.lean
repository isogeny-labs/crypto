import Plane

/-! Smoothness of the affine double cover via square-zero liftings. -/
noncomputable section
open Polynomial
namespace ThetaSquare.Plane
variable {K : Type} [Field K] [CharZero K] (f : K[X])
variable {B : Type} [CommRing B] [Algebra K B]

private theorem correction (y F D a b t e : B)
    (ab : a * F + b * D = 1) (ht : 2 * t = 1) (he : e = y^2 - F) (hs : e^2 = 0) :
    (y + (-t*a*y)*e)^2 = F + D*(b*e) := by
  calc
    _ = y^2 - a*y^2*e := by
      linear_combination (-a*y^2*e) * ht + (t*a*y)^2 * hs
    _ = y^2 - a*F*e := by
      linear_combination (a*e) * he - a * hs
    _ = F + D * (b*e) := by linear_combination -he - e * ab

theorem lift_pair (cop : IsCoprime f f.derivative) (I : Ideal B) (sq : I^2 = ⊥)
    (x y : B) (error : y^2 - aeval x f ∈ I) :
    ∃ z w : B, w^2 = aeval z f ∧ z-x ∈ I ∧ w-y ∈ I := by
  let e := y^2 - aeval x f
  have ee : e ^ 2 = 0 := by
    have hh : e ^ 2 ∈ I^2 := Ideal.pow_mem_pow error 2
    rw [sq] at hh
    exact Ideal.mem_bot.mp hh
  obtain ⟨a,b,h⟩ := cop.map (aeval x).toRingHom
  let t := algebraMap K B (2:K)⁻¹
  have ht : 2 * t = 1 := by
    have ha := congrArg (algebraMap K B) (mul_inv_cancel₀ (two_ne_zero : (2:K) ≠ 0))
    rw [map_mul,map_ofNat,map_one] at ha
    exact ha
  refine ⟨x + b*e,y + (-t*a*y)*e,?_,?_,?_⟩
  · rw [aeval_add_of_sq_eq_zero _ _ _ (by rw [mul_pow,ee,mul_zero])]
    exact correction y _ _ a b t e h ht rfl ee
  · rw [add_sub_cancel_left]
    exact I.mul_mem_left _ error
  · rw [add_sub_cancel_left]
    exact I.mul_mem_left _ error

theorem smooth (cop : IsCoprime f f.derivative) : Algebra.Smooth K (A f) := by
  refine ⟨Algebra.FormallySmooth.of_comp_surjective ?_,Algebra.FinitePresentation.of_finiteType.mp
    (Algebra.FiniteType.trans (S := K[X]) inferInstance inferInstance)⟩
  intro B _ _ I sq r
  let π := Ideal.Quotient.mkₐ K I
  obtain ⟨x,hx⟩ := Ideal.Quotient.mkₐ_surjective K I (r (px f))
  obtain ⟨y,hy⟩ := Ideal.Quotient.mkₐ_surjective K I (r (py f))
  have error : y^2 - aeval x f ∈ I := by
    apply Ideal.Quotient.eq_zero_iff_mem.mp
    change π (y^2 - aeval x f) = 0
    rw [map_sub,map_pow,← aeval_algHom_apply π,show π x = _ from hx,
      show π y = _ from hy,relation,sub_self]
  obtain ⟨z,w,hw,hz,ht⟩ := lift_pair f cop I sq x y error
  refine ⟨evaluate f z w hw,eval_ext f ?_ ?_⟩
  · rw [AlgHom.comp_apply,eval_x]
    exact (Ideal.Quotient.eq.mpr hz).trans hx
  · rw [AlgHom.comp_apply,eval_y]
    exact (Ideal.Quotient.eq.mpr ht).trans hy

end ThetaSquare.Plane

namespace ThetaSquare.Quintic
variable {K : Type} [Field K] [CharZero K] [IsAlgClosed K] (c : Model K)

theorem affineSmooth : Algebra.Smooth K (R c) := by
  apply Plane.smooth
  rw [Polynomial.isCoprime_iff_aeval_ne_zero_of_isAlgClosed K K]
  intro x
  change c.f.eval x ≠ 0 ∨ c.f.derivative.eval x ≠ 0
  by_cases h : c.f.eval x = 0
  · exact Or.inr (c.simple x h)
  · exact Or.inl h

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.affineSmooth
