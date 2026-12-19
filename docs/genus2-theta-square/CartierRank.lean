import CartierFrame

/-! Each Cartier module is a line bundle, including at the nonclosed points. -/
noncomputable section
open Filter Topology TopologicalSpace AlgebraicGeometry CategoryTheory ThetaSquare.Affine
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K) [CharZero K] [IsAlgClosed K]
attribute [local instance] jacTopology datumTopology
open Opposite ThetaSquare.Functions
variable (D : Cartier c)

theorem generator_change (p : Surface c) (z : Pic c) (hz : classicalPoint c z ∈ frameOpen c D p)
    (r : Mer c) : cartierGerm c 1 z r ↔ cartierGerm c D z (frameScalar c D p*r) := by
  simpa only [mul_one] using frame_change c D p 1 z hz r

def frameData (p : Surface c) :
    ModuleData.LocalChange
      (ModuleData.ofPresheaf (PresheafOfModules.unit
        (presheaf (X := SurfaceCat c) (surfaceRing c) ⋙ forget₂ CommRingCat RingCat)))
      (surfaceData c D) (frameOpen c D p) where
  app U i := (surfaceUnit c U).trans (onSections c 1 D (frameScalar c D p)
    (frame_ne c D p) U (fun z hz => generator_change c D p z (i hz)))
  add U i s t := by
    apply Subtype.ext
    funext q
    exact mul_add (frameScalar c D p) _ _
  smul U i r s := by
    apply Subtype.ext
    funext q
    exact mul_left_comm (frameScalar c D p) _ _
  natural _ _ _ := rfl

def frameIsoJ (p : Surface c) :
    LocalIso (trivial (jacScheme c)) (cartierModule c D) (frameOpen c D p) :=
  ModuleData.asLocal _ _ (frameData c D p)

theorem cartierRank : RankOne (cartierModule c D) := by
  apply rankOne_of_local
  exact fun p => ⟨frameOpen c D p,frame_center c D p,⟨(frameIsoJ c D p).symm⟩⟩

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.cartierRank
