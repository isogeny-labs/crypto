import CurveSmooth
import ProjCoordinates
import Mathlib.Tactic.FinCases
import Mathlib.Tactic.FieldSimp

/-! Homogeneous coordinates over both affine charts as ring maps. -/
noncomputable section
open AlgebraicGeometry TopologicalSpace CategoryTheory Opposite MvPolynomial
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K)

abbrev Forms (K : Type) [Field K] := MvPolynomial (Fin 5) K
abbrev P4 (K : Type) [Field K] := Projective.projectiveSpace (Fin 5) K

def front : Forms K →+* R c :=
  eval₂Hom (algebraMap K (R c))
    ![1,Plane.px c.f,Plane.px c.f ^ 2,Plane.px c.f ^ 3,Y c]

def back : Forms K →+* second c :=
  eval₂Hom (scalarChart c)
    ![uChart c ^ 3,uChart c ^ 2,uChart c,1,vChart c]

theorem front_unit : front c (X 0) = 1 := eval₂Hom_X' _ _ _
theorem back_unit : back c (X 3) = 1 := eval₂Hom_X' _ _ _

theorem scaleConstant (a : K) :
    inc c (front c (C a)) = (back c (C a)).val := by
  rw [front,back,eval₂Hom_C,eval₂Hom_C,IsScalarTower.algebraMap_apply K (Polynomial K) (R c)]
  rfl

theorem scaleVariable (j : Fin 5) :
    inc c (front c (X j)) = (back c (X j)).val * inc c (front c (X 3)) := by
  have h := xcoord_ne c
  rw [front,back,eval₂Hom_X',eval₂Hom_X',eval₂Hom_X']
  change _ = _ * inc c (i c Polynomial.X ^ 3)
  rw [map_pow]
  fin_cases j
  · change inc c 1 = recip c ^ 3 * xcoord c ^ 3
    rw [map_one,← mul_pow,recip,inv_mul_cancel₀ h,one_pow]
  · change xcoord c = recip c ^ 2 * xcoord c ^ 3
    unfold recip
    field_simp
  · change inc c (i c Polynomial.X ^ 2) = recip c * xcoord c ^ 3
    rw [map_pow]
    change xcoord c ^ 2 = (xcoord c)⁻¹ * xcoord c ^ 3
    field_simp
  · change inc c (i c Polynomial.X ^ 3) = 1 * xcoord c ^ 3
    rw [map_pow,one_mul]
  · change inc c (Y c) = ordinate c * xcoord c ^ 3
    rw [ordinate,mul_assoc,← mul_pow,recip,inv_mul_cancel₀ h,one_pow,mul_one]

end ThetaSquare.Quintic
