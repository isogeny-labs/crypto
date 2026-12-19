import ProjectiveMap
open AlgebraicGeometry TopologicalSpace CategoryTheory Opposite HomogeneousLocalization MvPolynomial
noncomputable section
namespace ThetaSquare.Projective
attribute [local instance] MvPolynomial.gradedAlgebra
variable {ι K R : Type} [CommRing K] [CommRing R]
  (u : MvPolynomial ι K →+* R) (i : ι) (h : u (X i) = 1)

def coords (h : u (X i) = 1) :=
  degreeZero (homogeneousSubmodule ι K) u (show IsUnit (u (X i)) by rw [h]; exact isUnit_one)

theorem ratio_image (d : ℕ) (p : MvPolynomial ι K)
    (hp : p ∈ homogeneousSubmodule ι K d) : u p ∈ (coords u i h).range := by
  have t : p ∈ homogeneousSubmodule ι K (d • 1) := by simpa using hp
  exact ⟨_,fraction_one (homogeneousSubmodule ι K) u h (variable_deg K i) d p t⟩

theorem var_image (j : ι) : u (X j) ∈ (coords u i h).range :=
  ratio_image u i h 1 _ (variable_deg K j)

theorem poly_image (p : Polynomial K →+* R)
    (hp : ∀ a, p (Polynomial.C a) = u (C a)) (j : ι)
    (hx : p Polynomial.X = u (X j)) (f : Polynomial K) : p f ∈ (coords u i h).range := by
  let D := (coords u i h).range
  induction f using Polynomial.induction_on' with
  | add p q a b => rw [map_add]; exact D.add_mem a b
  | monomial n r =>
    rw [← Polynomial.C_mul_X_pow_eq_monomial,map_mul,map_pow,hp,hx]
    exact D.mul_mem (ratio_image u i h 0 _ (isHomogeneous_C _ r))
      (D.pow_mem (var_image u i h j) n)
end ThetaSquare.Projective

namespace ThetaSquare.Quintic
attribute [local instance] MvPolynomial.gradedAlgebra
open ThetaSquare.Projective
variable {K : Type} [Field K] (c : Model K)

theorem front_poly (a : K) : i c (Polynomial.C a) = front c (C a) := by
  rw [front,eval₂Hom_C,IsScalarTower.algebraMap_apply K (Polynomial K) (R c)]
  rfl

theorem front_onto : Function.Surjective (coords (front c) 0 (front_unit c)) := by
  let D := (coords (front c) 0 (front_unit c)).range
  have w (f : Polynomial K) : i c f ∈ D := poly_image _ _ (front_unit c) _ (front_poly c)
    1 (by rw [front,eval₂Hom_X']; rfl) f
  have y : Y c ∈ D := by
    have h := var_image (front c) 0 (front_unit c) 4
    change front c (X 4) ∈ D at h
    rw [front,eval₂Hom_X'] at h
    exact h
  intro z
  change z ∈ D
  rw [decompose c z]
  exact D.add_mem (w _) (D.mul_mem (w _) y)

theorem back_poly (a : K) : polyChart c (Polynomial.C a) = back c (C a) := by
  rw [back,eval₂Hom_C,polyChart_C]

theorem back_onto : Function.Surjective (coords (back c) 3 (back_unit c)) := by
  let D := (coords (back c) 3 (back_unit c)).range
  have w (f : Polynomial K) : polyChart c f ∈ D := poly_image _ _ (back_unit c) _ (back_poly c)
    2 (by rw [polyChart_X,back,eval₂Hom_X']; rfl) f
  have y : vChart c ∈ D := by
    have h := var_image (back c) 3 (back_unit c) 4
    change back c (X 4) ∈ D at h
    rw [back,eval₂Hom_X'] at h
    exact h
  intro z
  obtain ⟨a,b,rfl⟩ := normalForm c z
  exact D.add_mem (w _) (D.mul_mem (w _) y)

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.front_onto
#print axioms ThetaSquare.Quintic.back_onto
