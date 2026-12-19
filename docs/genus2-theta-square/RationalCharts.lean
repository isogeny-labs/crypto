import RationalGluing

noncomputable section
open AlgebraicGeometry TopologicalSpace CategoryTheory Opposite MvPolynomial ThetaSquare.Projective
namespace ThetaSquare.Functions
attribute [local instance] MvPolynomial.gradedAlgebra

variable {X : TopCat} {F : Type} [Field F] (L : X → Subring F)
  (η : Generic X) (h : AffineCover (space L η))
variable {R B : Type} [CommRing R] [IsDomain R] [Algebra R F] [IsFractionRing R F]
  [CommRing B] [IsDomain B] [Algebra B F] [IsFractionRing B F]
  (U V : Opens X) (e : PrimeSpectrum R ≃ₜ U) (d : PrimeSpectrum B ≃ₜ V)
  (k : ∀ P, L (e P).val = Chart.localRing F P)
  (l : ∀ P, L (d P).val = Chart.localRing F P)

theorem glued_map {ι K : Type} [CommRing K] (cov : U ⊔ V = ⊤)
    (u : MvPolynomial ι K →+* R) (v : MvPolynomial ι K →+* B) (i j : ι)
    (hi : u (MvPolynomial.X i) = 1) (hj : v (MvPolynomial.X j) = 1)
    (hc : ∀ x : K, algebraMap R F (u (C x)) = algebraMap B F (v (C x)))
    (hw : ∀ t, algebraMap R F (u (MvPolynomial.X t)) =
      algebraMap B F (v (MvPolynomial.X t)) * algebraMap R F (u (MvPolynomial.X j))) :
    ∃ m : spaceScheme L η h ⟶ projectiveSpace ι K,
      enter L η h U e k ≫ m =
        toProj (homogeneousSubmodule ι K) u (variable_deg K i) (by decide)
          (by rw [hi]; exact isUnit_one) ∧
      enter L η h V d l ≫ m =
        toProj (homogeneousSubmodule ι K) v (variable_deg K j) (by decide)
          (by rw [hj]; exact isUnit_one) := by
  let p : ↥(U ⊓ V) :=
    ⟨η.pt,η.common U (e ⊥),η.common V (d ⊥)⟩
  let a := window L η h U e k
  let b := window L η h V d l
  have w := rational_agreement a b u v i j hi hj
    (valueAt L η h _ p) (value_inj L η h _ p) (algebraMap R F) (algebraMap B F)
    (coefficient_value L η h U e k _ inf_le_left p)
    (coefficient_value L η h V d l _ inf_le_right p) hc hw
  obtain ⟨m,a₁,b₁⟩ := glueTwo cov (mapChart a u i hi) (mapChart b v j hj) w
  refine ⟨m,?_,?_⟩
  · exact (Category.assoc _ _ _).trans ((congrArg (a.hom ≫ ·) a₁).trans (a.hom_inv_id_assoc _))
  · exact (Category.assoc _ _ _).trans ((congrArg (b.hom ≫ ·) b₁).trans (b.hom_inv_id_assoc _))

end ThetaSquare.Functions
