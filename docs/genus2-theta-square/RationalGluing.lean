import ProjectiveGluing
import WindowValues

noncomputable section
open AlgebraicGeometry TopologicalSpace CategoryTheory Opposite MvPolynomial
namespace ThetaSquare.Projective

attribute [local instance] MvPolynomial.gradedAlgebra
variable {ι K F R B : Type} [CommRing K] [Field F] [CommRing R] [CommRing B]
variable {S : Scheme.{0}} {U V : S.Opens}

theorem rational_agreement
    (a : Spec (CommRingCat.of R) ≅ U.toScheme) (b : Spec (CommRingCat.of B) ≅ V.toScheme)
    (u : MvPolynomial ι K →+* R) (v : MvPolynomial ι K →+* B) (i j : ι)
    (hi : u (X i) = 1) (hj : v (X j) = 1)
    (ev : Γ((U ⊓ V).toScheme, ⊤) →+* F) (inj : Function.Injective ev)
    (r : R →+* F) (s : B →+* F)
    (l : ∀ x, ev (coefficients a (show U ⊓ V ≤ U from inf_le_left) x) = r x)
    (m : ∀ y, ev (coefficients b (show U ⊓ V ≤ V from inf_le_right) y) = s y)
    (hc : ∀ x : K, r (u (C x)) = s (v (C x)))
    (hw : ∀ t, r (u (X t)) = s (v (X t)) * r (u (X j))) :
    S.homOfLE (show U ⊓ V ≤ U from inf_le_left) ≫ mapChart a u i hi =
      S.homOfLE (show U ⊓ V ≤ V from inf_le_right) ≫ mapChart b v j hj := by
  let d := coefficients a (show U ⊓ V ≤ U from inf_le_left)
  let e := coefficients b (show U ⊓ V ≤ V from inf_le_right)
  have t (k) : d (u (X k)) = e (v (X k)) * d (u (X j)) := by
    apply inj
    exact (l _).trans ((hw k).trans ((congrArg₂ (· * ·) (m _).symm (l _).symm).trans
      (map_mul ev _ _).symm))
  refine charts_agree a b u v i j hi hj (d (u (X j))) ?_ ?_ t
  · exact isUnit_iff_exists_inv.mpr ⟨_,(t i).symm.trans ((congrArg d hi).trans (map_one d))⟩
  · exact fun x => inj ((l _).trans ((hc x).trans (m _).symm))

end ThetaSquare.Projective
