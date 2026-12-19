import FamilyTopology

/-! Algebraic equivalence of theta differences witnessed on a smooth
proper geometrically integral scheme with two specified rational points. -/
noncomputable section
open Filter Topology TopologicalSpace AlgebraicGeometry CategoryTheory ThetaSquare.Affine
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K) [CharZero K] [IsAlgClosed K]
attribute [local instance] jacTopology datumTopology
open ThetaSquare.Geometric
attribute [local instance] placeTopology secondAlgebra
open MonoidalCategory CartesianMonoidalCategory SemiCartesianMonoidalCategory
open scoped MonoidalCategory MonObj
open Scheme.Modules

def familyValue (T : OverK K) (L : (JObj c ⊗ T).left.Modules)
    (h : RankOne L) (x : FieldPoint T) : PicJ c :=
  surfaceClasses c (lineClass _ (Sections.rank_pullback (sliceAt (S := JObj c) x).left h))

def InFamily (A B : PicJ c) : Prop :=
  ∃ T : OverK K, Smooth T.hom ∧ IsProper T.hom ∧ GeometricallyIntegral T.hom ∧
    ∃ L : (JObj c ⊗ T).left.Modules, ∃ h : RankOne L, ∃ x y : FieldPoint T,
      familyValue c T L h x = A ∧ familyValue c T L h y = B

def algebraicSubgroup : AddSubgroup (PicJ c) :=
  AddSubgroup.closure {D | ∃ A B, InFamily c A B ∧ D = A - B}

def homogeneous : AddSubgroup (PicJ c) where
  carrier := {L | ∀ x, translateClass c x L = L}
  zero_mem' := fun _ => map_zero _
  add_mem' := fun {_ _} h k x => (map_add _ _ _).trans (congrArg₂ (· + ·) (h x) (k x))
  neg_mem' := fun {_} h x => (map_neg _ _).trans (congrArg Neg.neg (h x))

theorem same_family (x y : Pic c) :
    InFamily c (thetaDifference c x) (thetaDifference c y) :=
  ⟨JObj c,jo_smooth c,jo_proper c,jo_geo c,differenceFamily c,family_rank c,
    namedPoint c x,namedPoint c y,family_class c x,family_class c y⟩

theorem flat_algebraic : thetaFlat c ≤ algebraicSubgroup c := by
  rw [← family_range]
  rintro _ ⟨x,rfl⟩
  apply AddSubgroup.subset_closure
  exact ⟨_,_,same_family c x 0,by rw [map_zero,sub_zero]⟩

theorem flat_homogeneous : thetaFlat c ≤ homogeneous c := by
  rw [← family_range]
  rintro _ ⟨x,rfl⟩
  exact difference_invariant c x

theorem homogeneous_module (L : (jacScheme c).Modules) (h : RankOne L) :
    surfaceClasses c (lineClass L h) ∈ homogeneous c ↔
    ∀ x : Pic c, Nonempty ((tPull c x).obj L ≅ L) := by
  change (∀ x, translateClass c x _ = _) ↔ _
  apply forall_congr'
  intro x
  obtain ⟨m,w⟩ := pull_law c L h (move_regular c x)
  exact (congrArg (· = surfaceClasses c (lineClass L h)) w.symm).to_iff.trans
    ((surfaceClasses c).injective.eq_iff.trans (lineClass_eq _ _ m h))

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.flat_algebraic
#print axioms ThetaSquare.Quintic.homogeneous_module
