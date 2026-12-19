import Mathlib.AlgebraicGeometry.ProjectiveSpectrum.Basic

/-! Evaluating homogeneous fractions in affine coordinates. -/
noncomputable section
open AlgebraicGeometry TopologicalSpace CategoryTheory Opposite HomogeneousLocalization
namespace ThetaSquare.Projective
variable {σ : Type*} {A B C : Type} [CommRing A] [CommRing B] [CommRing C]
  [SetLike σ A] [AddSubgroupClass σ A] (G : ℕ → σ) [GradedRing G]

variable {f g : A} (u : A →+* B)
def degreeZero (h : IsUnit (u f)) : Away G f →+* B :=
  (Localization.awayLift u f h).comp (algebraMap _ (Localization.Away f))

theorem fraction (h : IsUnit (u f)) {d : ℕ} (a : f ∈ G d)
    (n : ℕ) (p : A) (hp : p ∈ G (n • d)) :
    degreeZero G u h (Away.mk G a n p hp) * u f ^ n = u p := by
  obtain ⟨v,hv⟩ := isUnit_iff_exists_inv.mp h
  change Localization.awayLift u f h (Localization.mk p ⟨f^n,n,rfl⟩) * _ = _
  rw [Localization.awayLift_mk u f p v hv n,mul_assoc,← mul_pow,mul_comm v,hv,one_pow,mul_one]

theorem fraction_one (h : u f = 1) {d : ℕ} (a : f ∈ G d)
    (n : ℕ) (p : A) (hp : p ∈ G (n • d)) :
    degreeZero G u (show IsUnit (u f) by rw [h]; exact isUnit_one)
      (Away.mk G a n p hp) = u p := by
  have w := fraction G u (show IsUnit (u f) by rw [h]; exact isUnit_one) a n p hp
  simpa only [h,one_pow,mul_one] using w

theorem functorial (h : IsUnit (u f)) {d : ℕ} (a : f ∈ G d) (v : B →+* C) :
    v.comp (degreeZero G u h) = degreeZero G (v.comp u) (h.map v) := by
  apply RingHom.ext
  intro z
  obtain ⟨n,p,hp,rfl⟩ := Away.mk_surjective G a z
  apply ((h.map v).pow n).mul_left_inj.mp
  have e := congrArg v (fraction G u h a n p hp)
  rw [map_mul,map_pow] at e
  exact e.trans (fraction G (v.comp u) (h.map v) a n p hp).symm

theorem compare_away (h : IsUnit (u f)) (k : IsUnit (u g)) {d e : ℕ}
    (a : f ∈ G d) (b : g ∈ G e) {z : A} (hz : z = f*g) :
    (degreeZero G u (show IsUnit (u z) by rw [hz,map_mul]; exact h.mul k)).comp
      (awayMap G b hz) = degreeZero G u h := by
  subst z
  apply RingHom.ext
  intro w
  obtain ⟨n,p,hp,rfl⟩ := Away.mk_surjective G a w
  apply ((show IsUnit (u (f*g)) by rw [map_mul]; exact h.mul k).pow n).mul_left_inj.mp
  rw [RingHom.comp_apply,awayMap_mk,fraction,map_mul,map_pow,map_mul,mul_pow,
    ← mul_assoc,fraction]

end ThetaSquare.Projective
