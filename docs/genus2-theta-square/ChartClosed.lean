import ProjCoordinates
import Mathlib.AlgebraicGeometry.Morphisms.ClosedImmersion

/-! Closed immersions tested on affine charts of the target. -/
noncomputable section
open AlgebraicGeometry TopologicalSpace CategoryTheory Opposite
namespace ThetaSquare.Projective
variable {S T Z : Scheme.{0}} (m : S ⟶ T)

theorem local_closed (U : T.Opens) (j : Z ⟶ S) [IsOpenImmersion j]
    (a : Z ⟶ U.toScheme) [IsClosedImmersion a]
    (w : j ≫ m = a ≫ U.ι) (r : ∀ x, m x ∈ U → x ∈ Set.range j) :
    IsClosedImmersion (m ∣_ U) := by
  have e : Set.range j = Set.range (m ⁻¹ᵁ U).ι := by
    rw [Scheme.Opens.range_ι]
    refine Set.Subset.antisymm ?_ (fun x hx => r x hx)
    rintro _ ⟨p,rfl⟩
    change m (j p) ∈ U
    rw [← Scheme.Hom.comp_apply,w]
    exact (a p).property
  let b := IsOpenImmersion.isoOfRangeEq j (m ⁻¹ᵁ U).ι e
  have z : b.hom ≫ m ∣_ U = a := by
    rw [← cancel_mono U.ι,Category.assoc,morphismRestrict_ι]
    exact (IsOpenImmersion.isoOfRangeEq_hom_fac_assoc _ _ e m).trans w
  rw [← MorphismProperty.cancel_left_of_respectsIso (P := @IsClosedImmersion) b.hom,z]
  infer_instance

theorem closed_by_target
    (h : ∀ y : T, ∃ U : T.Opens, y ∈ U ∧ IsClosedImmersion (m ∣_ U)) :
    IsClosedImmersion m := by
  choose V cover closed using h
  have top : iSup V = ⊤ := by
    apply top_unique
    intro y _
    exact (le_iSup V y : V y ≤ _) (cover y)
  exact IsZariskiLocalAtTarget.of_iSup_eq_top (P := @IsClosedImmersion) V top closed

theorem avoid_closed (U : T.Opens) (miss : ∀ p : S, m p ∉ U) :
    IsClosedImmersion (m ∣_ U) := by
  have : IsEmpty (m ⁻¹ᵁ U).toScheme := ⟨fun p => miss p.val p.property⟩
  infer_instance

attribute [local instance] MvPolynomial.gradedAlgebra
open MvPolynomial
variable {ι K R : Type} [CommRing K] [CommRing R]

theorem proj_chart_closed {X : Scheme.{0}} (f : X ⟶ projectiveSpace ι K)
    (j : Spec (CommRingCat.of R) ⟶ X) [IsOpenImmersion j]
    (u : MvPolynomial ι K →+* R) (i : ι) (h : u (MvPolynomial.X i) = 1)
    (sur : Function.Surjective (degreeZero (homogeneousSubmodule ι K) u
      (show IsUnit (u (MvPolynomial.X i)) by rw [h]; exact isUnit_one)))
    (e : j ≫ f = toProj (homogeneousSubmodule ι K) u (variable_deg K i) (by decide)
      (by rw [h]; exact isUnit_one))
    (r : ∀ p : X, f p ∈ Proj.basicOpen (homogeneousSubmodule ι K) (MvPolynomial.X i) →
      p ∈ Set.range j) :
    IsClosedImmersion (f ∣_ Proj.basicOpen (homogeneousSubmodule ι K) (MvPolynomial.X i)) := by
  let a := degreeZero (homogeneousSubmodule ι K) u
    (show IsUnit (u (MvPolynomial.X i)) by rw [h]; exact isUnit_one)
  let b := Proj.basicOpenIsoSpec (homogeneousSubmodule ι K) _ (variable_deg K i) (by decide)
  have : IsClosedImmersion (Spec.map (CommRingCat.ofHom a)) :=
    IsClosedImmersion.spec_of_surjective _ sur
  refine local_closed f _ j (Spec.map (CommRingCat.ofHom a) ≫ b.inv) ?_ r
  rw [Category.assoc,show b.inv ≫ _ = _ from Proj.basicOpenIsoSpec_inv_ι _ _ _ _]
  exact e

end ThetaSquare.Projective
