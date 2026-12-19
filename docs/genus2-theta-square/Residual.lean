import ChartClasses

/-! The residual cubic of a chart point and division at a finite center. -/
noncomputable section
open Polynomial
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K)

theorem lead_ne : c.f.leadingCoeff ≠ 0 :=
  leadingCoeff_ne_zero.mpr (by intro h; have e := c.quintic; simp [h] at e)

theorem quintic_sub (p : K[X]) (small : p.natDegree ≤ 2) :
    (c.f - p^2).natDegree = 5 ∧ (c.f - p^2).leadingCoeff = c.f.leadingCoeff := by
  have lt : (p^2).natDegree < c.f.natDegree := by rw [natDegree_pow,c.quintic]; omega
  refine ⟨(natDegree_sub_eq_left_of_natDegree_lt lt).trans c.quintic,
    leadingCoeff_sub_of_degree_lt ?_⟩
  exact (degree_le_natDegree.trans_lt (by
    rw [degree_eq_natDegree (leadingCoeff_ne_zero.mp (lead_ne c))]
    exact_mod_cast lt))

def Datum.w (d : Datum c) : K[X] :=
  (show d.a ∣ c.f - d.v^2 from (neg_sub (d.v^2) c.f ▸ dvd_neg.mpr d.dvd)).choose

theorem Datum.factor (d : Datum c) : c.f - d.v^2 = d.a * d.w c :=
  (show d.a ∣ c.f - d.v^2 from (neg_sub (d.v^2) c.f ▸ dvd_neg.mpr d.dvd)).choose_spec

theorem Datum.cubic (d : Datum c) :
    (d.w c).natDegree = 3 ∧ (d.w c).leadingCoeff = c.f.leadingCoeff := by
  obtain ⟨n,l⟩ := quintic_sub c d.v (d.small.trans (by decide))
  rw [Datum.factor] at n l
  rw [leadingCoeff_mul,d.monic.leadingCoeff,one_mul] at l
  have hn : d.w c ≠ 0 := leadingCoeff_ne_zero.mp (l.symm ▸ lead_ne c)
  rw [natDegree_mul d.monic.ne_zero hn,d.two] at n
  exact ⟨by omega,l⟩

theorem diff_small {a b : K[X]} (ha : a.Monic) (hb : b.Monic)
    (x : a.natDegree = 2) (y : b.natDegree = 2) : (a-b).natDegree ≤ 1 := by
  by_cases h : a = b
  · simp [h]
  have hd : a.degree = b.degree := by
    rw [degree_eq_natDegree ha.ne_zero,degree_eq_natDegree hb.ne_zero,x,y]
  have r := degree_sub_lt_left hd ha.ne_zero (ha.leadingCoeff.trans hb.leadingCoeff.symm)
  rw [← natDegree_lt_natDegree_iff (sub_ne_zero.mpr h),x] at r
  omega

theorem remove_linear (p : K[X]) (n : p.natDegree = 3)
    (l : p.leadingCoeff = c.f.leadingCoeff) (t : K) (z : p.eval t = 0) :
    ∃ a : K[X], a.Monic ∧ a.natDegree = 2 ∧
      p = C c.f.leadingCoeff * (X - C t) * a := by
  obtain ⟨q,e⟩ := dvd_iff_isRoot.mpr (show p.IsRoot t from z)
  rw [e,leadingCoeff_mul,(monic_X_sub_C _).leadingCoeff,one_mul] at l
  have ne := lead_ne c
  have nq : q ≠ 0 := leadingCoeff_ne_zero.mp (l.symm ▸ ne)
  rw [e,natDegree_mul (X_sub_C_ne_zero _) nq,natDegree_X_sub_C] at n
  refine ⟨C c.f.leadingCoeff⁻¹ * q,?_,?_,?_⟩
  · rw [Monic,leadingCoeff_mul,leadingCoeff_C,l,inv_mul_cancel₀ ne]
  · rw [natDegree_C_mul (inv_ne_zero ne)]
    omega
  · rw [e,mul_mul_mul_comm (C _) (_ - _) (C _) q,← C_mul,mul_inv_cancel₀ ne,map_one,one_mul]

end ThetaSquare.Quintic
