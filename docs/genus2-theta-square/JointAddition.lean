import RelativeSurface

/-! Addition over K and its action on the field-valued points of the product. -/
noncomputable section
open Filter Topology TopologicalSpace AlgebraicGeometry CategoryTheory ThetaSquare.Affine
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K) [CharZero K] [IsAlgClosed K]
attribute [local instance] jacTopology datumTopology
open ThetaSquare.Geometric
open MonoidalCategory CartesianMonoidalCategory SemiCartesianMonoidalCategory
open scoped MonoidalCategory
attribute [local instance] jo_smooth jo_proper jo_geo jo_integral smooth_product integral_product

theorem exists_sum_map :
    ∃ m : JObj c ⊗ JObj c ⟶ JObj c, ∀ p : FieldPoint (JObj c ⊗ JObj c),
      jClass c (p ≫ m) = jClass c (p ≫ fst _ _) + jClass c (p ≫ snd _ _) := by
  let S := JObj c ⊗ JObj c
  let i := fst (JObj c) (JObj c)
  let j := snd (JObj c) (JObj c)
  obtain ⟨f,a,w⟩ := add_families c S.hom i.left j.left (Over.w i) (Over.w j)
  refine ⟨Over.homMk f a,fun p => ?_⟩
  have e : p ≫ Over.homMk (U := S) (V := JObj c) f a =
      namedPoint c (jClass c (p ≫ i) + jClass c (p ≫ j)) :=
    Over.OverMorphism.ext (w ⟨p.left,Over.w p⟩)
  rw [e,jClass_named]

def jointAddition : JObj c ⊗ JObj c ⟶ JObj c := (exists_sum_map c).choose

theorem sum_point (p : FieldPoint (JObj c ⊗ JObj c)) :
    jClass c (p ≫ jointAddition c) =
      jClass c (p ≫ fst _ _) + jClass c (p ≫ snd _ _) :=
  (exists_sum_map c).choose_spec p

def negative : JObj c ⟶ JObj c := Over.homMk (inversion c).hom (inversion_base c)
def shiftJ (x : Pic c) : JObj c ⟶ JObj c :=
  Over.homMk (translation c x).hom (translation_base c x)

theorem named_eq {p q : FieldPoint (JObj c)}
    (h : p.left (IsLocalRing.closedPoint K) = q.left (IsLocalRing.closedPoint K)) :
    p = q := by
  exact Over.OverMorphism.ext
    (ext_of_apply_closedPoint_eq (K := K) (JObj c).hom (Over.w p) (Over.w q) h)

theorem negative_point (p : FieldPoint (JObj c)) :
    jClass c (p ≫ negative c) = -jClass c p := by
  obtain ⟨z,rfl⟩ : ∃ z, namedPoint c z = p := ⟨_,named_jClass c p⟩
  have w : namedPoint c z ≫ negative c = namedPoint c (-z) := by
    apply named_eq
    change (inversion c).hom ((rationalPoint c z).val (IsLocalRing.closedPoint K)) =
      (rationalPoint c (-z)).val (IsLocalRing.closedPoint K)
    rw [rational_apply,rational_apply,inversion_apply]
  rw [w,jClass_named,jClass_named]

theorem shift_point (x : Pic c) (p : FieldPoint (JObj c)) :
    jClass c (p ≫ shiftJ c x) = jClass c p + x := by
  obtain ⟨z,rfl⟩ : ∃ z, namedPoint c z = p := ⟨_,named_jClass c p⟩
  have w : namedPoint c z ≫ shiftJ c x = namedPoint c (z+x) := by
    apply named_eq
    change (translation c x).hom ((rationalPoint c z).val (IsLocalRing.closedPoint K)) =
      (rationalPoint c (z+x)).val (IsLocalRing.closedPoint K)
    rw [rational_apply,rational_apply,translation_apply]
  rw [w,jClass_named,jClass_named]

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.sum_point
