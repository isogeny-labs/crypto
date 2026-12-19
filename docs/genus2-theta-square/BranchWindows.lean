import SurfaceBase
import SurfaceCompact
import SchemeDimension
import BranchPair
import Mathlib.AlgebraicGeometry.Morphisms.QuasiSeparated

/-! A cover by four translated spectra over the given base field. -/
noncomputable section
open Filter Topology TopologicalSpace AlgebraicGeometry CategoryTheory ThetaSquare.Affine
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K) [CharZero K] [IsAlgClosed K]
attribute [local instance] jacTopology datumTopology

theorem four_windows (B : BranchPair c) :
    ⨆ i, jacOpen c (center4 c B i) = ⊤ := by
  apply top_unique
  intro p _
  obtain ⟨z,u⟩ := (show Surface c from p).irr.nonempty
  obtain ⟨i,k⟩ := center4_cover c B z
  have m : p ∈ jacOpen c (center4 c B i) := by
    change (show Surface c from p) ∈ Set.range (surfaceChart c (center4 c B i))
    rw [surface_range]
    exact ⟨z,u,k⟩
  exact (le_iSup (fun j => jacOpen c (center4 c B j)) i : jacOpen c (center4 c B i) ≤ _) m

theorem jac_quasiCompact : QuasiCompact (jacBase c) := by
  have : CompactSpace (jacScheme c) := compact_surface c
  exact quasiCompact_of_compactSpace (jacBase c)

theorem finite_type_surface :
    AlgebraicGeometry.IsIntegral (jacScheme c) ∧ topologicalKrullDim (jacScheme c) = 2 ∧
      LocallyOfFiniteType (jacBase c) ∧ QuasiCompact (jacBase c) :=
  ⟨integral_surface c,jac_dimension c,surface_finiteType c,jac_quasiCompact c⟩

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.four_windows
#print axioms ThetaSquare.Quintic.finite_type_surface
