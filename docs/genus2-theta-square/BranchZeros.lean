import BranchCoordinates

/-! Nonvanishing loci for all four coordinates, including the simultaneous cut. -/
noncomputable section
open Filter Topology ThetaSquare.Affine
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K) [CharZero K] [IsAlgClosed K]
attribute [local instance] jacTopology datumTopology
variable {p q : Aff c} {d : Datum c}

omit [CharZero K] [IsAlgClosed K] in
theorem branch_value (h : p.val.2 = 0) (a : rootAt c p.val.1 d = 0) :
    valueAt c p.val.1 d = 0 := by
  have e := eval_identity c p.val.1 d
  rw [← p.property,h,a,zero_pow (by decide : (2:ℕ) ≠ 0),zero_mul,zero_sub,neg_eq_zero] at e
  simpa [sq] using e

theorem branch_open (h : p.val.2 = 0) :
    rootAt c p.val.1 d ≠ 0 ↔ Outside c (datumClass c d + addr c p) := by
  rw [addr,← usable_iff]
  exact ⟨Or.inl,fun e a => (e.resolve_left (not_not.mpr a)) ((branch_value c h a).trans h.symm)⟩

theorem branch_hit (h : p.val.2 = 0) (a : rootAt c p.val.1 d = 0)
    {x y : Aff c} (e : addr c x + addr c y = datumClass c d) : x = p ∨ y = p := by
  have j := outside_datum c d
  have b := mt (branch_open c (d := d) h).mpr (not_not.mpr a)
  rw [← e] at j b
  unfold addr at b j
  rw [out_add c _ _ _ j,not_and_or,not_not,not_not] at b
  have r : ∀ t : Aff c, conjugate c t = p → t = p := by
    rintro ⟨⟨x,y⟩,l⟩ e
    calc
      _ = conjugate c (conjugate c ⟨(x,y),l⟩) := by simp [conjugate]
      _ = p := by rw [e,branch_fixed c h]
  exact b.imp (r _) (r _)

theorem cross_open_left (h : p.val.2 = 0) (j : q.val.2 = 0) (n : p.val.1 ≠ q.val.1)
    (a : rootAt c p.val.1 d ≠ 0) :
    crossValue c p q d ≠ 0 ↔ Outside c (datumClass c d + (addr c p + addr c q)) := by
  obtain ⟨k,l⟩ := slope_exists c d p (Or.inl a)
  obtain ⟨e,s⟩ := step_exists c l
  rw [← branch_cross c s h n,mul_ne_zero_iff,and_iff_right a,branch_open c j,s.value c,
    ← add_assoc,addr]

theorem cross_open (h : p.val.2 = 0) (j : q.val.2 = 0) (n : p.val.1 ≠ q.val.1) :
    crossValue c p q d ≠ 0 ↔ Outside c (datumClass c d + (addr c p + addr c q)) := by
  by_cases a : rootAt c p.val.1 d = 0
  · by_cases b : rootAt c q.val.1 d = 0
    · have e : datumClass c d = addr c p + addr c q := by
        obtain ⟨x,y,_,eq⟩ := out_rep c (outside_datum c d)
        have t := branch_hit c h a eq
        have u := branch_hit c j b eq
        have ne : p ≠ q := fun e => n (by rw [e])
        rw [← eq]
        change addr c x + addr c y = _
        rcases t with rfl|rfl <;> rcases u with rfl|rfl <;> first | rfl | exact add_comm _ _ | contradiction
      have v : crossValue c p q d = 0 := by
        rw [crossValue,a,b,branch_value c h a]; simp
      rw [v,e,add_add_add_comm,branch_double c h,branch_double c j,zero_add]
      exact iff_of_false (not_not.mpr rfl) (fun t => t.ne_zero c rfl)
    rw [add_comm (addr c p),← cross_open_left c j h n.symm b,cross_flip c p q,neg_ne_zero]
  exact cross_open_left c h j n a

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.cross_open
