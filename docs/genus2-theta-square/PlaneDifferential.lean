import DerivationAlong

/-! The plane differential dual to dx/(2y). At a branch point it is
dy/f' that gives the same generator. -/
noncomputable section
open Polynomial
namespace ThetaSquare.Plane
variable {K : Type} [Field K] (f : K[X])

def slope (z : A f) : A f :=
  ⟨2 * f * derivative z.im + derivative f * z.im, 2 * derivative z.re⟩

theorem slope_along : Along (base f) (RingHom.id _) (slope f) where
  constant a := by rw [← incl_C]; apply QuadraticAlgebra.ext <;> simp [slope,incl]
  add z w := by apply QuadraticAlgebra.ext <;> simp [slope] <;> ring
  mul z w := by
    simp only [RingHom.id_apply, smul_eq_mul]
    apply QuadraticAlgebra.ext <;> simp [slope,derivative_mul] <;> ring

theorem slope_x : slope f (px f) = dxFactor f := by
  apply QuadraticAlgebra.ext <;> simp [slope,px,dxFactor,py,two_mul]; norm_num

theorem slope_y : slope f (py f) = dyFactor f := by
  apply QuadraticAlgebra.ext <;> simp [slope,dyFactor,incl,py]

theorem pair_coprime [CharZero K] (h : IsCoprime f (derivative f)) :
    IsCoprime (dxFactor f) (dyFactor f) := by
  apply IsCoprime.mul_left
  · refine ⟨base f (2:K)⁻¹,0,?_⟩
    rw [zero_mul,add_zero,← map_ofNat (base f) 2,← map_mul,inv_mul_cancel₀ two_ne_zero,map_one]
  · have t := h.map (incl f)
    rw [← eval_px,← equation,pow_two] at t
    exact t.of_mul_left_left

end ThetaSquare.Plane

#print axioms ThetaSquare.Plane.slope_along
