import SurfaceRows

/-! The inverse images of the distinguished projective opens at arbitrary scheme points. -/
noncomputable section
open Filter Topology TopologicalSpace AlgebraicGeometry CategoryTheory ThetaSquare.Affine
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K) [CharZero K] [IsAlgClosed K]
attribute [local instance] jacTopology datumTopology
open ThetaSquare.Projective MvPolynomial
attribute [local instance] MvPolynomial.gradedAlgebra

theorem jac_window_iff (b d : Pic c) (P : PrimeSpectrum (datumRing c)) :
    enterJac c b P ∈ Set.range (enterJac c d) ↔
    ∃ t ∈ locusOf (datumRing c) P.asIdeal, Outside c (chart c b t + d) := by
  change surfaceChart c b P ∈ Set.range (surfaceChart c d) ↔ _
  rw [surface_range]
  exact ZPoint.push_touch (chart_open c b).continuous (outside_open c d)
    (primeHomeo (datumRing c) (datum_points c) P)

theorem jac_covers (B : BranchPair c) (p : jacScheme c) :
    ∃ i, p ∈ Set.range (enterJac c (center4 c B i)) := by
  have m : p ∈ ⨆ i, jacOpen c (center4 c B i) := (four_windows c B).ge (Set.mem_univ p)
  exact Opens.mem_iSup.mp m

namespace SurfaceRows
variable {B : BranchPair c} {ι : Type} (D : SurfaceRows c B ι)

abbrev target (j : Fin 4) : (projectiveSpace ι K).Opens :=
  Proj.basicOpen (homogeneousSubmodule ι K) (X (D.index j))

theorem test_prime (i j : Fin 4) (P : PrimeSpectrum (datumRing c)) :
    D.morphism c (enterJac c (center4 c B i) P) ∈ D.target c j ↔
      D.row i (D.index j) ∉ P.asIdeal := by
  change (enterJac c (center4 c B i) ≫ D.morphism c) P ∈ D.target c j ↔ _
  rw [D.enter]
  change P ∈ D.chartMap c i ⁻¹ᵁ D.target c j ↔ _
  have e : D.chartMap c i ⁻¹ᵁ D.target c j =
      PrimeSpectrum.basicOpen (D.evalRow c i (X (D.index j))) :=
    coordinate _ _ (D.one c i) (by decide) (variable_deg K (D.index j))
  rw [e,D.eval_var]
  exact PrimeSpectrum.mem_basicOpen _ _

theorem chart_iff (j : Fin 4) (p : jacScheme c) :
    D.morphism c p ∈ D.target c j ↔ p ∈ Set.range (enterJac c (center4 c B j)) := by
  obtain ⟨i,P,rfl⟩ := jac_covers c B p
  refine (D.test_prime c i j P).trans (Iff.trans ?_ (jac_window_iff c _ _ P).symm)
  constructor
  · intro n
    obtain ⟨d,t,w⟩ := locus_avoid (datumRing c) (datum_points c) P n
    exact ⟨d,t,(D.domain i j d).mp w⟩
  rintro ⟨d,t,w⟩ a
  exact (D.domain i j d).mpr w (t _ a)

theorem preimage (j : Fin 4) :
    D.morphism c ⁻¹ᵁ D.target c j = jacOpen c (center4 c B j) := by
  ext p
  exact D.chart_iff c j p

end SurfaceRows
end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.SurfaceRows.preimage
