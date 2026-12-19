import CartierRank
import TensorUniversal
import VectorTensor

/-! The tensor product on the surface is multiplication of fractional sections. -/
noncomputable section
open Filter Topology TopologicalSpace AlgebraicGeometry CategoryTheory ThetaSquare.Affine
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K) [CharZero K] [IsAlgClosed K]
attribute [local instance] jacTopology datumTopology
open Opposite ThetaSquare.Functions
variable (D E : Cartier c)

theorem closed_surface :
    closedRes (X := SurfaceCat c) (surfaceRing c) (surfaceSections c D) :=
  fun i s => ⟨fun _ _ => s.property.1 _ _,fun z hz => s.property.2 z (i hz)⟩

def cartierPair : ModuleData.Pairing (surfaceData c D) (surfaceData c E)
    (surfaceData c (D*E)) :=
  vectorPair (X := SurfaceCat c) (surfaceRing c) (surfaceSections c D)
    (surfaceSections c E) (surfaceSections c (D*E))
    (closed_surface c D) (closed_surface c E) (closed_surface c (D*E))
    (fun _ s t => ⟨fun p q => congrArg₂ (· * ·) (s.property.1 p q) (t.property.1 p q),
      fun z hz => cartierGerm_times c (s.property.2 z hz) (t.property.2 z hz)⟩)

theorem cartier_basis (p : Surface c) (V : JOpen c) (i : V ≤ frameOpen c D p) :
    (cartierPair c D E).BasisAt V := by
  let m : surfaceSections c D V :=
    ⟨fun _ => frameScalar c D p,fun _ _ => rfl,fun z hz => by
      rw [cartierGerm,mul_comm]
      exact (frame_unit c D p z (i hz)).2.1⟩
  refine ⟨m,?_,(onSections c E (D*E) (frameScalar c D p) (frame_ne c D p) V
    (fun z hz => frame_change c D p E z (i hz))).bijective⟩
  intro s
  let a := (frameData c D p).app V i
  obtain ⟨r,e⟩ := a.surjective s
  refine ⟨r,?_⟩
  apply Eq.trans _ e
  apply Subtype.ext
  funext q
  exact mul_comm _ (frameScalar c D p)

def cartierCover : (cartierPair c D E).Cover where
  chart := frameOpen c D
  center := frame_center c D
  basis := cartier_basis c D E

theorem cartierTensor :
    IsTensor (cartierModule c D) (cartierModule c E) (cartierModule c (D*E))
      (cartierPair c D E) :=
  tensor_of_cover (M := cartierModule c D) (N := cartierModule c E)
    (L := cartierModule c (D*E)) (cartierPair c D E) (cartierCover c D E)

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.cartierTensor
