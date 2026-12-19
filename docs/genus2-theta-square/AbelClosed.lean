import PoleRegular

/-! The Abel morphism from the smooth projective curve is a closed immersion. -/
noncomputable section
open Filter Topology TopologicalSpace AlgebraicGeometry CategoryTheory ThetaSquare.Affine
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K) [CharZero K] [IsAlgClosed K]
attribute [local instance] jacTopology datumTopology
open ThetaSquare.Geometric
attribute [local instance] placeTopology secondAlgebra
open Polynomial

omit [CharZero K] [IsAlgClosed K] in
theorem back_unique {z : Points c} {t s u v : K} (h : AtBack c z t s)
    (g : AtBack c z u v) : t = u ∧ s = v := by
  rcases h with ⟨rfl,rfl,rfl⟩ | ⟨p,rfl,x,rfl⟩ <;>
    rcases g with ⟨a,rfl,rfl⟩ | ⟨q,a,y,rfl⟩ <;> try cases a
  · exact ⟨rfl,rfl⟩
  have e := mul_right_cancel₀ (right_ne_zero_of_mul_eq_one x) (x.trans y.symm)
  exact ⟨e,by rw [e]⟩

omit [CharZero K] [IsAlgClosed K] in
theorem back_range_point {z : Points c} {t s : K} (h : AtBack c z t s) :
    placeOf c z ∈ Set.range (enterSecond c) := by
  change placeOf c z ∈ Set.range (toCurve c)
  rcases h with ⟨rfl,_,_⟩ | ⟨p,rfl,x,_⟩
  · exact ⟨_,toCurve_infinity c⟩
  rw [toCurve_range]
  let P : FinitePlace c := ⟨RingHom.ker (atPoint c p),RingHom.ker_isPrime _⟩
  have m : i c X ∉ P.asIdeal := by
    intro a
    have e : atPoint c p (i c X) = 0 := RingHom.mem_ker.mp a
    exact right_ne_zero_of_mul_eq_one x (by simpa [atPoint,i] using e)
  exact ((Chart.avoids (FF c) P _).mp m).2

theorem back_field_point {z : Points c} {t s : K} (h : AtBack c z t s) :
    ∃ q : Point (toField K (second c)), enterSecond c (place _ q) = placeOf c z ∧
      t = asHom q (uChart c) ∧ s = asHom q (vChart c) := by
  obtain ⟨a,r⟩ := lift_point (baseMap c) (enterSecond c) (curvePoint c z)
    (by rw [curve_place]; exact back_range_point c h)
  let q : Point (toField K (second c)) :=
    ⟨a.val,by rw [show toField K (second c) = _ from (overSecond c).symm]; exact a.property⟩
  have e : enterSecond c (place _ q) = placeOf c z :=
    (congrArg (place _) r).trans (curve_place c z)
  exact ⟨q,e,back_unique c h (at_back c q e)⟩

theorem abel_at_origin : ClosedAbove c 0 := by
  obtain ⟨p,_,m⟩ := ordinary_away c 0
  obtain ⟨q,n,_⟩ := ordinary_away c p.val.1
  obtain ⟨d,h⟩ := presents_exists c p q
    (fun e => n (show q.val.1 = (conjugate c p).val.1 by rw [e]))
  obtain ⟨r,u,w⟩ := pole_regular c (pole_center c h m).1
  have j : chart c (pairSum c p q) d = 0 := by rw [chart,h.value c,sub_self]
  apply closed_on_chart c j (enterSecond c) (overSecond c) (back_generators c) r u
  exact w.mono fun e a z v => back_field_point c (pole_on_image c h m e a z v)

theorem abel_closed : IsClosedImmersion (abelMap c) := by
  have r : ∀ z : Pic c, ClosedAbove c z := fun z =>
    by_cases (fun h : z = 0 => h.symm ▸ abel_at_origin c) (abel_finite c)
  choose U h a using r
  exact IsZariskiLocalAtTarget.of_iSup_eq_top (P := @IsClosedImmersion) U
    (classical_cover c _ fun z => Opens.mem_iSup.mpr ⟨z,h z⟩) a

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.abel_closed
