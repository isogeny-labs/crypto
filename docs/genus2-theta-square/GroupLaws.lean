import JointAddition

/-! Unit, associativity, inverse and translation as identities of scheme maps over K. -/
noncomputable section
open Filter Topology TopologicalSpace AlgebraicGeometry CategoryTheory ThetaSquare.Affine
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K) [CharZero K] [IsAlgClosed K]
attribute [local instance] jacTopology datumTopology
open ThetaSquare.Geometric
open MonoidalCategory CartesianMonoidalCategory SemiCartesianMonoidalCategory
open scoped MonoidalCategory
attribute [local instance] jo_smooth jo_proper jo_geo jo_integral smooth_product integral_product

theorem sum_zero_left :
    (namedPoint c 0 ▷ JObj c) ≫ jointAddition c = (λ_ (JObj c)).hom := by
  apply (cancel_epi (λ_ (JObj c)).inv).mp
  apply jmap_ext c
  intro p
  rw [← Category.assoc,← Category.assoc,← Category.assoc,sum_point,
    Category.assoc _ (_ ▷ _),whiskerRight_fst,Category.assoc _ (_ ▷ _),whiskerRight_snd,
    ← Category.assoc _ (fst _ _),toUnit_unique (_ ≫ fst _ _) (𝟙 _),
    Category.id_comp,jClass_named,zero_add,leftUnitor_hom,Category.assoc]

theorem sum_zero_right :
    (JObj c ◁ namedPoint c 0) ≫ jointAddition c = (ρ_ (JObj c)).hom := by
  apply (cancel_epi (ρ_ (JObj c)).inv).mp
  apply jmap_ext c
  intro p
  rw [← Category.assoc,← Category.assoc,← Category.assoc,sum_point,
    Category.assoc _ (_ ◁ _),whiskerLeft_fst,Category.assoc _ (_ ◁ _),whiskerLeft_snd,
    ← Category.assoc _ (snd _ _),toUnit_unique (_ ≫ snd _ _) (𝟙 _),
    Category.id_comp,jClass_named,add_zero,rightUnitor_hom,Category.assoc]

theorem sum_assoc :
    (jointAddition c ▷ JObj c) ≫ jointAddition c =
      (α_ (JObj c) (JObj c) (JObj c)).hom ≫ (JObj c ◁ jointAddition c) ≫ jointAddition c := by
  apply jmap_ext c
  intro p
  rw [← Category.assoc,sum_point,Category.assoc _ (_ ▷ _),whiskerRight_fst,
    Category.assoc _ (_ ▷ _),whiskerRight_snd,← Category.assoc _ (fst _ _),sum_point,
    ← Category.assoc p (α_ _ _ _).hom,← Category.assoc _ (_ ◁ _),sum_point,
    Category.assoc _ (_ ◁ _),whiskerLeft_fst,Category.assoc _ (_ ◁ _),whiskerLeft_snd,
    ← Category.assoc _ (snd _ _),sum_point]
  simp only [Category.assoc,associator_hom_fst,associator_hom_snd_fst,
    associator_hom_snd_snd,add_assoc]

theorem sum_neg_left :
    lift (negative c) (𝟙 _) ≫ jointAddition c = toUnit _ ≫ namedPoint c 0 := by
  apply jmap_ext c
  intro p
  rw [← Category.assoc,sum_point,Category.assoc,lift_fst,Category.assoc,lift_snd,
    negative_point,Category.comp_id,neg_add_cancel,← Category.assoc,comp_toUnit,
    toUnit_unit,Category.id_comp,jClass_named]

theorem sum_neg_right :
    lift (𝟙 _) (negative c) ≫ jointAddition c = toUnit _ ≫ namedPoint c 0 := by
  apply jmap_ext c
  intro p
  rw [← Category.assoc,sum_point,Category.assoc,lift_fst,Category.assoc,lift_snd,
    negative_point,Category.comp_id,add_neg_cancel,← Category.assoc,comp_toUnit,
    toUnit_unit,Category.id_comp,jClass_named]

theorem sum_translate (x : Pic c) :
    lift (𝟙 _) (toUnit _ ≫ namedPoint c x) ≫ jointAddition c = shiftJ c x := by
  apply jmap_ext c
  intro p
  rw [← Category.assoc,sum_point,Category.assoc,lift_fst,Category.assoc,lift_snd,
    Category.comp_id,← Category.assoc,comp_toUnit,toUnit_unit,Category.id_comp,
    jClass_named,shift_point]

end ThetaSquare.Quintic
