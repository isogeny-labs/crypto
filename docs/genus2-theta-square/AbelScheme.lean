import CurveFamilies
import RealizeJ

/-! The Abel morphism on the completed scheme over K with the marked point sent to zero. -/
noncomputable section
open Polynomial Filter Topology TopologicalSpace AlgebraicGeometry CategoryTheory
open ThetaSquare.Geometric
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K)
attribute [local instance] placeTopology secondAlgebra
variable [CharZero K] [IsAlgClosed K]
attribute [local instance] schemeSmooth integral_curve jac_proper surface_finiteType

theorem abel_realized :
    Geometric.Regular (baseMap c) (jacBase c)
      (fun p => rationalPoint c (abel c (curveRule c p))) := by
  apply glue
  intro p
  have h : place (baseMap c) p ∈ firstOpen c ⊔ secondOpen c := by rw [chart_union]; exact True.intro
  rcases h with l | r
  · apply near_of_open _ _ _ _ (enterFirst c) l
    exact realize_regularJ c _ (fun q => abel c (curveRule c (includePoint _ (enterFirst c) q)))
      fun q => abel_regular c (regular_first c q)
  apply near_of_open _ _ _ _ (enterSecond c) r
  exact realize_regularJ c _ (fun q => abel c (curveRule c (includePoint _ (enterSecond c) q)))
    fun q => abel_regular c (regular_second c q)

def abelMap : scheme c ⟶ jacScheme c := (abel_realized c).choose

theorem abel_over : abelMap c ≫ jacBase c = baseMap c :=
  (abel_realized c).choose_spec.1

theorem abel_point (p : Points c) :
    (curvePoint c p).val ≫ abelMap c = (rationalPoint c (abel c p)).val := by
  have m := (abel_realized c).choose_spec.2 (curvePoints c p)
  change (curvePoints c p).val ≫ abelMap c = (rationalPoint c (abel c ((curvePoints c).symm (curvePoints c p)))).val at m
  rw [Equiv.symm_apply_apply] at m
  exact m

theorem abel_apply (p : Points c) :
    abelMap c (placeOf c p) = classicalPoint c (abel c p) := by
  exact (congrArg (abelMap c) (curve_place c p).symm).trans
    ((congrArg (fun f : Spec (CommRingCat.of K) ⟶ jacScheme c =>
      f (IsLocalRing.closedPoint K)) (abel_point c p)).trans (rational_apply c _))

theorem abel_unique (f : scheme c ⟶ jacScheme c) (a : f ≫ jacBase c = baseMap c)
    (h : ∀ p, (curvePoint c p).val ≫ f = (rationalPoint c (abel c p)).val) :
    f = abelMap c := by
  apply separate _ (jacBase c) a (abel_over c)
  intro p
  obtain ⟨q,rfl⟩ := curve_surj c p
  exact (h q).trans (abel_point c q).symm

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.abel_over
#print axioms ThetaSquare.Quintic.abel_point
#print axioms ThetaSquare.Quintic.abel_apply
#print axioms ThetaSquare.Quintic.abel_unique
