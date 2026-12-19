import TensorGluing

/-! The universal property in the category of modules over a scheme. -/
noncomputable section
open AlgebraicGeometry TopologicalSpace CategoryTheory Opposite
namespace ThetaSquare.ModuleData
variable {X : TopCat.{0}} {O : TopCat.Presheaf RingCat X}
variable {M N L P : ModuleData O}

namespace Pairing
variable {b : Pairing M N L} (D : b.Cover) (g : Pairing M N P) (H : P.SheafCondition)

def liftHom : L.toPresheaf ⟶ P.toPresheaf where
  app U := ModuleCat.ofHom {
    toFun := lift D g H U.unop
    map_add' := lift_add D g H U.unop
    map_smul' := lift_smul D g H U.unop }
  naturality i := by
    apply ModuleCat.hom_ext
    apply LinearMap.ext
    exact restrict_lift D g H i.unop.le

theorem lift_unique (f : L.toPresheaf ⟶ P.toPresheaf)
    (hf : ∀ U s t, (f.app (op U)).hom (b.app U s t) = g.app U s t) :
    f = liftHom D g H := by
  apply PresheafOfModules.Hom.ext
  funext U
  apply ModuleCat.hom_ext
  apply LinearMap.ext
  intro (t : L.obj U.unop)
  refine D.ext U.unop _ _ (fun p => ?_) H
  let V := D.patches U.unop p
  let i : V ≤ U.unop := inf_le_left
  change P.res i ((f.app U).hom t) = P.res i (lift D g H U.unop t)
  have n : (f.app (op V)).hom (L.res i t) = P.res i ((f.app U).hom t) :=
    PresheafOfModules.naturality_apply f (homOfLE i).op t
  refine n.symm.trans (Eq.trans ?_ (restrict_lift D g H i t))
  obtain ⟨m,_,a⟩ := D.basis p V inf_le_right
  obtain ⟨z,hz⟩ := a.surjective (L.res i t)
  rw [← hz,hf,lift_pair]

end Pairing
end ThetaSquare.ModuleData

namespace ThetaSquare
open ModuleData
variable {X : Scheme.{0}} (M N L : X.Modules)

abbrev Bilinear := Pairing (ofPresheaf M.val) (ofPresheaf N.val) (ofPresheaf L.val)

/-- A tensor product represents natural bilinear families of maps into
every sheaf of modules over the scheme. -/
def IsTensor (b : Bilinear M N L) : Prop :=
  ∀ (P : X.Modules) (g : Bilinear M N P),
    ∃! f : L ⟶ P, ∀ U s t, (f.val.app (op U)).hom (b.app U s t) = g.app U s t

variable {M N L}

theorem tensor_of_cover (b : Bilinear M N L) (D : b.Cover) : IsTensor M N L b := by
  intro P g
  have H : (ofPresheaf P.val).SheafCondition := (ust P).property
  refine ⟨⟨Pairing.liftHom D g H⟩,Pairing.lift_pair D g H,?_⟩
  exact fun f hf => SheafOfModules.Hom.ext (Pairing.lift_unique D g H f.val hf)

end ThetaSquare
#print axioms ThetaSquare.tensor_of_cover
