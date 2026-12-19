import FamilyGlue
import BranchWindows
import RationalGluing

/-! Recover coefficients on any overlap in the same field of rational functions. -/
noncomputable section
open Filter Topology TopologicalSpace AlgebraicGeometry CategoryTheory ThetaSquare.Affine
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K) [CharZero K] [IsAlgClosed K]
attribute [local instance] jacTopology datumTopology
open ThetaSquare.Projective MvPolynomial
attribute [local instance] MvPolynomial.gradedAlgebra

def readSurface (V : (jacScheme c).Opens) (p : V) : Γ(V.toScheme, ⊤) →+* Mer c :=
  Functions.valueAt (X := SurfaceCat c) (surfaceRing c) (genericJ c) (affine_surface c) V p

theorem readSurface_inj (V : (jacScheme c).Opens) (p : V) :
    Function.Injective (readSurface c V p) :=
  Functions.value_inj (X := SurfaceCat c) (surfaceRing c) (genericJ c) (affine_surface c) V p

theorem readSurface_coeff (b : Pic c) (V : (jacScheme c).Opens) (i : V ≤ jacOpen c b)
    (p : V) (a : datumRing c) :
    readSurface c V p (coefficients (jacWindow c b) i a) = embedAt c b a := by
  let := chartAlgebra c b
  let := chart_fraction_field c b
  exact Functions.coefficient_value (X := SurfaceCat c) (surfaceRing c) (genericJ c)
    (affine_surface c) (jacOpen c b) (surface_embedding c b).isEmbedding.toHomeomorph
    (surface_chart_ring c b) V i p a

theorem generic_mem (b : Pic c) : (genericJ c).pt ∈ jacOpen c b :=
  (genericJ c).common (jacOpen c b) ((surface_embedding c b).isEmbedding.toHomeomorph ⊥)

theorem jac_agree {ι : Type} (b d : Pic c) (u v : MvPolynomial ι K →+* datumRing c) (i j : ι)
    (hi : u (X i) = 1) (hj : v (X j) = 1)
    (hc : ∀ x : K, embedAt c b (u (C x)) = embedAt c d (v (C x)))
    (hw : ∀ t, embedAt c b (u (X t)) = embedAt c d (v (X t)) * embedAt c b (u (X j))) :
    (jacScheme c).homOfLE (show jacOpen c b ⊓ jacOpen c d ≤ jacOpen c b from inf_le_left) ≫
        mapChart (jacWindow c b) u i hi =
      (jacScheme c).homOfLE (show jacOpen c b ⊓ jacOpen c d ≤ jacOpen c d from inf_le_right) ≫
        mapChart (jacWindow c d) v j hj := by
  let p : ↥(jacOpen c b ⊓ jacOpen c d) := ⟨(genericJ c).pt,generic_mem c b,generic_mem c d⟩
  exact rational_agreement (jacWindow c b) (jacWindow c d) u v i j hi hj
    (readSurface c _ p) (readSurface_inj c _ p)
    (embedAt c b).toRingHom (embedAt c d).toRingHom
    (readSurface_coeff c b _ inf_le_left p) (readSurface_coeff c d _ inf_le_right p) hc hw

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.jac_agree
