import MoveSections
import CartierTransport
import ModuleSections

/-! Comparison with Mathlib pullback along the scheme automorphism. -/
noncomputable section
open Filter Topology TopologicalSpace AlgebraicGeometry CategoryTheory ThetaSquare.Affine
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K) [CharZero K] [IsAlgClosed K]
attribute [local instance] jacTopology datumTopology
open Opposite ThetaSquare.Functions
open Scheme.Modules

def inverseByPushforward {X Y : Scheme.{0}} (f : X ⟶ Y) [IsOpenImmersion f]
    (M : Y.Modules) (N : X.Modules) (e : M ≅ (pushforward f).obj N) :
    (pullback f).obj M ≅ N :=
  (pullback f).mapIso e ≪≫ asIso ((pullbackPushforwardAdjunction f).counit.app N)

namespace BiRegular
variable {t : Pic c ≃ₜ Pic c} (h : BiRegular c t) (D : Cartier c)

def pushData := ModuleData.ofPresheaf
  ((pushforward (h.iso c).hom).obj (cartierModule c (h.onData c D))).val

def moduleChange : ModuleData.Change (surfaceData c D) (h.pushData c D) where
  app U := h.moveSections c D U
  add U a b := by
    apply Subtype.ext
    funext p
    exact map_add (h.field c) _ _
  smul U a b := by
    apply Subtype.ext
    funext p
    exact map_mul (h.field c) _ _
  natural _ _ := rfl

def pushIso :
    cartierModule c D ≅ (pushforward (h.iso c).hom).obj (cartierModule c (h.onData c D)) :=
  Scheme.Modules.fullyFaithfulToPresheafOfModules.preimageIso (h.moduleChange c D).iso

def pullIso :
    (pullback (h.iso c).hom).obj (cartierModule c D) ≅ cartierModule c (h.onData c D) :=
  inverseByPushforward _ _ _ (h.pushIso c D)

end BiRegular
end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.BiRegular.pullIso
