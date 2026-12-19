import ClassicPicard
import JacobianProperty
import RiemannRoch
import SheafTensor
import SurfaceClasses

/-! Point-line classes, affine ideal classes and surface Cartier classes. -/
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

def curveIndex : Classes (CObj c) ≃+ Pic c × ℤ := by
  let e := Fiber.comparison (CObj c)
  refine { e.symm.trans (lineClasses c) with map_add' := ?_ }
  intro x y
  obtain ⟨L,rfl⟩ := all_classes x
  obtain ⟨M,rfl⟩ := all_classes y
  let T := Sections.tensor L.toModule M.toModule
  let t := Sections.tensor_rank L.rank M.rank T
  have l : e.symm L.cl = lineClass L.toModule L.rank := e.symm_apply_eq.mpr L.recover.symm
  have m : e.symm M.cl = lineClass M.toModule M.rank := e.symm_apply_eq.mpr M.recover.symm
  have a : e.symm (L.cl + M.cl) = lineClass _ t := by
    apply e.symm_apply_eq.mpr
    exact (congrArg₂ (· + ·) L.recover.symm M.recover.symm).trans
      (Fiber.class_tensor L.rank M.rank T).symm
  change lineClasses c (e.symm _) = lineClasses c (e.symm _) + lineClasses c (e.symm _)
  rw [a,l,m]
  exact class_tensor c _ _ _ L.rank M.rank t T.pair T.universal

def jacIndex : Classes (JObj c) ≃+ PicJ c := by
  let e := Fiber.comparison (JObj c)
  refine { e.symm.trans (surfaceClasses c) with map_add' := ?_ }
  intro x y
  obtain ⟨L,rfl⟩ := all_classes x
  obtain ⟨M,rfl⟩ := all_classes y
  let T := Sections.tensor L.toModule M.toModule
  obtain ⟨t,r⟩ := tensor_law c _ _ L.rank M.rank T
  have l : e.symm L.cl = lineClass L.toModule L.rank := e.symm_apply_eq.mpr L.recover.symm
  have m : e.symm M.cl = lineClass M.toModule M.rank := e.symm_apply_eq.mpr M.recover.symm
  have a : e.symm (L.cl + M.cl) = lineClass _ t := by
    apply e.symm_apply_eq.mpr
    exact (congrArg₂ (· + ·) L.recover.symm M.recover.symm).trans
      (Fiber.class_tensor L.rank M.rank T).symm
  change surfaceClasses c (e.symm _) = surfaceClasses c (e.symm _) + surfaceClasses c (e.symm _)
  rw [a,l,m]
  exact r

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.curveIndex
#print axioms ThetaSquare.Quintic.jacIndex
