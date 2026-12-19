import QuinticCoordinates

/-! Equations on the two affine charts of the cone. -/
noncomputable section
open AlgebraicGeometry TopologicalSpace CategoryTheory Opposite MvPolynomial ThetaSquare.Projective
namespace ThetaSquare.Quintic
attribute [local instance] MvPolynomial.gradedAlgebra
variable {K : Type} [Field K] (c : Model K)

def leftQuad : Forms K := X 1 ^ 2 - X 0 * X 2
def rightQuad : Forms K := X 2 ^ 2 - X 3 * X 1

def curveQuad : Forms K :=
  X 4 ^ 2 - (C (c.f.coeff 0) * (X 0 * X 0) + C (c.f.coeff 1) * (X 0 * X 1) +
    C (c.f.coeff 2) * (X 0 * X 2) + C (c.f.coeff 3) * (X 0 * X 3) +
    C (c.f.coeff 4) * (X 3 * X 1) + C (c.f.coeff 5) * (X 3 * X 2))

theorem left_deg : (leftQuad (K := K)).IsHomogeneous 2 :=
  ((isHomogeneous_X K 1).pow 2).sub ((isHomogeneous_X K 0).mul (isHomogeneous_X K 2))

theorem right_deg : (rightQuad (K := K)).IsHomogeneous 2 :=
  ((isHomogeneous_X K 2).pow 2).sub ((isHomogeneous_X K 3).mul (isHomogeneous_X K 1))

theorem curve_deg : (curveQuad c).IsHomogeneous 2 := by
  have t (n : ℕ) (i j : Fin 5) :
      IsHomogeneous (C (c.f.coeff n) * (X i * X j)) 2 :=
    ((isHomogeneous_X K i).mul (isHomogeneous_X K j)).C_mul _
  exact ((isHomogeneous_X K 4).pow 2).sub
    ((((((t 0 0 0).add (t 1 0 1)).add (t 2 0 2)).add (t 3 0 3)).add (t 4 3 1)).add (t 5 3 2))

theorem left_zero : front c leftQuad = 0 := by
  simp [leftQuad,front]

theorem right_zero : front c rightQuad = 0 := by
  simp [rightQuad,front]
  ring

theorem curve_zero : front c (curveQuad c) = 0 := by
  simp only [curveQuad,front,map_sub,map_add,map_mul,map_pow,eval₂Hom_C,eval₂Hom_X']
  simp only [Matrix.cons_val_zero,Matrix.cons_val_one,Matrix.cons_val]
  rw [sub_eq_zero]
  apply (Plane.equation c.f).trans
  rw [Polynomial.aeval_eq_sum_range,c.quintic]
  norm_num [Finset.sum_range_succ,Algebra.smul_def]
  ring

theorem back_zero (p : Forms K) (hp : p.IsHomogeneous 2) (hz : front c p = 0) :
    back c p = 0 := by
  have e := scaled_map ((inc c).comp (front c)) ((second c).subtype.comp (back c))
    (scaleConstant c) (inc c (front c (X 3))) (scaleVariable c) 2 p hp
  have w : inc c (front c (X 3)) ≠ 0 := by
    rw [front,eval₂Hom_X']
    change inc c (i c Polynomial.X ^ 3) ≠ 0
    rw [map_pow]
    exact pow_ne_zero _ (xcoord_ne c)
  rw [RingHom.comp_apply,hz,map_zero] at e
  exact Subtype.ext ((mul_eq_zero.mp e.symm).resolve_right (pow_ne_zero _ w))

end ThetaSquare.Quintic
