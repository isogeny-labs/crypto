import ConeCover

/-! The two affine charts give a closed embedding in projective four-space. -/
noncomputable section
open AlgebraicGeometry TopologicalSpace CategoryTheory Opposite MvPolynomial ThetaSquare.Projective
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K)

theorem avoids_quad (p : Forms K) (hp : p.IsHomogeneous 2) (z : front c p = 0)
    (x : scheme c) : toProjective c x ∉ patchOpen p := by
  cases x with
  | some P =>
    intro h
    exact (front_test c p 2 (by decide) hp P).mp h (z.symm ▸ P.asIdeal.zero_mem)
  | none =>
    intro h
    have f := (back_test c p 2 (by decide) hp (infinityPrime c)).mp
      (by rw [toCurve_infinity]; exact h)
    exact f ((back_zero c p hp z).symm ▸ (infinityPrime c).asIdeal.zero_mem)

theorem projectiveEmbedding : IsClosedImmersion (toProjective c) := by
  apply closed_by_target
  intro p
  rcases cone_cover c p with a|b|d|e|f
  · exact ⟨_,a,front_closed c⟩
  · exact ⟨_,b,back_closed c⟩
  · exact ⟨_,d,avoid_closed _ _ (avoids_quad c _ left_deg (left_zero c))⟩
  · exact ⟨_,e,avoid_closed _ _ (avoids_quad c _ right_deg (right_zero c))⟩
  · exact ⟨_,f,avoid_closed _ _ (avoids_quad c _ (curve_deg c) (curve_zero c))⟩

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.projectiveEmbedding
