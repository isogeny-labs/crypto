import CartierSquare

/-! Two independent branch classes and a four-chart cover. -/
noncomputable section
open Filter Topology ThetaSquare.Affine
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K) [CharZero K] [IsAlgClosed K]
attribute [local instance] jacTopology datumTopology
open Polynomial

structure BranchPair where
  p : Aff c
  q : Aff c
  yp : p.val.2 = 0
  yq : q.val.2 = 0
  ne : p.val.1 ≠ q.val.1

omit [CharZero K] in
theorem distinct_roots : ∃ r s : K, c.f.IsRoot r ∧ c.f.IsRoot s ∧ r ≠ s := by
  obtain ⟨r,a⟩ := IsAlgClosed.exists_root c.f
    (by intro e; have n := c.quintic; simp [natDegree,e] at n)
  let g := c.f /ₘ (X - C r)
  have n : g.natDegree = 4 := by
    rw [show g = _ from rfl,natDegree_divByMonic _ (monic_X_sub_C r),
      c.quintic,natDegree_X_sub_C]
  obtain ⟨s,b⟩ := IsAlgClosed.exists_root g (by intro e; simp [natDegree,e] at n)
  have e : (X - C r) * g = c.f := mul_divByMonic_eq_iff_isRoot.mpr a
  refine ⟨r,s,a,?_,?_⟩
  · rw [← e]
    exact show eval s ((X-C r)*g) = 0 by rw [eval_mul,show g.eval s = 0 from b,mul_zero]
  rintro rfl
  apply c.simple r a
  rw [← e,derivative_mul,derivative_X_sub_C,eval_add,eval_mul,eval_mul,eval_sub,eval_X,eval_C,
    sub_self,zero_mul,show g.eval r = 0 from b,mul_zero,zero_add]

omit [CharZero K] in
theorem branches_exist : Nonempty (BranchPair c) := by
  obtain ⟨r,s,a,b,n⟩ := distinct_roots c
  exact ⟨⟨⟨(r,0),by simp [show c.f.eval r = 0 from a]⟩,
    ⟨(s,0),by simp [show c.f.eval s = 0 from b]⟩,rfl,rfl,n⟩⟩

omit [CharZero K] [IsAlgClosed K] in
theorem branch_fixed {p : Aff c} (h : p.val.2 = 0) : conjugate c p = p :=
  Subtype.ext (Prod.ext rfl (by change -p.val.2 = p.val.2; rw [h,neg_zero]))

omit [IsAlgClosed K] in
theorem branch_double {p : Aff c} (h : p.val.2 = 0) : addr c p + addr c p = 0 := by
  calc
    _ = addr c p + addr c (conjugate c p) := by rw [branch_fixed c h]
    _ = 0 := by rw [addr_bar,add_neg_cancel]

variable (B : BranchPair c)

def center4 : Fin 4 → Pic c := ![0,addr c B.p,addr c B.q,addr c B.p + addr c B.q]

omit [IsAlgClosed K] in
theorem center4_double (i : Fin 4) : center4 c B i + center4 c B i = 0 := by
  fin_cases i
  · exact zero_add _
  · exact branch_double c B.yp
  · exact branch_double c B.yq
  · change addr c B.p + addr c B.q + (addr c B.p + addr c B.q) = 0
    rw [add_add_add_comm,branch_double c B.yp,branch_double c B.yq,zero_add]

omit [IsAlgClosed K] in
theorem center4_cover (z : Pic c) : ∃ i : Fin 4, Outside c (z + center4 c B i) := by
  by_cases h : z ∈ thetaSet c
  · obtain ⟨p,rfl⟩ := h
    cases p with
    | none =>
      refine ⟨3,?_⟩
      change Outside c (0 + (addr c B.p + addr c B.q))
      rw [zero_add]
      exact (out_pair c _ _).mpr (by
        intro e
        exact B.ne (show (conjugate c B.p).val.1 = B.q.val.1 by rw [e]))
    | some p =>
      by_cases n : conjugate c p = B.p
      · exact ⟨2,(out_pair c _ _).mpr (fun w => B.ne
          (congrArg (fun t : Aff c => t.val.1) (n.symm.trans w)))⟩
      exact ⟨1,(out_pair c _ _).mpr n⟩
  exact ⟨0,show Outside c (z+0) by rwa [add_zero]⟩

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.center4_cover
