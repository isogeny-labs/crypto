import CurveRigidity
import SymmetricRule

/-! For a point rule regular away from the origin, translation by a
point of the Abel curve has constant difference wherever defined. -/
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
variable (F : Pic c → FieldPoint A)

def abelRatio (t : Pic c) (w : FieldPoint (CObj c ⊗ JObj c)) :=
  F (jClass c (w ≫ snd _ _) + αC c (w ≫ fst _ _)) / F (t + αC c (w ≫ fst _ _))

theorem ratio_at (t : Pic c) (p : FieldPoint (CObj c)) (z : Pic c) :
    abelRatio c F t (lift p (namedPoint c z)) = F (z + αC c p) / F (t + αC c p) := by
  rw [abelRatio,lift_snd,lift_fst,jClass_named]

theorem alpha_ne {t : Pic c} (a : Outside c t) (p : FieldPoint (CObj c)) :
    t + αC c p ≠ 0 := by
  obtain ⟨r,rfl⟩ := (nameC c).surjective p
  rw [alpha_named]
  exact fun e => Outside.neg c a ⟨r,eq_neg_of_add_eq_zero_right e⟩

variable (u : ∀ p, jClass c p ≠ 0 → MapAt (F ∘ jClass c) p)

include u in
theorem ratio_regular {t : Pic c} (a : Outside c t)
    (p : FieldPoint (CObj c)) (z : Pic c) (m : z + αC c p ≠ 0) :
    MapAt (abelRatio c F t) (lift p (namedPoint c z)) := by
  let L := lift (snd (CObj c) (JObj c)) (fst _ _ ≫ abelOver c) ≫ jointAddition c
  let R := lift (toUnit (CObj c ⊗ JObj c) ≫ namedPoint c t)
    (fst _ _ ≫ abelOver c) ≫ jointAddition c
  have l (w : FieldPoint (CObj c ⊗ JObj c)) :
      jClass c (w ≫ L) = jClass c (w ≫ snd _ _) + αC c (w ≫ fst _ _) := by
    unfold L
    rw [← Category.assoc,sum_point,comp_lift,lift_fst,lift_snd,
      αC,Category.assoc]
  have r (w : FieldPoint (CObj c ⊗ JObj c)) :
      jClass c (w ≫ R) = t + αC c (w ≫ fst _ _) := by
    unfold R
    rw [← Category.assoc,sum_point,comp_lift,lift_fst,lift_snd,← Category.assoc,
      toUnit_unique (w ≫ _) (𝟙 _),Category.id_comp,jClass_named,αC,Category.assoc]
  let w := lift p (namedPoint c z)
  have v := (u (w ≫ L) (by rw [l,lift_snd,jClass_named,lift_fst]; exact m)).pre L
  have b := (u (w ≫ R) (by rw [r]; exact alpha_ne c a _)).pre R
  apply (v.div b).congr
  exact Eventually.of_forall fun x => by simp only [Function.comp_apply,l,r,abelRatio]

variable [LocallyOfFiniteType A.hom] [IsSeparated A.hom]

include u in
theorem constant_ratio {t z : Pic c} (a : Outside c t) (n : z ≠ 0)
    (p : Points c) (m : z + abel c p ≠ 0) :
    F (z + abel c p) / F (t + abel c p) = F z / F t := by
  have i := ratio_regular c F u a
  have k := curve_rigidity c (abelRatio c F t) (namedPoint c t) 1
    (fun q => i q t (alpha_ne c a q)) (fun q => by rw [ratio_at]; exact div_eq_one.mpr rfl)
    (y := namedPoint c z) (nameC c p) (nameC c none)
    (i _ z (by rw [alpha_named]; exact m))
    (i _ z (by rw [alpha_named,show abel c none = 0 from rfl,add_zero]; exact n))
  rwa [ratio_at,ratio_at,alpha_named,alpha_named,show abel c none = 0 from rfl,add_zero,add_zero] at k

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.constant_ratio
