import Residual

/-! The two usable denominators for translation by a finite point. -/
noncomputable section
open Polynomial
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K)

def Usable (d : Datum c) (p : Aff c) : Prop :=
  d.a.eval p.val.1 ≠ 0 ∨ d.v.eval p.val.1 ≠ p.val.2

def Slope (d : Datum c) (p : Aff c) (k : K) : Prop :=
  d.v.eval p.val.1 + k * d.a.eval p.val.1 = -p.val.2 ∧
  k * (d.v.eval p.val.1 - p.val.2) = (d.w c).eval p.val.1

theorem at_aff (d : Datum c) (p : Aff c) :
    (-p.val.2 - d.v.eval p.val.1) * (d.v.eval p.val.1 - p.val.2) =
      d.a.eval p.val.1 * (d.w c).eval p.val.1 := by
  rw [← eval_mul,← Datum.factor,eval_sub,eval_pow,← p.property]
  ring

theorem slope_left (d : Datum c) (p : Aff c) (h : d.a.eval p.val.1 ≠ 0) :
    Slope c d p ((-p.val.2 - d.v.eval p.val.1) / d.a.eval p.val.1) := by
  constructor
  · rw [div_mul_cancel₀ _ h,add_sub_cancel]
  · rw [div_mul_eq_mul_div,at_aff,mul_div_cancel_left₀ _ h]

theorem slope_right (d : Datum c) (p : Aff c) (h : d.v.eval p.val.1 ≠ p.val.2) :
    Slope c d p ((d.w c).eval p.val.1 / (d.v.eval p.val.1 - p.val.2)) := by
  constructor
  · rw [div_mul_eq_mul_div,mul_comm,← at_aff,mul_div_cancel_right₀ _ (sub_ne_zero.mpr h),
      add_sub_cancel]
  · rw [div_mul_cancel₀ _ (sub_ne_zero.mpr h)]

theorem slope_exists (d : Datum c) (p : Aff c) (h : Usable c d p) :
    ∃ k, Slope c d p k :=
  h.elim (fun e => ⟨_,slope_left c d p e⟩) (fun e => ⟨_,slope_right c d p e⟩)

theorem slope_unique {d : Datum c} {p : Aff c} (h : Usable c d p) {k l : K}
    (a : Slope c d p k) (b : Slope c d p l) : k = l := by
  rcases h with h|h
  · exact mul_right_cancel₀ h (add_left_cancel (a.1.trans b.1.symm))
  · exact mul_right_cancel₀ (sub_ne_zero.mpr h) (a.2.trans b.2.symm)

theorem collision {d : Datum c} {p r : Aff c} (e : d.v.eval p.val.1 = -p.val.2) :
    (r.val.1 = p.val.1 ∧ d.v.eval r.val.1 = r.val.2) ↔ conjugate c p = r := by
  constructor
  · rintro ⟨t,w⟩
    exact Subtype.ext (Prod.ext t.symm (e.symm.trans (t ▸ w)))
  · rintro rfl
    exact ⟨rfl,e⟩

variable [CharZero K] [IsAlgClosed K]

theorem usable_iff (d : Datum c) (p : Aff c) :
    Usable c d p ↔ Outside c (datumClass c d + abel c (some p)) := by
  obtain ⟨q,r,h⟩ := find_pair c d
  have out := outside_datum c d
  rw [Presents.value c h] at out ⊢
  rw [pairSum,out_add c _ _ _ out,ne_eq,ne_eq,← collision c (Presents.eval c h),
    ← collision c (Presents.eval c (Presents.swap c h))]
  simp only [Usable,h.1,u,base,eval_mul,eval_sub,eval_X,eval_C,ne_eq,mul_eq_zero,sub_eq_zero]
  tauto

end ThetaSquare.Quintic
