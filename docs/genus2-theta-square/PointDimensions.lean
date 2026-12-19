import PointPicard
import PairSections

/-! Dimensions of sections for point-line classes on the curve. -/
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

theorem index_curve (M : (scheme c).Modules) (m : RankOne M) :
    curveIndex c (Fiber.cls (S := CObj c) m) = invariant c M m :=
  congrArg (lineClasses c) ((Fiber.comparison (CObj c)).symm_apply_apply (lineClass M m))

theorem index_jac (M : (jacScheme c).Modules) (m : RankOne M) :
    jacIndex c (Fiber.cls (S := JObj c) m) = surfaceClasses c (lineClass M m) :=
  congrArg (surfaceClasses c) ((Fiber.comparison (JObj c)).symm_apply_apply (lineClass M m))

variable (L : PLine (CObj c))

def curveSections : (Hzero c L.toModule : Type) ≃ₗ[K] L.globals := by
  have e : scalar (baseMap c) = scalars c := scalar_pull (X := scheme c) (scalars c)
  exact (Fiber.globalEquiv L.rank (scalars c) (fun q r => by
    change value (baseMap c) _ (scalars c r) = _
    rw [← e]; exact value_scalar _ _ _)).trans (globalsIso L.recover.symm)

theorem curve_sections_finite : Module.Finite K L.globals := by
  have := finiteSections c L.toModule L.rank
  exact Module.Finite.equiv (curveSections c L)

def hZero := Module.finrank K L.globals

theorem index_realize : invariant c L.toModule L.rank = curveIndex c L.cl :=
  (index_curve c L.toModule L.rank).symm.trans (congrArg (curveIndex c) L.recover)

theorem hZero_formula (p q : Points c) (red : Reduced c p q) (d : ℤ)
    (h : curveIndex c L.cl = (-(abel c p + abel c q),d)) :
    hZero c L = bound (d-weight c p q) + bound (d+weight c p q-5) :=
  (curveSections c L).finrank_eq.symm.trans
    (globalDimension c L.toModule L.rank p q red d ((index_realize c L).trans h))

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.curve_sections_finite
#print axioms ThetaSquare.Quintic.hZero_formula
