import ScalarGerms
import SurfaceValues

/-! Compatibility of the chart topology and values with the K-points
of the projective scheme. -/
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

theorem point_named (z : Pic c) :
    KPoints.atPoint (namedPoint c z) = classicalPoint c z := rational_apply c z

theorem named_continuous : Continuous (namedPoint c) := by
  apply continuous_induced_rng.mpr
  rw [show KPoints.atPoint ∘ namedPoint c = classicalPoint c from funext (point_named c)]
  exact ZPoint.point_continuous

theorem class_continuous : Continuous (jClass c) := by
  apply continuous_iff_continuousAt.mpr
  intro p
  apply tendsto_def.mpr
  intro R hr
  obtain ⟨U,m,h⟩ := surface_neighborhood c (show ∀ᶠ z in 𝓝 (jClass c p), z ∈ R from hr)
  have t (q : FieldPoint (JObj c)) : KPoints.atPoint q = classicalPoint c (jClass c q) := by
    rw [← point_named,named_jClass]
  exact near_iff.mpr ⟨U,(t p).symm ▸ m,fun q i => h _ (by rwa [← t])⟩

def pointHomeo : Pic c ≃ₜ FieldPoint (JObj c) where
  toFun := namedPoint c
  invFun := jClass c
  left_inv := jClass_named c
  right_inv := named_jClass c
  continuous_toFun := named_continuous c
  continuous_invFun := class_continuous c

variable {z : Pic c} {r : Mer c} {f : Pic c → K}

theorem JRep.scalar (h : JRep c z r f) {p : FieldPoint (JObj c)} (e : jClass c p = z) :
    ScalarAt (fun t => f (jClass c t)) p := by
  obtain ⟨U,m,w⟩ := surface_neighborhood c (h.near c)
  let s := surfaceFunction c r (U := U) fun y i => (w y i).good c
  refine ⟨U,?_,s,?_⟩
  · rw [← named_jClass c p,e,point_named]
    exact m
  intro q
  obtain ⟨a,rfl⟩ := (pointHomeo c).surjective q
  change ∀ i : KPoints.atPoint (namedPoint c a) ∈ U, _ = f (jClass c (namedPoint c a))
  rw [jClass_named]
  intro i
  have u : classicalPoint c a ∈ U := by rwa [← point_named]
  exact jEval_rep c u s (w _ u)

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.JRep.scalar
