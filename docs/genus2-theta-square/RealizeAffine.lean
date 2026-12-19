import SpecValues

/-! Global coordinates give an actual arrow to the affine scheme over K. -/
noncomputable section
open Filter Topology TopologicalSpace AlgebraicGeometry CategoryTheory
namespace ThetaSquare.Geometric
variable {K : Type} [Field K] {X Y Z : Scheme.{0}}
variable (k : X ⟶ Spec (CommRingCat.of K)) (l : Y ⟶ Spec (CommRingCat.of K))
open ThetaSquare.Affine
variable {T : Type} (A : Coord K T) (F : Point k → T)
  (h : ∀ a : A, (fun p => a.val (F p)) ∈ functions k)
  [IsAlgClosed K] [LocallyOfFiniteType k] [AlgebraicGeometry.IsReduced X]

def representative (a : A) : Γ(X, ⊤) :=
  Classical.choose (show ∃ s, ∀ p, value k p s = a.val (F p) from h a)

omit [IsAlgClosed K] [LocallyOfFiniteType k] [AlgebraicGeometry.IsReduced X] in
theorem repr_value (a : A) (p : Point k) :
    value k p (representative k A F h a) = a.val (F p) :=
  Classical.choose_spec (show ∃ s, ∀ q, value k q s = a.val (F q) from h a) p

def makeRingHom : A →+* Γ(X, ⊤) where
  toFun := representative k A F h
  map_zero' := value_ext k fun p => by rw [repr_value,map_zero]; rfl
  map_one' := value_ext k fun p => by rw [repr_value,map_one]; rfl
  map_add' a b := value_ext k fun p => by rw [map_add,repr_value,repr_value,repr_value]; rfl
  map_mul' a b := value_ext k fun p => by rw [map_mul,repr_value,repr_value,repr_value]; rfl

include h in
theorem realize_affine : Regular k (toField K A) (evaluated A ∘ F) := by
  let φ := CommRingCat.ofHom (makeRingHom k A F h)
  refine ⟨X.toSpecΓ ≫ Spec.map φ,?_,?_⟩
  · have e : CommRingCat.ofHom (algebraMap K A) ≫ φ =
        (Scheme.ΓSpecIso (CommRingCat.of K)).inv ≫ k.appTop := by
      apply CommRingCat.hom_ext
      exact RingHom.ext fun r => value_ext k fun p =>
        (repr_value k A F h (algebraMap K A r) p).trans (value_scalar k p r).symm
    unfold toField
    rw [Category.assoc,← Spec.map_comp,e,Spec.map_comp,← Category.assoc,
      ← Scheme.toSpecΓ_naturality,Category.assoc,toSpecΓ_SpecMap_ΓSpecIso_inv,Category.comp_id]
  intro p
  have e : φ ≫ p.val.appTop =
      CommRingCat.ofHom (atPoint A (F p)).toRingHom ≫ (Scheme.ΓSpecIso (CommRingCat.of K)).inv := by
    apply (cancel_mono (Scheme.ΓSpecIso (CommRingCat.of K)).hom).mp
    rw [Category.assoc,Category.assoc,Iso.inv_hom_id,Category.comp_id]
    exact CommRingCat.hom_ext (RingHom.ext fun a => repr_value k A F h a p)
  rw [← Category.assoc,Scheme.toSpecΓ_naturality,Category.assoc,← Spec.map_comp,e,
    Spec.map_comp,← Category.assoc,toSpecΓ_SpecMap_ΓSpecIso_inv,Category.id_comp]
  rfl

end ThetaSquare.Geometric
#print axioms ThetaSquare.Geometric.realize_affine
