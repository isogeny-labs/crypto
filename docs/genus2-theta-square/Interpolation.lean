import Mathlib.Tactic.IntervalCases
import ChartGenerators

/-! Interpolation identifies two local parameters in the quadratic chart. -/
noncomputable section
open Filter Polynomial ThetaSquare.Affine
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K)
variable {d : Datum c} {e t : Datum c → K} {x y : K}

theorem interpolation (n : x ≠ y)
    (ax : Expansion (datumRing c) d e t (rootAt c x))
    (ay : Expansion (datumRing c) d e t (rootAt c y))
    (vx : Expansion (datumRing c) d e t (valueAt c x))
    (vy : Expansion (datumRing c) d e t (valueAt c y)) :
    Parameters (datumRing c) d e t := by
  have fixed := Expansion.fixed (datumRing c) d e t
  have line : Expansion (datumRing c) d e t (fun z => z.a.coeff 1) := by
    apply (((ax.sub ay).sub (fixed (x^2-y^2))).scale (x-y)⁻¹).change
    intro z
    rw [root_formula,root_formula,← div_eq_mul_inv,eq_div_iff (sub_ne_zero.mpr n)]
    ring
  have base : Expansion (datumRing c) d e t (fun z => z.a.coeff 0) := by
    apply ((ax.sub (line.scale x)).sub (fixed (x^2))).change
    intro z
    rw [root_formula]
    ring
  have slope : Expansion (datumRing c) d e t (fun z => z.v.coeff 1) := by
    apply ((vx.sub vy).scale (x-y)⁻¹).change
    intro z
    rw [valueAt,valueAt,decode_eval,decode_eval,← div_eq_mul_inv,eq_div_iff (sub_ne_zero.mpr n)]
    ring
  have intercept : Expansion (datumRing c) d e t (fun z => z.v.coeff 0) := by
    apply (vx.sub (slope.scale x)).change
    intro z
    rw [valueAt,decode_eval,add_sub_cancel_right]
  have rest := expansion_w c (d := d) (e := e) (t := t)
    (by intro i hi; interval_cases i; exact base; exact line) slope
  apply generators_parameters
  intro i
  fin_cases i
  · exact base
  · exact line
  · exact intercept
  · exact slope
  · exact rest 0
  · exact rest 1
  · exact rest 2

variable {p q : Aff c}

theorem Presents.root {d : Datum c} {p q : Aff c} (h : Presents c d p q) :
    rootAt c p.val.1 d = 0 := by simp [rootAt,h.1,u,base]

theorem ordinary_parameters [CharZero K] (h : Presents c d p q)
    (a : SpanAt (datumRing c) d e t (rootAt c p.val.1)) (n : p.val.2 ≠ 0) :
    Expansion (datumRing c) d e t (rootAt c p.val.1) ∧
      Expansion (datumRing c) d e t (valueAt c p.val.1) := by
  have v := global (x := d) (value_mem c p.val.1)
  have b : valueAt c p.val.1 d = -p.val.2 := h.eval c
  refine ⟨⟨global (root_mem c _),a.change fun _ => by rw [h.root c,sub_zero]⟩,v,?_⟩
  refine SpanAt.cancel (fun z => valueAt c p.val.1 z + valueAt c p.val.1 d)
    (v.add (Affine.const _ _ _)) ?_ ?_
  · rw [b,← two_mul]
    exact mul_ne_zero two_ne_zero (neg_ne_zero.mpr n)
  · apply (a.scale (tail_reg c p.val.1 d).neg).change
    intro z
    rw [b]
    linear_combination -eval_identity c p.val.1 z - p.property

end ThetaSquare.Quintic
