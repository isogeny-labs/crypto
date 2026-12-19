import GraphClass

/-! A change of coordinates realizes translation in the actual class group. -/
noncomputable section
open Polynomial
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K) [CharZero K] [IsAlgClosed K]

theorem Step.value {d e : Datum c} {p : Aff c} {k : K} (s : Step c d p k e) :
    datumClass c e = datumClass c d + abel c (some p) := by
  let v := joinPoly c d k
  let b := X - C p.val.1
  have eq : v^2 - c.f = d.a * b * e.a * C (-c.f.leadingCoeff) := by
    rw [map_neg]
    unfold v b
    have h := s.join c
    unfold stem at h
    linear_combination -h
  have l := ClassOf.graphChange c (graphClass c d)
    (show d.a ∣ d.v - v from ⟨-C k,by unfold v joinPoly; ring⟩)
  have r := ClassOf.graphChange c (graphOpp c e)
    (show e.a ∣ -e.v - v from ⟨-C k,by rw [s.line]; unfold v joinPoly; ring⟩)
  have m : ClassOf c (graph c b v) (abel c (some p)) := by
    have i : v.eval p.val.1 = -p.val.2 := by
      simpa only [v,joinPoly,eval_add,eval_mul,eval_C] using s.slope.1
    rw [show b = X - C p.val.1 from rfl,linear_graph c p v i]
    exact pointClass c _
  have a := ClassOf.mul c (ClassOf.mul c l m) r
  have dv : d.a * b * e.a ∣ v^2 - c.f := ⟨_,eq⟩
  rw [graph_mul c _ _ _ (dvd_of_mul_right_dvd dv),graph_mul c _ _ _ dv] at a
  have ne : Y c + i c v ≠ 0 := by
    rw [plusY]
    intro h
    exact one_ne_zero (congrArg QuadraticAlgebra.im h)
  exact (sub_eq_zero.mp (by
    rw [sub_eq_add_neg]
    exact ClassOf.principal c a ne (norm_span c _ eq (neg_ne_zero.mpr (lead_ne c))))).symm

theorem translate_point (d e : Datum c) (p : Aff c) :
    datumClass c e = datumClass c d + abel c (some p) ↔ ∃ k, Step c d p k e := by
  constructor
  · intro h
    have t := (usable_iff c d p).mpr (h ▸ outside_datum c e)
    obtain ⟨k,s⟩ := slope_exists c d p t
    obtain ⟨w,g⟩ := step_exists c s
    exact ⟨k,datum_injective c ((g.value c).trans h.symm) ▸ g⟩
  · rintro ⟨_,s⟩
    exact s.value c

theorem Step.usable {d e : Datum c} {p : Aff c} {k : K} (s : Step c d p k e) :
    Usable c d p :=
  (usable_iff c d p).mpr ((s.value c) ▸ outside_datum c e)

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.translate_point
