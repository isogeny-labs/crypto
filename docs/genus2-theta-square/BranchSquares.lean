import BranchSubring

/-! Eliminate the signs of the linear polynomial using both branch evaluations. -/
noncomputable section
open Polynomial
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K) {R : Type} [CommRing R]
variable (f : R →+* datumRing c) {B : BranchPair c}

theorem branch_evaluation {p : Aff c} (h : p.val.2 = 0) (d : Datum c) :
    -valueAt c p.val.1 d ^ 2 = rootAt c p.val.1 d * tailAt c p.val.1 d := by
  have a := eval_identity c p.val.1 d
  rwa [← p.property,h,zero_pow (by decide : (2:ℕ) ≠ 0),zero_sub] at a

theorem recover_slope_square (B : BranchPair c) (d : Datum c) :
    d.v.coeff 1 ^ 2 = ((rootAt c B.p.val.1 d - rootAt c B.q.val.1 d) *
      (tailAt c B.q.val.1 d - tailAt c B.p.val.1 d) -
      gap c B.p B.q * crossValue c B.p B.q d) * ((B.p.val.1 - B.q.val.1)^2)⁻¹ := by
  rw [← div_eq_mul_inv,eq_div_iff (pow_ne_zero 2 (sub_ne_zero.mpr B.ne))]
  calc
    _ = (valueAt c B.p.val.1 d - valueAt c B.q.val.1 d)^2 := by
      rw [valueAt,valueAt,decode_eval,decode_eval]
      ring
    _ = _ := by
      rw [crossValue,mul_div_cancel₀ _ (gap_ne c B.ne)]
      linear_combination -branch_evaluation c B.yp d - branch_evaluation c B.yq d

variable (h : ContainsFour c f B)
include h

theorem ContainsFour.slope :
    InImage c f (fun d => d.v.coeff 1 ^ 2) := by
  simp_rw [recover_slope_square c B]
  exact (((h.left.sub c f h.right).mul c f (h.difference c f _ _)).sub c f
    ((h.scalar _).mul c f h.mixed)).mul c f (h.scalar _)

theorem ContainsFour.constantTerm :
    InImage c f (fun d => (d.w c).coeff 0) := by
  obtain ⟨a,b⟩ := h.quadratic c f
  apply ((h.scalar (c.f.coeff 2)).sub c f (h.slope c f)).sub c f _ |>.change c f
  · intro d
    rw [coefficient_w,ite_eq_left rfl,sq]
  · exact (a.mul c f (h.upper c f 2 (by decide))).add c f
      (b.mul c f (h.upper c f 1 (by decide)))

theorem ContainsFour.intercept :
    InImage c f (fun d => d.v.coeff 0 ^ 2) := by
  apply ((h.scalar (c.f.eval 0)).sub c f
    ((h.quadratic c f).1.mul c f (h.constantTerm c f))).change c f
  intro d
  have a := eval_identity c 0 d
  simp only [valueAt,decode_eval,root_formula,tail_formula,mul_zero,add_zero,
    zero_pow (by decide : (2 : ℕ) ≠ 0),zero_pow (by decide : (3 : ℕ) ≠ 0)] at a
  linear_combination -a

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.recover_slope_square
