import RegularForms
import ChartSections

/-! The sheaf O(2W) represents relative derivations of the full
structure sheaf of the smooth projective quintic. -/
noncomputable section
open Polynomial AlgebraicGeometry TopologicalSpace CategoryTheory Opposite ThetaSquare.Functions
namespace ThetaSquare.Quintic
open ThetaSquare.Sections
variable {K : Type} [Field K] (c : Model K)
attribute [local instance] placeTopology secondAlgebra
namespace FormChart
variable {U : (scheme c).Opens} (B : FormChart c U)

def generator : Sections.Sec (forms c) U :=
  (localGenerator c (canonicalPatch c) U B.frame B.test).app U le_rfl (1 : Sections.Ring U)

theorem generator_basis : Basis (forms c) U (B.generator c) :=
  basis_local (localGenerator c (canonicalPatch c) U B.frame B.test) (unit_basis U)

variable [CharZero K] [IsAlgClosed K]

theorem coefficient (z : Plane.A B.f) :
    (differential c).app U (B.ringMap c z) =
      B.ringMap c (Plane.slope B.f z) • B.generator c := by
  apply form_ext
  intro x
  change diff c (B.p z) = B.p (Plane.slope B.f z) * (B.frame.val * 1)
  rw [mul_one,B.scaled]

include B in
theorem represents : (differential c).LocalUniversal U := by
  apply RelativeD.plane (differential c) B.f (B.ringMap c) (B.generator c) (B.ring_constant c)
    (B.generator_basis c) B.coprime (B.fractions c)
  · rw [B.coefficient,Plane.slope_x]
  · rw [B.coefficient,Plane.slope_y]

end FormChart

theorem canonical_universal [CharZero K] [IsAlgClosed K] : (differential c).Universal := by
  apply RelativeD.universal_of_local
  intro x
  obtain ⟨_,h,⟨B⟩⟩ := form_cover c x
  exact ⟨_,h,B.represents c⟩

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.canonical_universal
