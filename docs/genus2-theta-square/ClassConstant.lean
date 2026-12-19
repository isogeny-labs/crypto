import ClassTopology
import AffineProper

/-! A curve-class family contained in one affine chart is constant. -/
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
variable [Smooth T.hom] [IsProper T.hom] [GeometricallyIntegral T.hom]
variable (a : Classes (CObj c ⊗ T))

theorem class_constant {U : (JObj c).left.Opens} (u : IsAffineOpen U)
    (h : ∀ q, KPoints.atPoint (classMap c a q) ∈ U) (x y : FieldPoint T) :
    classMap c a x = classMap c a y := by
  have := base_integral T
  have r : IsClosed (Set.range (classMap c a)) := by
    rw [← Set.image_univ]
    exact classMap_closed c a _ isClosed_univ
  have f := finite_inside u r (by rintro _ ⟨q,rfl⟩; exact h q)
  have : T1Space (FieldPoint (JObj c)) := ⟨fun {p} => point_closed p⟩
  have g (p : FieldPoint T) : ∀ᶠ t in gen T, classMap c a t = classMap c a p := by
    let D := Set.range (classMap c a) \ {classMap c a p}
    have cl : IsClosed D := f.sdiff.isClosed
    have j : classMap c a p ∈ Dᶜ := fun e => e.2 rfl
    apply Eventually.filter_mono (KPoints.gen_le p)
    filter_upwards [(classMap_continuous c a).continuousAt (cl.isOpen_compl.eventually_mem j)]
      with t i
    exact by_contra fun n => i ⟨⟨t,rfl⟩,n⟩
  obtain ⟨_,b,d⟩ := ((g x).and (g y)).exists
  exact b.symm.trans d

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.class_constant
