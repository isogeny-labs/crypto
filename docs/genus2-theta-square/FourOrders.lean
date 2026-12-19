import PoleCoefficient

/-! The two simple poles and the two simple zeros of the slope difference. -/
noncomputable section
open Filter Topology ThetaSquare.Affine
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K) [CharZero K] [IsAlgClosed K]
attribute [local instance] jacTopology datumTopology
variable {p q : Aff c}

omit [IsAlgClosed K] in
theorem distinct_addresses (n : p.val.1 ≠ q.val.1) : addr c p ≠ addr c q :=
  fun e => n (congrArg (fun t : Aff c => t.val.1) (addr_inj c e))

omit [IsAlgClosed K] in
theorem sum_ne (n : p.val.1 ≠ q.val.1) : addr c p + addr c q ≠ 0 := by
  intro h
  have e : addr c (conjugate c p) = addr c q := by
    rw [addr_bar]
    exact neg_eq_of_add_eq_zero_right h
  exact distinct_addresses c (p := conjugate c p) n e

theorem first_pole (n : p.val.1 ≠ q.val.1) (o : p.val.2 ≠ 0) :
    SimplePole c (addr c p) (difference c p q) := by
  have a := sub_ne_zero.mpr (distinct_addresses c n).symm
  obtain ⟨t,h,g⟩ := move_by_point c (Set.finite_singleton (addr c q - addr c p))
    (by simpa using a.symm) (Set.finite_singleton p.val.1)
  have ne : t.val.1 ≠ p.val.1 := h
  obtain ⟨d,w⟩ := presents_exists c t (conjugate c p)
    (fun e => distinct_addresses c (p := conjugate c t) (q := conjugate c p) ne (congrArg (addr c) e))
  have e : datumClass c d = addr c t + -addr c p := by
    rw [w.value c,← addr_bar]
    rfl
  have j : Outside c (datumClass c d + addr c q) := by
    rw [e,show addr c t + -addr c p + addr c q = addr c q - addr c p + addr c t by abel]
    exact g _ rfl
  refine ⟨datumClass c d,?_,_,pole_frame c w ne o,?_⟩
  · change datumClass c d + addr c p ∈ thetaSet c
    rw [e,neg_add_cancel_right]
    exact ⟨some t,rfl⟩
  have v := cleared_rep c p (outside_datum c d) j
  apply v.unit c
  rw [← v.value c,pole_coefficient c w j]
  exact mul_ne_zero two_ne_zero o

theorem second_pole (n : p.val.1 ≠ q.val.1) (o : q.val.2 ≠ 0) :
    SimplePole c (addr c q) (difference c p q) := by
  rw [difference_flip c q p]
  exact (first_pole c n.symm o).neg c

theorem first_zero (n : p.val.1 ≠ q.val.1) (o : p.val.2 ≠ 0) :
    SimplePole c 0 (difference c p q)⁻¹ := by
  have v := (first_pole c (p := conjugate c p) (q := q) n (neg_ne_zero.mpr o)).shift c (addr c p)
  rw [addr_bar,add_neg_cancel] at v
  exact v.opposite c (difference_exchange c p q) (gap_ne c n)

theorem second_zero (n : p.val.1 ≠ q.val.1) (o : q.val.2 ≠ 0) :
    SimplePole c (addr c p + addr c q) (difference c p q)⁻¹ := by
  have v := (second_pole c (p := conjugate c p) (q := q) n o).shift c (addr c p)
  exact v.opposite c (difference_exchange c p q) (gap_ne c n)

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.first_pole
#print axioms ThetaSquare.Quintic.second_zero
