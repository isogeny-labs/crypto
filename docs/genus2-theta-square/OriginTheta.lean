import ThetaEquations

noncomputable section
open Filter Polynomial ThetaSquare.Affine
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K) [CharZero K] [IsAlgClosed K]
variable {d : Datum c} {p q : Aff c}

omit [IsAlgClosed K] in
theorem theta_step_out (r p q : Aff c)
    (g : Outside c (addr c r + (addr c p + addr c q))) :
    Outside c (addr c r + addr c q) := by
  apply (out_pair c r q).mpr
  rintro rfl
  apply g
  rw [addr_bar,add_comm (addr c p),← add_assoc,add_neg_cancel,zero_add]
  exact ⟨some p,rfl⟩

theorem double_zeros (h : Presents c d p q) (n : p.val.1 ≠ q.val.1)
    (a : Datum c) (m : a ∈ chartTheta c (pairSum c p q)) :
    doubleCut c p q a = 0 := by
  have j := m
  change datumClass c a - pairSum c p q ∈ Set.range (abel c) at j
  obtain ⟨r,g⟩ := j
  have v := (eq_sub_iff_add_eq.mp g).symm
  cases r with
  | none =>
    rw [show abel c none = 0 from rfl,zero_add,← h.value c] at v
    rw [datum_injective c v,doubleCut,h.root c,(h.swap c).root c,mul_zero,mul_zero,sub_self]
  | some r =>
    change datumClass c a = addr c r + (addr c p + addr c q) at v
    have y := outside_datum c a
    rw [v] at y
    apply double_zero_general c n m
    · rw [v,add_comm (addr c p),← add_assoc,add_sub_cancel_right]
      exact theta_step_out c r p q y
    · rw [v,← add_assoc,add_sub_cancel_right]
      exact theta_step_out c r q p (by rwa [add_comm (addr c q)])

omit [IsAlgClosed K] in
theorem double_parameters (h : Presents c d p q) (n : p.val.1 ≠ q.val.1)
    (u : p.val.2 ≠ 0) (v : q.val.2 ≠ 0) :
    Parameters (datumRing c) d (doubleCut c p q) (rootAt c q.val.1) := by
  have a := pair_parameters c (h.swap c) n.symm u
  unfold otherParameter at a
  rw [ite_eq_right v] at a
  have t : residueAt c q d ≠ 0 := by
    rw [residueAt,valueAt,(h.swap c).eval c,sub_neg_eq_add,← two_mul]
    exact mul_ne_zero two_ne_zero v
  apply a.change _ (SpanAt.right _ _ _ _)
  apply SpanAt.cancel (residueAt c q) (global (residue_mem c q)) t
  apply ((SpanAt.left _ _ _ _).add ((SpanAt.right _ _ _ _).scale
    (global (residue_mem c p)))).change
  intro z
  rw [doubleCut]
  ring

theorem double_cut (h : Presents c d p q) (n : p.val.1 ≠ q.val.1)
    (u : p.val.2 ≠ 0) (v : q.val.2 ≠ 0) :
    Cuts (datumRing c) (chartTheta c (pairSum c p q)) d (doubleCut c p q) := by
  refine chart_cut c ?_ (double_mem c p q) (root_mem c _)
    (double_parameters c h n u v) (double_zeros c h n) ((h.swap c).root c)
  refine ⟨none,?_⟩
  rw [chart,h.value c,sub_self]
  rfl

theorem theta_principal {z : Pic c} (h : z ∈ thetaSet c) :
    ∃ b d, chart c b d = z ∧
      ∃ f, Cuts (datumRing c) (chartTheta c b) d f := by
  obtain ⟨p,rfl⟩ := h
  cases p with
  | some p =>
    obtain ⟨q,n,y⟩ := ordinary_away c p.val.1
    obtain ⟨d,h⟩ := presents_exists c p q
      (fun e => n (show q.val.1 = (conjugate c p).val.1 by rw [e]))
    refine ⟨addr c q,d,?_,_,single_cut c h n.symm y⟩
    rw [chart,h.value c,pairSum,addr,add_sub_cancel_right]
  | none =>
    obtain ⟨p,_,u⟩ := ordinary_away c 0
    obtain ⟨q,n,v⟩ := ordinary_away c p.val.1
    obtain ⟨d,h⟩ := presents_exists c p q
      (fun e => n (show q.val.1 = (conjugate c p).val.1 by rw [e]))
    refine ⟨pairSum c p q,d,?_,_,double_cut c h n.symm u v⟩
    rw [chart,h.value c,sub_self]
    rfl

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.single_cut
#print axioms ThetaSquare.Quintic.double_cut
#print axioms ThetaSquare.Quintic.theta_principal
