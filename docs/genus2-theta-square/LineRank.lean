import LocalChange
import ModuleClass
noncomputable section
open AlgebraicGeometry TopologicalSpace CategoryTheory Opposite ThetaSquare.Functions
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K) (x : Patch c)

/-- Multiplication by a local generator, including the open at infinity. -/
def generatorData (W : Opens (curve c)) (u : (FF c)ˣ)
    (h : ∀ p ∈ W, ∀ f, germ c 0 p f ↔ germ c x p (u.val*f)) :
    ModuleData.LocalChange
      (ModuleData.ofPresheaf (PresheafOfModules.unit
        (presheaf (stalkRing c) ⋙ forget₂ CommRingCat RingCat))) (data c x) W where
  app U i := (unitEquiv c U).trans (transport c 0 x u U (fun p hp => h p (i hp)))
  add U i s t := by
    apply Subtype.ext
    funext p
    exact mul_add u.val _ _
  smul U i r s := by
    apply Subtype.ext
    funext p
    exact mul_left_comm u.val _ _
  natural _ _ _ := rfl

def localGenerator (W : Opens (curve c)) (u : (FF c)ˣ)
    (h : ∀ p ∈ W, ∀ f, germ c 0 p f ↔ germ c x p (u.val*f)) :
    LocalIso (trivial (scheme c)) (lineModule c x) W :=
  ModuleData.asLocal _ _ (generatorData c x W u h)

theorem lineRank : RankOne (lineModule c x) := by
  apply rankOne_of_local
  intro p
  obtain ⟨W,hp,u,h⟩ := trivialize c x p
  exact ⟨W,hp,⟨(localGenerator c x W u h).symm⟩⟩

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.lineRank
