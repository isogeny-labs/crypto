import PresheafTensor
import Mathlib.Algebra.Category.ModuleCat.Presheaf.Sheafification

/-! The sheafified sectionwise product represents the bilinear functor
for arbitrary modules on every scheme in the given universe. -/
noncomputable section
open AlgebraicGeometry TopologicalSpace CategoryTheory Opposite
open scoped TensorProduct
namespace ThetaSquare.Sections
variable {X : Scheme.{0}} (M N : X.Modules)

def associated (T : X.PresheafOfModules) : X.Modules :=
  (PresheafOfModules.sheafification (R := X.ringCatSheaf) (𝟙 _)).obj T

def associatedMaps (T : X.PresheafOfModules) (P : X.Modules) :
    (associated T ⟶ P) ≃ (T ⟶ P.val) :=
  PresheafOfModules.sheafificationHomEquiv (R := X.ringCatSheaf) (𝟙 _)

def insert (T : X.PresheafOfModules) : T ⟶ (associated T).val :=
  associatedMaps T _ (𝟙 _)

theorem associated_apply (T : X.PresheafOfModules) {P : X.Modules} (f : associated T ⟶ P)
    (V : X.Opens) (t : T.obj (op V)) :
    ((associatedMaps T P f).app (op V)).hom t =
      evalHom f V (((insert T).app (op V)).hom t) := rfl

def sheafPair : Bilinear M N (associated (sectionTensor M N)) where
  app V s t := ((insert (sectionTensor M N)).app (op V)).hom ((tensorPair M N).app V s t)
  addLeft V s t u := (congrArg ((insert _).app (op V)).hom ((tensorPair M N).addLeft V s t u)).trans
    (map_add _ _ _)
  addRight V s t u := (congrArg ((insert _).app (op V)).hom ((tensorPair M N).addRight V s t u)).trans
    (map_add _ _ _)
  smulLeft V r s t := (congrArg ((insert _).app (op V)).hom ((tensorPair M N).smulLeft V r s t)).trans
    (map_smul _ _ _)
  smulRight V r s t := (congrArg ((insert _).app (op V)).hom ((tensorPair M N).smulRight V r s t)).trans
    (map_smul _ _ _)
  natural i s t := (PresheafOfModules.naturality_apply (insert (sectionTensor M N))
    (homOfLE i).op ((tensorPair M N).app _ s t)).symm

theorem sheafTensor : IsTensor M N _ (sheafPair M N) := by
  intro P g
  let e := associatedMaps (sectionTensor M N) P
  obtain ⟨f,he⟩ := e.surjective (liftPresheaf g)
  have w (V : X.Opens) (s : M.val.obj (op V)) (t : N.val.obj (op V)) :
      evalHom f V ((sheafPair M N).app V s t) = g.app V s t := by
    refine (associated_apply (sectionTensor M N) f V ((tensorPair M N).app V s t)).symm.trans ?_
    exact (congrArg (fun k => (PresheafOfModules.Hom.app k (op V)).hom
      ((tensorPair M N).app V s t)) he).trans (tensor_lift_agree g V s t)
  refine ⟨f,w,?_⟩
  intro k hk
  apply e.injective
  apply tensor_map_ext
  intro V s t
  exact (associated_apply _ k V _).trans (((hk V s t).trans (w V s t).symm).trans
    (associated_apply _ f V _).symm)

def tensor (M N : X.Modules) : TensorObject M N :=
  ⟨_,sheafPair M N,sheafTensor M N⟩

end ThetaSquare.Sections
#print axioms ThetaSquare.Sections.sheafTensor
