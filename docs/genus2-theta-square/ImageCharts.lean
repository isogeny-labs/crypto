import ChartClosed
import ChartRings
noncomputable section
open AlgebraicGeometry TopologicalSpace CategoryTheory Opposite MvPolynomial ThetaSquare.Projective
namespace ThetaSquare.Quintic
attribute [local instance] MvPolynomial.gradedAlgebra
variable {K : Type} [Field K] (c : Model K)

attribute [local instance] placeTopology

instance firstImmersion : IsOpenImmersion (enterFirst c) := by
  exact Functions.enter_open (stalkRing c) (genericPoint c) (cover c) (firstOpen c)
    (affineOpen c).isEmbedding.toHomeomorph (fun _ => rfl)

instance secondImmersion : IsOpenImmersion (enterSecond c) := by
  exact Functions.enter_open (stalkRing c) (genericPoint c) (cover c) (secondOpen c)
    (second_embedding c).isEmbedding.toHomeomorph (toCurve_ring c)

abbrev patchOpen (p : Forms K) : (P4 K).Opens :=
  Proj.basicOpen (homogeneousSubmodule (Fin 5) K) p

theorem front_test (p : Forms K) (d : ℕ) (hd : 0 < d) (hp : p.IsHomogeneous d)
    (P : FinitePlace c) :
    toProjective c (some P) ∈ patchOpen p ↔ front c p ∉ P.asIdeal := by
  change ((enterFirst c ≫ toProjective c) P ∈ patchOpen p) ↔ _
  rw [finiteChart_map]
  change P ∈ frontMap c ⁻¹ᵁ patchOpen p ↔ _
  have eq : frontMap c ⁻¹ᵁ patchOpen p = PrimeSpectrum.basicOpen (front c p) :=
    coordinate (front c) 0 (front_unit c) hd hp
  rw [eq]
  exact PrimeSpectrum.mem_basicOpen _ _

theorem back_test (p : Forms K) (d : ℕ) (hd : 0 < d) (hp : p.IsHomogeneous d)
    (Q : SecondPlace c) :
    toProjective c (toCurve c Q) ∈ patchOpen p ↔ back c p ∉ Q.asIdeal := by
  change ((enterSecond c ≫ toProjective c) Q ∈ patchOpen p) ↔ _
  rw [infinityChart_map]
  change Q ∈ backMap c ⁻¹ᵁ patchOpen p ↔ _
  have eq : backMap c ⁻¹ᵁ patchOpen p = PrimeSpectrum.basicOpen (back c p) :=
    coordinate (back c) 3 (back_unit c) hd hp
  rw [eq]
  exact PrimeSpectrum.mem_basicOpen _ _

theorem front_range (p : scheme c) (h : toProjective c p ∈ patchOpen (X 0)) :
    p ∈ Set.range (enterFirst c) := by
  cases p with
  | some P => exact ⟨P,rfl⟩
  | none =>
    have hp := (back_test c (X 0) 1 (by decide) (isHomogeneous_X K 0)
      (infinityPrime c)).mp (by rw [toCurve_infinity]; exact h)
    rw [back,eval₂Hom_X'] at hp
    exact (hp (Ideal.pow_mem_of_mem _ (infinity_overZero c) 3 (by decide))).elim

theorem back_range (p : scheme c) (h : toProjective c p ∈ patchOpen (X 3)) :
    p ∈ Set.range (enterSecond c) := by
  change p ∈ Set.range (toCurve c)
  cases p with
  | none => exact ⟨_,toCurve_infinity c⟩
  | some P =>
    have hp := (front_test c (X 3) 1 (by decide) (isHomogeneous_X K 3) P).mp h
    rw [front,eval₂Hom_X'] at hp
    have n : Plane.px c.f ∉ P.asIdeal := fun e => hp (Ideal.pow_mem_of_mem _ e 3 (by decide))
    rw [toCurve_range]
    exact ((Chart.avoids (FF c) P _).mp n).2

theorem front_closed :
    IsClosedImmersion (toProjective c ∣_ patchOpen (X 0)) :=
  proj_chart_closed (toProjective c) (enterFirst c) _ 0 (front_unit c) (front_onto c)
    (finiteChart_map c) (front_range c)

theorem back_closed :
    IsClosedImmersion (toProjective c ∣_ patchOpen (X 3)) :=
  proj_chart_closed (toProjective c) (enterSecond c) _ 3 (back_unit c) (back_onto c)
    (infinityChart_map c) (back_range c)

end ThetaSquare.Quintic
