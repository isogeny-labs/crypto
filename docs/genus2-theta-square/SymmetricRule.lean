import PairDescent
import AbelianSurface

/-! Send an unordered divisor P+Q in a nonzero class to the group
product of the two given images. The origin is assigned the identity.
Its regularity will be proved separately. -/
noncomputable section
open Filter Topology TopologicalSpace AlgebraicGeometry CategoryTheory ThetaSquare.Affine
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K) [CharZero K] [IsAlgClosed K]
attribute [local instance] jacTopology datumTopology
open ThetaSquare.Geometric
attribute [local instance] placeTopology secondAlgebra
open MonoidalCategory CartesianMonoidalCategory SemiCartesianMonoidalCategory
open scoped MonoidalCategory MonObj
open KPoints
attribute [local instance] fieldTopology
attribute [local instance] jo_proper jo_integral
attribute [local instance] co_smooth co_proper co_integral co_geo smooth_product
  integral_product proper_prod
attribute [local instance] jo_smooth jo_geo
variable {A : OverK K} [GrpObj A]
variable (h : CObj c ⟶ A)

def readC (p : Points c) := nameC c p ≫ h

def symmetricRule (z : Pic c) : FieldPoint A := by
  classical
  exact if z = 0 then 1 else
    readC c h (covers c z).choose * readC c h (covers c z).choose_spec.choose

theorem symmetric_zero : symmetricRule c h 0 = 1 := by simp [symmetricRule]

variable [IsCommMonObj A]

theorem symmetric_pair (p q : Points c) (n : abel c p + abel c q ≠ 0) :
    symmetricRule c h (abel c p + abel c q) = readC c h p * readC c h q := by
  unfold symmetricRule
  rw [ite_eq_right n]
  rcases unique_order c n (covers c _).choose_spec.choose_spec with ⟨a,b⟩|⟨a,b⟩
  · rw [b,a]
  · rw [b,a,mul_comm]

def pairImage : pairSpace c ⟶ A := lift (fst _ _ ≫ h) (snd _ _ ≫ h) ≫ MonObj.mul

omit [IsCommMonObj A] in
theorem pair_image (p q : Points c) :
    pairPoint c p q ≫ pairImage c h = readC c h p * readC c h q := by
  rw [pairPoint,pairImage,← Category.assoc,comp_lift,lift_fst_assoc,lift_snd_assoc]
  rfl

theorem regular_away {p : FieldPoint (JObj c)} (n : jClass c p ≠ 0) :
    MapAt (symmetricRule c h ∘ jClass c) p := by
  have a := pair_descend c (pairImage c h) (symmetricRule c h)
    (fun x y e => (pair_image c h x y).trans (symmetric_pair c h x y e).symm) _ n
  rwa [named_jClass] at a

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.regular_away
