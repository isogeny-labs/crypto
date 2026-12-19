import PicardZero

/-! The theorem of the square and constancy of degree for every line class. -/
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

theorem translated_family (D : PicJ c) (x y : Pic c) :
    InFamily c (translateClass c x D) (translateClass c y D) := by
  obtain ⟨a,rfl⟩ := (jacIndex c).surjective D
  obtain ⟨L,e⟩ := all_classes (along (jointAddition c) a)
  have k (z : Pic c) : familyValue c (JObj c) L.toModule L.rank (namedPoint c z) =
      translateClass c z (jacIndex c a) := by
    rw [← index_family, L.recover, e, along_comp]
    unfold sliceAt
    rw [sum_translate,index_translate]
  exact ⟨JObj c,jo_smooth c,jo_proper c,jo_geo c,L.toModule,L.rank,_,_,k x,k y⟩

theorem translate_algebraic (D : PicJ c) (x : Pic c) :
    translateClass c x D - D ∈ algebraicSubgroup c := by
  apply AddSubgroup.subset_closure
  exact ⟨_,_,translated_family c D x 0,by rw [translate_zero]⟩

theorem degree_invariant (D : PicJ c) (x : Pic c) :
    degreeOn c (translateClass c x D) = degreeOn c D := by
  have h := algebraic_degree c (translate_algebraic c D x)
  rwa [map_sub,sub_eq_zero] at h

theorem all_square (D : PicJ c) (x y : Pic c) :
    translateClass c x D + translateClass c y D = translateClass c (x+y) D + D := by
  have i := translate_algebraic c D y
  rw [algebraic_flat] at i
  have e := flat_homogeneous c i x
  rw [map_sub,translate_add] at e
  rw [sub_eq_sub_iff_add_eq_add] at e
  rw [e]
  exact add_comm _ _

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.degree_invariant
#print axioms ThetaSquare.Quintic.all_square
