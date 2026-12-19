import Vertical
import Mathlib.RingTheory.Smooth.Basic
import Mathlib.FieldTheory.IsAlgClosed.Basic

/-! Evaluation on the plane model over an arbitrary K-algebra. -/
noncomputable section
open Polynomial
namespace ThetaSquare.Plane
variable {K : Type} [Field K] (f : K[X])

abbrev A := QuadraticAlgebra K[X] f 0
abbrev px : A f := algebraMap K[X] (A f) X
abbrev py : A f := QuadraticAlgebra.omega

theorem eval_px (g : K[X]) : aeval (px f) g = algebraMap K[X] (A f) g := by
  have h : aeval (px f) = IsScalarTower.toAlgHom K K[X] (A f) :=
    Polynomial.algHom_ext (aeval_X _)
  rw [h]
  rfl

theorem equation : py f ^ 2 = aeval (px f) f := by
  rw [eval_px,pow_two,QuadraticAlgebra.omega_mul_omega_eq_algebraMap,map_zero,zero_mul,add_zero]

variable {B : Type} [CommRing B] [Algebra K B]
variable (x y : B)

def evaluate (h : y^2 = aeval x f) : A f →ₐ[K] B where
  toFun z := aeval x z.re + aeval x z.im * y
  map_zero' := by simp
  map_one' := by
    change aeval x (1:K[X]) + aeval x (0:K[X]) * y = 1
    simp
  map_add' z w := by simp; ring
  map_mul' z w := by
    simp only [QuadraticAlgebra.re_mul,QuadraticAlgebra.im_mul,map_add,map_mul,map_zero]
    rw [← h]
    ring
  commutes' a := by
    rw [IsScalarTower.algebraMap_apply K K[X] (A f)]
    simp

theorem eval_x (h : y^2 = aeval x f) : evaluate f x y h (px f) = x := by
  simp [evaluate,px]

theorem eval_y (h : y^2 = aeval x f) : evaluate f x y h (py f) = y := by
  simp [evaluate,py]

theorem eval_ext {r s : A f →ₐ[K] B} (a : r (px f) = s (px f)) (b : r (py f) = s (py f)) :
    r = s := by
  have e (g : K[X]) : r (algebraMap K[X] (A f) g) = s (algebraMap K[X] (A f) g) := by
    rw [← eval_px,← aeval_algHom_apply,← aeval_algHom_apply,a]
  apply AlgHom.ext
  rintro ⟨u,v⟩
  rw [QuadraticAlgebra.mk_eq_add_smul_omega,Algebra.smul_def,map_add,map_add,map_mul,
    map_mul,e,e,b]

theorem relation (r : A f →ₐ[K] B) : (r (py f)) ^ 2 = aeval (r (px f)) f := by
  rw [← map_pow,equation,aeval_algHom_apply r]

end ThetaSquare.Plane
