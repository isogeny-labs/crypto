import ProperPoints
import OpenValues

/-! Reconstruct a field point in an affine open from its values on
sections. A morphism between reduced finite type sources over K can
be checked over K on these same points. -/
noncomputable section
open Filter Topology TopologicalSpace AlgebraicGeometry CategoryTheory
open MonoidalCategory CartesianMonoidalCategory SemiCartesianMonoidalCategory
open scoped MonoidalCategory MonObj
open ThetaSquare.Geometric
namespace ThetaSquare.Quintic.KPoints
variable {K : Type} [Field K] {S T A B : OverK K}
attribute [local instance] fieldTopology
variable {p : FieldPoint S} {F : FieldPoint S → FieldPoint T} {G : FieldPoint S → FieldPoint A}

theorem spec_on_open {U : S.left.Opens} (p : FieldPoint (sub S U)) :
    p.left ≫ U.toSpecΓ = Spec.map
      (CommRingCat.ofHom (openValue S.hom (toPoint S (p ≫ inc S U)) (mem_inc p))) := by
  erw [Scheme.Opens.toSpecΓ,← Category.assoc,Scheme.toSpecΓ_naturality,Category.assoc,
    ← Spec.map_comp]
  change (Spec (CommRingCat.of K)).isoSpec.hom ≫ _ = _
  erw [Scheme.isoSpec_Spec_hom,← Spec.map_comp]
  apply congrArg Spec.map
  change U.topIso.inv ≫ p.left.appTop ≫ _ =
      (p.left ≫ U.ι).appLE U ⊤ _ ≫ _
  have e : ⊤ ≤ U.ι ⁻¹ᵁ U := U.ι_preimage_self.ge
  have i : ⊤ ≤ p.left ⁻¹ᵁ (⊤ : U.toScheme.Opens) := le_rfl
  have a : U.topIso.inv = U.ι.appLE U ⊤ e := by rw [Scheme.Opens.ι_appLE]; rfl
  rw [a,show p.left.appTop = p.left.appLE ⊤ ⊤ i from p.left.appLE_eq_app.symm]
  exact Scheme.Hom.appLE_comp_appLE_assoc (show Spec (CommRingCat.of K) ⟶ U.toScheme from p.left)
    U.ι U ⊤ ⊤ e i _

theorem from_values {U : S.left.Opens} (u : IsAffineOpen U) (h : atPoint p ∈ U) :
    Spec.map (CommRingCat.ofHom (openValue S.hom (toPoint S p) h)) ≫ u.fromSpec = p.left := by
  obtain ⟨t,rfl⟩ := exists_lift h
  erw [← spec_on_open,Category.assoc,u.toSpecΓ_fromSpec]
  rfl

theorem same_on_affine {U : S.left.Opens} (u : IsAffineOpen U)
    {q : FieldPoint S} (h : atPoint p ∈ U) (j : atPoint q ∈ U)
    (e : ∀ s : Γ(S.left, U),
      openValue S.hom (toPoint S p) h s = openValue S.hom (toPoint S q) j s) : p = q := by
  have a := RingHom.ext e
  apply Over.OverMorphism.ext
  rw [← from_values u h,← from_values u j,a]

theorem over_of_points [IsAlgClosed K] [LocallyOfFiniteType S.hom]
    [AlgebraicGeometry.IsReduced S.left] (f : S.left ⟶ T.left)
    (e : ∀ p : FieldPoint S, p.left ≫ f = (F p).left) : f ≫ T.hom = S.hom := by
  apply ext_of_isAffine
  apply CommRingCat.hom_ext
  apply RingHom.ext
  intro x
  apply value_ext S.hom
  intro p
  let q := (toPoint S).symm p
  have a : q.left ≫ f ≫ T.hom = q.left ≫ S.hom := by
    rw [← Category.assoc,e,Over.w,Over.w]
  have w := congrArg Scheme.Hom.appTop a
  rw [Scheme.Hom.comp_appTop,Scheme.Hom.comp_appTop q.left] at w
  exact ConcreteCategory.congr_hom (congrArg
    (· ≫ (Scheme.ΓSpecIso (CommRingCat.of K)).hom) w) x

end ThetaSquare.Quintic.KPoints
#print axioms ThetaSquare.Quintic.KPoints.from_values
