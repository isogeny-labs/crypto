import SlopeFunction

/-! The difference of slopes and its reciprocal on the opposite square. -/
noncomputable section
open Filter Topology ThetaSquare.Affine
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K) [CharZero K] [IsAlgClosed K]
attribute [local instance] jacTopology datumTopology
variable {z : Pic c} {p q : Aff c}

theorem kPoint_step (h : Outside c z) (j : Outside c (z + addr c p)) :
    Step c (readChart c z) p (kPoint c p z) (readChart c (z + addr c p)) := by
  obtain ⟨e,s⟩ := step_exists c (kPoint_spec c h j)
  have t : datumClass c e = z + addr c p := by rw [s.value c,read_value c h]
  rw [← t,read_datum]
  exact s

omit [IsAlgClosed K] in
theorem back_out (h : Outside c z) (p : Aff c) :
    Outside c (z + addr c p + addr c (conjugate c p)) := by
  rw [addr_bar,add_neg_cancel_right]
  exact h

theorem kPoint_reverse (h : Outside c z) (j : Outside c (z + addr c p)) :
    kPoint c (conjugate c p) (z + addr c p) = -kPoint c p z :=
  slope_unique c (usable_at c j (back_out c h p)) (kPoint_spec c j (back_out c h p))
    ((kPoint_step c h j).reverse c).slope

theorem kPoint_product (h : Outside c z) (j : Outside c (z + addr c p))
    (k : Outside c (z + addr c q)) (l : Outside c (z + addr c p + addr c q)) :
    (kPoint c q z - kPoint c p z) *
      (kPoint c q (z + addr c p) - kPoint c (conjugate c p) (z + addr c p)) = gap c p q := by
  rw [kPoint_reverse c h j,sub_neg_eq_add]
  exact (kPoint_step c h j).exchange c (kPoint_spec c h k) (kPoint_spec c j l)
    (usable_at c h k)

theorem difference_unit (n : p.val.1 ≠ q.val.1)
    (h : Outside c z) (j : Outside c (z + addr c p))
    (k : Outside c (z + addr c q)) (l : Outside c (z + (addr c p + addr c q))) :
    JUnit c z (difference c p q) := by
  rw [← add_assoc] at l
  exact (difference_rep c h j k).unit c
    (left_ne_zero_of_mul ((kPoint_product c h j k l).trans_ne (gap_ne c n)))

theorem gen_four (p q : Aff c) : ∀ᶠ z in generalJ c, Outside c z ∧
    Outside c (z + addr c p) ∧ Outside c (z + addr c q) ∧
      Outside c (z + addr c p + addr c q) := by
  simp only [add_assoc]
  exact (gen_base c).and ((gen_out c _).and ((gen_out c _).and (gen_out c _)))

theorem difference_exchange (p q : Aff c) :
    difference c p q * slide c (addr c p) (difference c (conjugate c p) q) =
      constantJ c (gap c p q) := by
  obtain ⟨z,h,j,k,l⟩ := (gen_four c p q).exists
  have b := (difference_rep c j (back_out c h p) l).slide c (addr c p) (z := z)
  apply (((difference_rep c h j k).mul c b).iff_eq c (rep_const c z _)).mpr
  exact (gen_four c p q).mono fun _ w => kPoint_product c w.1 w.2.1 w.2.2.1 w.2.2.2

theorem difference_ne (n : p.val.1 ≠ q.val.1) : difference c p q ≠ 0 :=
  left_ne_zero_of_mul ((difference_exchange c p q).trans_ne
    ((map_ne_zero_iff _ (constantJ c).injective).mpr (gap_ne c n)))

theorem difference_flip (p q : Aff c) : difference c q p = -difference c p q :=
  (neg_sub _ _).symm

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.difference_exchange
