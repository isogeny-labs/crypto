import GlueTwo
import ProjCoordinates

noncomputable section
open AlgebraicGeometry TopologicalSpace CategoryTheory Opposite HomogeneousLocalization MvPolynomial
namespace ThetaSquare.Projective

variable {S : Scheme.{0}} {R B : Type} [CommRing R] [CommRing B]
  {U V : S.Opens}

def pull (i : S ⟶ Spec (CommRingCat.of R)) : R →+* Γ(S, ⊤) :=
  ((Scheme.ΓSpecIso (CommRingCat.of R)).inv ≫ i.appTop).hom

theorem pull_correct (i : S ⟶ Spec (CommRingCat.of R)) :
    S.toSpecΓ ≫ Spec.map (CommRingCat.ofHom (pull i)) = i := by
  change S.toSpecΓ ≫ Spec.map ((Scheme.ΓSpecIso _).inv ≫ i.appTop) = i
  rw [Spec.map_comp,← Category.assoc,← Scheme.toSpecΓ_naturality,Category.assoc,
    toSpecΓ_SpecMap_ΓSpecIso_inv,Category.comp_id]

def coefficients (e : Spec (CommRingCat.of R) ≅ U.toScheme) (w : V ≤ U) :
    R →+* Γ(V.toScheme, ⊤) :=
  pull (S.homOfLE w ≫ e.inv)

attribute [local instance] MvPolynomial.gradedAlgebra
variable {ι K : Type} [CommRing K]

def mapChart (e : Spec (CommRingCat.of R) ≅ U.toScheme) (u : MvPolynomial ι K →+* R)
    (i : ι) (h : u (X i) = 1) : U.toScheme ⟶ projectiveSpace ι K :=
  e.inv ≫ toProj (homogeneousSubmodule ι K) u (variable_deg K i) (by decide)
    (by rw [h]; exact isUnit_one)

theorem changeChart (e : Spec (CommRingCat.of R) ≅ U.toScheme)
    (u : MvPolynomial ι K →+* R) (i : ι) (h : u (X i) = 1) (w : V ≤ U) :
    S.homOfLE w ≫ mapChart e u i h =
      V.toScheme.toSpecΓ ≫ toProj (homogeneousSubmodule ι K) ((coefficients e w).comp u)
        (variable_deg K i) (by decide) ((show IsUnit (u (X i)) by rw [h]; exact isUnit_one).map (coefficients e w)) := by
  unfold mapChart
  rw [← Category.assoc,← pull_correct (S.homOfLE w ≫ e.inv),Category.assoc,
    changeRing]
  rfl

theorem charts_agree
    (a : Spec (CommRingCat.of R) ≅ U.toScheme) (b : Spec (CommRingCat.of B) ≅ V.toScheme)
    (u : MvPolynomial ι K →+* R) (v : MvPolynomial ι K →+* B) (i j : ι)
    (hi : u (X i) = 1) (hj : v (X j) = 1)
    (r : Γ((U ⊓ V).toScheme, ⊤))
    (hu : IsUnit (coefficients b (show U ⊓ V ≤ V from inf_le_right) (v (X i))))
    (hc : ∀ x : K, coefficients a (show U ⊓ V ≤ U from inf_le_left) (u (C x)) =
      coefficients b (show U ⊓ V ≤ V from inf_le_right) (v (C x)))
    (ht : ∀ l, coefficients a (show U ⊓ V ≤ U from inf_le_left) (u (X l)) =
      coefficients b (show U ⊓ V ≤ V from inf_le_right) (v (X l)) * r) :
    S.homOfLE (show U ⊓ V ≤ U from inf_le_left) ≫ mapChart a u i hi =
      S.homOfLE (show U ⊓ V ≤ V from inf_le_right) ≫ mapChart b v j hj := by
  rw [changeChart,changeChart]
  exact congrArg ((U ⊓ V).toScheme.toSpecΓ ≫ ·) (overlap _ _ _ _ _ _ _ _ _ hu r
    (scaled_map _ _ hc r ht))

end ThetaSquare.Projective
