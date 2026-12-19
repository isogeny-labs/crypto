import FamilyComponent
import HomogeneousLines
import GeometricData

/-! Identify the subgroup in the surface construction by connectedness,
by algebraic equivalence and by translation invariance of scheme lines. -/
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
attribute [local instance] familyTopology
open Scheme.Modules

theorem realized_component :
    connectedComponent (0 : PicJ c) = ((geometricData c).picZero : Set (PicJ c)) ∧
    (geometricData c).picZero = algebraicSubgroup c ∧
    (geometricData c).picZero = homogeneous c :=
  ⟨family_component c,(algebraic_flat c).symm,
    ((homogeneous_algebraic c).trans (algebraic_flat c)).symm⟩

variable (L : (jacScheme c).Modules) (m : RankOne L)

theorem component_iff :
    surfaceClasses c (lineClass L m) ∈ connectedComponent (0 : PicJ c) ↔
    ∀ p : KPoints c, Nonempty ((pointPull c p).obj L ≅ L) := by
  rw [(realized_component c).1,(realized_component c).2.2,SetLike.mem_coe,homogeneous_module]
  constructor
  · intro h p
    rw [pointPull_eq]
    exact h _
  · intro h x
    have t := h (pointGroup c x)
    rwa [pointPull_eq,AddEquiv.symm_apply_apply] at t

theorem component_family :
    surfaceClasses c (lineClass L m) ∈ connectedComponent (0 : PicJ c) ↔
    ∃! x : Pic c, Nonempty (L ≅ (pullback (atClass c x).left).obj (differenceFamily c)) := by
  rw [(realized_component c).1,(realized_component c).2.1,SetLike.mem_coe,algebraic_iff]
  apply existsUnique_congr
  intro x
  rw [eq_comm,← family_class]
  exact (surfaceClasses c).injective.eq_iff.trans (lineClass_eq _ _ _ _)

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.realized_component
#print axioms ThetaSquare.Quintic.component_iff
#print axioms ThetaSquare.Quintic.component_family
