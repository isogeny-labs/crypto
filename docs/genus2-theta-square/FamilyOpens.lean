import PicardZero

/-! The final topology on surface line classes tested by families of
invertible modules over smooth proper geometrically integral parameters. -/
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
open KPoints.PLine
attribute [local instance] jo_geo jo_smooth
variable {T : OverK K}

def familyOpen (U : Set (PicJ c)) : Prop :=
  ∀ (A : OverK K) [Smooth A.hom] [IsProper A.hom] [GeometricallyIntegral A.hom]
    (L : (JObj c ⊗ A).left.Modules) (h : RankOne L), IsOpen (familyValue c A L h ⁻¹' U)

@[instance_reducible] def familyTopology : TopologicalSpace (PicJ c) where
  IsOpen := familyOpen c
  isOpen_univ := fun _ _ _ _ _ _ => isOpen_univ
  isOpen_inter _ _ u v := fun A _ _ _ L h => (u A L h).inter (v A L h)
  isOpen_sUnion U u := by
    intro A _ _ _ L h
    rw [Set.preimage_sUnion]
    exact isOpen_biUnion fun V i => u V i A L h

attribute [local instance] familyTopology

variable [Smooth T.hom] [IsProper T.hom] [GeometricallyIntegral T.hom]

theorem family_continuous (L : (JObj c ⊗ T).left.Modules) (h : RankOne L) :
    Continuous (familyValue c T L h) :=
  continuous_def.mpr fun _ i => (show familyOpen c _ from i) T L h

theorem classes_continuous (a : Classes (JObj c ⊗ T)) :
    Continuous (fun t : FieldPoint T => jacIndex c (along (sliceAt t) a)) := by
  obtain ⟨L,rfl⟩ := all_classes a
  rw [← L.recover,show (fun t : FieldPoint T =>
      jacIndex c (along (sliceAt t) (Fiber.cls (S := JObj c ⊗ T) L.rank))) =
      familyValue c T _ L.rank from funext (index_family c _ L.rank)]
  exact family_continuous c _ L.rank

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.classes_continuous
