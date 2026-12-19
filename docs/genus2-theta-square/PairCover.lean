import CurveIntegral
import ScalarDescent

/-! The Abel sum of ordered pairs as a proper surjective morphism on
field points. The source is the scheme product of two completed curves. -/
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

def nameC : Points c ≃ FieldPoint (CObj c) :=
  (curvePoints c).trans (toPoint (CObj c)).symm

def αC (p : FieldPoint (CObj c)) := jClass c (p ≫ abelOver c)

theorem abel_named (p : Points c) : nameC c p ≫ abelOver c = namedPoint c (abel c p) :=
  Over.OverMorphism.ext (abel_point c p)

theorem alpha_named (p : Points c) : αC c (nameC c p) = abel c p := by
  rw [αC,abel_named,jClass_named]

theorem alpha_continuous : Continuous (αC c) :=
  (class_continuous c).comp (KPoints.continuous _)

abbrev pairSpace := CObj c ⊗ CObj c

def pairCover : pairSpace c ⟶ JObj c :=
  lift (fst _ _ ≫ abelOver c) (snd _ _ ≫ abelOver c) ≫ jointAddition c

theorem pair_proper : IsProper (pairCover c).left := proper_over _

theorem pair_project (p q : FieldPoint (CObj c)) :
    project c (pairCover c) (lift p q) = αC c p + αC c q := by
  rw [project,pairCover,← Category.assoc,sum_point,comp_lift,lift_fst,lift_snd,
    lift_fst_assoc,lift_snd_assoc]
  rfl

def pairPoint (p q : Points c) : FieldPoint (pairSpace c) :=
  lift (nameC c p) (nameC c q)

theorem pair_project_named (p q : Points c) :
    project c (pairCover c) (pairPoint c p q) = abel c p + abel c q := by
  rw [pairPoint,pair_project,alpha_named,alpha_named]

theorem pair_cases (x : FieldPoint (pairSpace c)) :
    ∃ p q, pairPoint c p q = x := by
  let p := (nameC c).symm (x ≫ fst _ _)
  let q := (nameC c).symm (x ≫ snd _ _)
  exact ⟨p,q,by rw [pairPoint,show nameC c p = _ from (nameC c).apply_symm_apply _,
    show nameC c q = _ from (nameC c).apply_symm_apply _,pair_id]⟩

theorem pair_surjective : Function.Surjective (project c (pairCover c)) := by
  intro z
  obtain ⟨p,q,e⟩ := covers c z
  exact ⟨_,(pair_project_named c p q).trans e⟩

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.pair_surjective
