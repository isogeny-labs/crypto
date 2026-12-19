import NormalizedFamily

/-! Algebraically trivial classes have degree zero on the curve and
constant restriction on all of its translates. -/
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

def constantRestriction : AddSubgroup (PicJ c) where
  carrier := {D | degreeOn c D = 0 ∧
    ∀ z : Pic c, abelPull c (translateClass c z D) = abelPull c D}
  zero_mem' := ⟨map_zero _,fun z => by rw [map_zero]⟩
  add_mem' := by
    rintro a b ⟨i,h⟩ ⟨j,k⟩
    exact ⟨by rw [map_add,i,j,zero_add],fun z => by rw [map_add,map_add,h,k,map_add]⟩
  neg_mem' := by
    rintro a ⟨i,h⟩
    exact ⟨by rw [map_neg,i,neg_zero],fun z => by rw [map_neg,map_neg,h,map_neg]⟩

theorem algebraic_restriction : algebraicSubgroup c ≤ constantRestriction c := by
  apply (AddSubgroup.closure_le _).mpr
  rintro _ ⟨A,B,⟨T,m,p,g,L,l,x,y,rfl,rfl⟩,rfl⟩
  let D := Fiber.cls (S := JObj c ⊗ T) l
  have e : jacIndex c (along (sliceAt x) (basedFamily D y)) =
      familyValue c T L l x - familyValue c T L l y := by
    erw [based_slice,map_sub (jacIndex c)]
    exact congrArg₂ (· - ·) (index_family c L l x) (index_family c L l y)
  rw [← e]
  exact ⟨invariant_degree c D x y,invariant_restriction c D x y⟩

theorem algebraic_degree {D : PicJ c} (h : D ∈ algebraicSubgroup c) : degreeOn c D = 0 :=
  (algebraic_restriction c h).1

theorem algebraic_shift {D : PicJ c} (h : D ∈ algebraicSubgroup c) (z : Pic c) :
    abelPull c (translateClass c z D) = abelPull c D :=
  (algebraic_restriction c h).2 z

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.algebraic_restriction
#print axioms ThetaSquare.Quintic.algebraic_degree
#print axioms ThetaSquare.Quintic.algebraic_shift
