import ProjCoordinates
import Mathlib.AlgebraicGeometry.Morphisms.Finite

/-! Finite morphisms tested on affine charts of the target. -/
noncomputable section
open AlgebraicGeometry TopologicalSpace CategoryTheory Opposite
namespace ThetaSquare.Projective
variable {S T Z : Scheme.{0}} (m : S ⟶ T)

theorem local_finite (U : T.Opens) (j : Z ⟶ S) [IsOpenImmersion j]
    (a : Z ⟶ U.toScheme) [IsFinite a]
    (w : j ≫ m = a ≫ U.ι) (r : ∀ x, m x ∈ U → x ∈ Set.range j) :
    IsFinite (m ∣_ U) := by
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
  rw [← b.inv_hom_id_assoc (m ∣_ U),z]
  infer_instance

attribute [local instance] MvPolynomial.gradedAlgebra
open MvPolynomial
variable {ι K R : Type} [CommRing K] [CommRing R]

theorem proj_chart_finite {X : Scheme.{0}} (f : X ⟶ projectiveSpace ι K)
    (j : Spec (CommRingCat.of R) ⟶ X) [IsOpenImmersion j]
    (u : MvPolynomial ι K →+* R) (i : ι) (h : u (MvPolynomial.X i) = 1)
    (fin : (degreeZero (homogeneousSubmodule ι K) u
      (show IsUnit (u (MvPolynomial.X i)) by rw [h]; exact isUnit_one)).Finite)
    (e : j ≫ f = toProj (homogeneousSubmodule ι K) u (variable_deg K i) (by decide)
      (by rw [h]; exact isUnit_one))
    (r : ∀ p : X, f p ∈ Proj.basicOpen (homogeneousSubmodule ι K) (MvPolynomial.X i) →
      p ∈ Set.range j) :
    IsFinite (f ∣_ Proj.basicOpen (homogeneousSubmodule ι K) (MvPolynomial.X i)) := by
  let a := degreeZero (homogeneousSubmodule ι K) u
    (show IsUnit (u (MvPolynomial.X i)) by rw [h]; exact isUnit_one)
  let b := Proj.basicOpenIsoSpec (homogeneousSubmodule ι K) _ (variable_deg K i) (by decide)
  have : IsFinite (Spec.map (CommRingCat.ofHom a)) :=
    (IsFinite.SpecMap_iff _).mpr fin
  refine local_finite f _ j (Spec.map (CommRingCat.ofHom a) ≫ b.inv) ?_ r
  rw [Category.assoc,show b.inv ≫ _ = _ from Proj.basicOpenIsoSpec_inv_ι _ _ _ _]
  exact e

end ThetaSquare.Projective
