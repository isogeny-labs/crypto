import SurfaceSections

/-! The fractional sections of O(D) are a module over the scheme structure sheaf. -/
noncomputable section
open Filter Topology TopologicalSpace AlgebraicGeometry CategoryTheory ThetaSquare.Affine
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K) [CharZero K] [IsAlgClosed K]
attribute [local instance] jacTopology datumTopology
open Opposite ThetaSquare.Functions
open TopCat TopCat.Presheaf

variable (D : Cartier c)

def divisorLocal : LocalPredicate (fun _ : SurfaceCat c => Mer c) where
  pred {U} f := f ∈ surfaceSections c D U
  res := fun i f h => ⟨fun _ _ => h.1 _ _,fun z hz => h.2 z (i.le hz)⟩
  locality := by
    intro U f h
    constructor
    · intro x y
      obtain ⟨V,hx,i,hi⟩ := h x
      obtain ⟨W,hy,j,hj⟩ := h y
      let η := genericJ c
      exact (hi.1 ⟨_,hx⟩ ⟨η.pt,η.common V ⟨_,hx⟩⟩).trans
        (hj.1 ⟨η.pt,η.common W ⟨_,hy⟩⟩ ⟨_,hy⟩)
    · intro z hz
      obtain ⟨V,hx,i,hi⟩ := h ⟨_,hz⟩
      exact hi.2 z hx

def surfacePresheaf : (jacScheme c).PresheafOfModules := (surfaceData c D).toPresheaf

def surfaceUnderlying :
    (surfacePresheaf c D).presheaf ⋙ forget Ab ≅ (subsheafToTypes (divisorLocal c D)).obj :=
  NatIso.ofComponents (fun _ => Iso.refl _) (by intros; rfl)

def cartierModule : (jacScheme c).Modules where
  val := surfacePresheaf c D
  isSheaf := (TopCat.Presheaf.isSheaf_iff_isSheaf_comp _ _).mpr
    (TopCat.Presheaf.isSheaf_of_iso (surfaceUnderlying c D).symm
      (subsheafToTypes (divisorLocal c D)).property)

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.cartierModule
