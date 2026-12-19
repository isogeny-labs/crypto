import Boundary

/-! The two spectra have exactly the same local rings off X=0 and U=0. -/
noncomputable section
open Polynomial QuadraticAlgebra WithZero ThetaSquare.Chart
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K)

theorem recip_chart (P : FinitePlace c) (h : recip c ∈ localRing (FF c) P) :
    ∃ Q : SecondPlace c, localRing (FF c) Q = localRing (FF c) P := by
  apply changes (second c)
  · intro b
    change b.val ∈ localRing (FF c) P
    obtain ⟨n,a,t⟩ := (second_iff c b.val).mp b.property |>.1
    rw [← t]
    exact (localRing (FF c) P).mul_mem (Chart.base_mem _ _ _) ((localRing (FF c) P).pow_mem h _)
  · intro a
    let n := a.norm.natDegree
    have hu : UnitAt (localRing (FF c) P) (recip c) :=
      ⟨recip_ne c,by rw [recip,inv_inv]; exact Chart.base_mem _ _ _⟩
    exact ⟨uChart c ^ n,⟨_,scaled_of_degree c a n (by unfold n; omega)⟩,hu.pow n,rfl⟩

theorem main_chart (Q : SecondPlace c) (h : uChart c ∉ Q.asIdeal) :
    ∃ P : FinitePlace c, localRing (FF c) P = localRing (FF c) Q := by
  have hu : UnitAt (localRing (FF c) Q) (recip c) := (avoids _ Q _).mp h
  have hx : xcoord c ∈ localRing (FF c) Q := by
    simpa only [recip,inv_inv] using hu.2
  apply changes (R c)
  · intro a
    let n := a.norm.natDegree
    let z : second c := ⟨_,scaled_of_degree c a n (by unfold n; omega)⟩
    have t := (localRing (FF c) Q).mul_mem (Chart.base_mem _ Q z)
      ((localRing (FF c) Q).pow_mem hx n)
    change inc c a * (xcoord c)⁻¹ ^ n * xcoord c ^ n ∈ _ at t
    rwa [inv_pow,inv_mul_cancel_right₀ (pow_ne_zero _ (xcoord_ne c))] at t
  · intro a
    obtain ⟨n,r,t⟩ := (second_iff c a.val).mp a.property |>.1
    have ux : UnitAt (localRing (FF c) Q) (xcoord c) :=
      ⟨xcoord_ne c,Chart.base_mem _ Q (uChart c)⟩
    refine ⟨i c X ^ n,r,?_,?_⟩
    · rw [map_pow]; exact ux.pow n
    · change a.val * inc c (i c X ^ n) = inc c r
      rw [← t,map_pow,recip,inv_pow,inv_mul_cancel_right₀ (pow_ne_zero _ (xcoord_ne c))]


theorem x_not_regular : xcoord c ∉ stalkRing c none := by
  change ¬ atInfinity c (xcoord c) ≤ 1
  rw [xcoord,x_size,← exp_zero,exp_le_exp]
  decide

theorem point_injective : Function.Injective (stalkRing c) := by
  intro p q e
  cases p <;> cases q
  · rfl
  · exact False.elim (x_not_regular c (by rw [e]; exact Chart.base_mem _ _ _))
  · exact False.elim (x_not_regular c (by rw [← e]; exact Chart.base_mem _ _ _))
  · exact congrArg some (determines (FF c) e)

theorem second_point (Q : SecondPlace c) :
    ∃ p : curve c, stalkRing c p = localRing (FF c) Q := by
  by_cases h : uChart c ∈ Q.asIdeal
  · rw [uniqueBoundary c Q (infinityPrime c) h (infinity_overZero c),infinity_ring]
    exact ⟨none,rfl⟩
  obtain ⟨P,e⟩ := main_chart c Q h
  exact ⟨some P,e⟩

def toCurve (Q : SecondPlace c) : curve c := (second_point c Q).choose

theorem toCurve_ring (Q : SecondPlace c) :
    stalkRing c (toCurve c Q) = localRing (FF c) Q := (second_point c Q).choose_spec

theorem toCurve_injective : Function.Injective (toCurve c) := by
  intro P Q e
  apply determines (FF c)
  rw [← toCurve_ring,← toCurve_ring,e]

theorem toCurve_infinity : toCurve c (infinityPrime c) = none := by
  apply point_injective c
  rw [toCurve_ring,infinity_ring]
  rfl

theorem toCurve_range : Set.range (toCurve c) =
    {p : curve c | recip c ∈ stalkRing c p} := by
  ext p
  constructor
  · rintro ⟨Q,rfl⟩
    change recip c ∈ stalkRing c (toCurve c Q)
    rw [toCurve_ring]
    exact Chart.base_mem _ Q (uChart c)
  · intro hp
    cases p with
    | none => exact ⟨_,toCurve_infinity c⟩
    | some P =>
      obtain ⟨Q,hQ⟩ := recip_chart c P hp
      exact ⟨Q,point_injective c ((toCurve_ring c Q).trans hQ)⟩

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.toCurve_range
