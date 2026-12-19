import ModuleMaps

/-! Local coordinates for an actual module on a scheme. -/
noncomputable section
open CategoryTheory TopologicalSpace Opposite AlgebraicGeometry
namespace ThetaSquare

variable {X : Scheme.{0}} (M N : X.Modules) (W : X.Opens)

/-- A linear change of coordinates on all opens contained in W. -/
structure LocalIso where
  app : ∀ U : X.Opens, U ≤ W →
    (M.val.obj (op U) : Type) ≃ₗ[X.ringCatSheaf.obj.obj (op U)] (N.val.obj (op U) : Type)
  natural : ∀ {U V} (i : V ≤ U) (h : U ≤ W) (s : M.val.obj (op U)),
    app V (i.trans h) (M.val.map (homOfLE i).op s) =
      N.val.map (homOfLE i).op (app U h s)

abbrev trivial (X : Scheme.{0}) : X.Modules := SheafOfModules.unit X.ringCatSheaf

variable {M N W}

def LocalIso.restrict (e : LocalIso M N W) :
    M.restrict W.ι ≅ N.restrict W.ι := by
  have sub (V : W.toScheme.Opens) : W.ι ''ᵁ V ≤ W := by
    rintro p ⟨q,_,rfl⟩
    exact q.property
  refine (SheafOfModules.fullyFaithfulForget _).preimageIso <|
    PresheafOfModules.isoMk (fun V => ?_) ?_
  · refine ModuleCat.isoMk
      (AddEquiv.toAddCommGrpIso (e.app _ (sub V.unop)).toAddEquiv) ?_
    intro r
    apply ConcreteCategory.hom_ext
    intro s
    exact ((e.app _ (sub V.unop)).map_smul ((W.ι.appIso V.unop).inv r) s).symm
  · intro U V i
    apply ModuleCat.hom_ext
    apply LinearMap.ext
    exact e.natural (W.ι.opensFunctor.map i.unop).le (sub U.unop)

def RankOne (M : X.Modules) : Prop :=
  ∀ p : X, ∃ W : X.Opens, p ∈ W ∧
    Nonempty (M.restrict W.ι ≅ trivial W.toScheme)

theorem rankOne_of_local (h : ∀ p : X, ∃ W : X.Opens, p ∈ W ∧
    Nonempty (LocalIso M (trivial X) W)) : RankOne M := by
  intro p
  obtain ⟨W,hW,⟨e⟩⟩ := h p
  exact ⟨W,hW,⟨e.restrict ≪≫ Scheme.Modules.restrictUnitIso W.ι⟩⟩

end ThetaSquare
