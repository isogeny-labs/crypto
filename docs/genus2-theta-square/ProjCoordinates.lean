import ProjMap
import Mathlib.RingTheory.MvPolynomial.Homogeneous

noncomputable section
open AlgebraicGeometry TopologicalSpace CategoryTheory Opposite HomogeneousLocalization
namespace ThetaSquare.Projective
open MvPolynomial
attribute [local instance] MvPolynomial.gradedAlgebra
variable {ι K B : Type} [CommRing K] [CommRing B]

theorem rescale (j : K →+* B) (x y : ι → B) (r : B) (h : ∀ i, x i = y i * r)
    (d : ℕ) (p : MvPolynomial ι K) (hp : p ∈ homogeneousSubmodule ι K d) :
    eval₂Hom j x p = eval₂Hom j y p * r^d := by
  rw [mem_homogeneousSubmodule] at hp
  induction hp using IsWeightedHomogeneous.induction_on with
  | zero => simp
  | add p q _ _ s t => rw [map_add,map_add,s,t,add_mul]
  | monomial m a w =>
    rw [eval₂Hom_monomial,eval₂Hom_monomial]
    simp_rw [h,mul_pow]
    rw [Finsupp.prod_mul,← mul_assoc,← w,Finsupp.weight_apply]
    simp [Finsupp.sum,Finsupp.prod,← Finset.prod_pow_eq_pow_sum]

theorem scaled_map (j k : MvPolynomial ι K →+* B)
    (c : ∀ a, j (C a) = k (C a)) (r : B) (s : ∀ i, j (X i) = k (X i) * r)
    (d : ℕ) (p : MvPolynomial ι K) (hp : p ∈ homogeneousSubmodule ι K d) :
    j p = k p * r^d := by
  have e : eval₂Hom (k.comp C) (fun i => j (X i)) = j := by
    ext a
    · exact (eval₂Hom_C _ _ _).trans (c _).symm
    · exact eval₂Hom_X' _ _ _
  have t : eval₂Hom (k.comp C) (fun i => k (X i)) = k := by
    ext a
    · exact eval₂Hom_C _ _ _
    · exact eval₂Hom_X' _ _ _
  have a := rescale (k.comp C) (fun i => j (X i)) (fun i => k (X i)) r s d p hp
  rwa [e,t] at a

abbrev projectiveSpace (ι K : Type) [CommRing K] := Proj (homogeneousSubmodule ι K)

theorem variable_deg (K : Type) [CommRing K] (i : ι) :
    X i ∈ homogeneousSubmodule ι K 1 := isHomogeneous_X K i

theorem coordinate (u : MvPolynomial ι K →+* B) (i : ι) (h : u (X i) = 1)
    {p : MvPolynomial ι K} {d : ℕ} (hd : 0 < d) (hp : p ∈ homogeneousSubmodule ι K d) :
    toProj (homogeneousSubmodule ι K) u (variable_deg K i) (by decide)
        (by rw [h]; exact isUnit_one) ⁻¹ᵁ
      Proj.basicOpen (homogeneousSubmodule ι K) p = PrimeSpectrum.basicOpen (u p) := by
  unfold toProj
  rw [Scheme.Hom.comp_preimage,
    Proj.awayι_preimage_basicOpen _ (variable_deg K i) (by decide) hp hd,
    SpecMap_preimage_basicOpen]
  exact congrArg PrimeSpectrum.basicOpen
    ((fraction_one (homogeneousSubmodule ι K) u h (variable_deg K i) d (p^1)
        (by simpa using hp)).trans (congrArg u (pow_one p)))

end ThetaSquare.Projective
