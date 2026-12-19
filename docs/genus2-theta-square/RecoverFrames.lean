import ModuleFrame
noncomputable section
open CategoryTheory TopologicalSpace Opposite AlgebraicGeometry
namespace ThetaSquare

namespace LocalIso
variable {X : Scheme.{0}} {M N P : X.Modules} {W : X.Opens}

def symm (e : LocalIso M N W) : LocalIso N M W where
  app U h := (e.app U h).symm
  natural i h s := by
    apply (e.app _ (i.trans h)).injective
    exact ((e.app _ (i.trans h)).apply_symm_apply _).trans
      ((e.natural i h ((e.app _ h).symm s)).trans
        (congrArg (fun t => N.val.map (homOfLE i).op t)
          ((e.app _ h).apply_symm_apply s))).symm

def trans (e : LocalIso M N W) (f : LocalIso N P W) : LocalIso M P W where
  app U h := (e.app U h).trans (f.app U h)
  natural i h s := by
    exact (congrArg (f.app _ (i.trans h)) (e.natural i h s)).trans
      (f.natural i h (e.app _ h s))

def ofHom (f : M ⟶ N)
    (h : ∀ U : X.Opens, U ≤ W → Function.Bijective (f.val.app (op U)).hom) :
    LocalIso M N W where
  app U i := LinearEquiv.ofBijective _ (h U i)
  natural i _ s := PresheafOfModules.naturality_apply f.val (homOfLE i).op s

def global (e : M ≅ N) (W : X.Opens) : LocalIso M N W :=
  ofHom e.hom (fun U _ => by
    let a := (Scheme.Modules.toPresheafOfModules X).mapIso e
    let b : M.val.obj (op U) ≅ N.val.obj (op U) :=
      ⟨a.hom.app (op U),a.inv.app (op U),
        congrArg (fun f => PresheafOfModules.Hom.app f (op U)) a.hom_inv_id,
        congrArg (fun f => PresheafOfModules.Hom.app f (op U)) a.inv_hom_id⟩
    exact (show (M.val.obj (op U) : Type) ≃ (N.val.obj (op U) : Type) from
      { toFun := b.hom.hom
        invFun := b.inv.hom
        left_inv := fun s => congrArg (fun f => ModuleCat.Hom.hom f s) b.hom_inv_id
        right_inv := fun s => congrArg (fun f => ModuleCat.Hom.hom f s) b.inv_hom_id }).bijective)

theorem id_bijective (M : X.Modules) (U V : X.Opens) (i : V ≤ U) (h : V = U) :
    Function.Bijective (M.val.map (homOfLE i).op).hom := by
  subst V
  change Function.Bijective (M.val.map (𝟙 (op U))).hom
  rw [PresheafOfModules.map_id]
  exact Function.bijective_id

def adj (M : X.Modules) (W : X.Opens) :
    LocalIso M ((Scheme.Modules.pushforward W.ι).obj (M.restrict W.ι)) W :=
  ofHom ((Scheme.Modules.restrictAdjunction W.ι).unit.app M) (fun U h =>
    id_bijective M U _ (W.ι.image_preimage_le U) (by
      rw [Scheme.Hom.image_preimage_eq_opensRange_inf,W.opensRange_ι,inf_eq_right.mpr h]))

def ofRestriction (e : M.restrict W.ι ≅ N.restrict W.ι) : LocalIso M N W :=
  (adj M W).trans ((global ((Scheme.Modules.pushforward W.ι).mapIso e) W).trans (adj N W).symm)

end LocalIso

theorem rankOne_iff {X : Scheme.{0}} (M : X.Modules) : RankOne M ↔
    ∀ p : X, ∃ W : X.Opens, p ∈ W ∧ Nonempty (LocalIso M (trivial X) W) := by
  refine ⟨?_,rankOne_of_local⟩
  intro h p
  obtain ⟨W,hW,⟨e⟩⟩ := h p
  exact ⟨W,hW,⟨LocalIso.ofRestriction (e ≪≫ (Scheme.Modules.restrictUnitIso W.ι).symm)⟩⟩

end ThetaSquare
#print axioms ThetaSquare.rankOne_iff
