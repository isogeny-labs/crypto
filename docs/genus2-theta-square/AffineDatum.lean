import Crossing
import Mathlib.Tactic.FinCases

/-! Seven coordinates with polynomial equations, including the residual cubic. -/
noncomputable section
open Polynomial
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K)

abbrev Seven (K : Type) := Fin 7 → K

def encode (d : Datum c) : Seven K :=
  ![d.a.coeff 0,d.a.coeff 1,d.v.coeff 0,d.v.coeff 1,
    (d.w c).coeff 0,(d.w c).coeff 1,(d.w c).coeff 2]

def quad (z : Seven K) : K[X] := C (z 0) + C (z 1) * X + X^2
def lin (z : Seven K) : K[X] := C (z 2) + C (z 3) * X
def cube (z : Seven K) : K[X] :=
  C (z 4) + C (z 5) * X + C (z 6) * X^2 + C c.f.leadingCoeff * X^3

theorem decode_quad (d : Datum c) : quad (encode c d) = d.a := by
  have h := d.monic.coeff_natDegree
  rw [d.two] at h
  have e := d.a.as_sum_range_C_mul_X_pow' (n := 3) (by rw [d.two]; decide)
  simpa [Finset.sum_range_succ,h,quad,encode] using e.symm

theorem decode_lin (d : Datum c) : lin (encode c d) = d.v := by
  have e := d.v.as_sum_range_C_mul_X_pow' (n := 2) (by have := d.small; omega)
  simpa [Finset.sum_range_succ,lin,encode] using e.symm

theorem decode_cube (d : Datum c) : cube c (encode c d) = d.w c := by
  obtain ⟨n,h⟩ := d.cubic c
  rw [leadingCoeff,n] at h
  have e := (d.w c).as_sum_range_C_mul_X_pow' (n := 4) (by rw [n]; decide)
  simpa [Finset.sum_range_succ,h,cube,encode] using e.symm

theorem encode_inj : Function.Injective (encode c) := by
  intro d e h
  apply Datum.ext
  · rw [← decode_quad c d,← decode_quad c e,h]
  · rw [← decode_lin c d,← decode_lin c e,h]

theorem linear_bound (x y : K) : (C x + C y * X).natDegree ≤ 1 :=
  (natDegree_add_le _ _).trans (max_le (by simp)
    ((natDegree_C_mul_le y X).trans (by simp)))

theorem quad_info (z : Seven K) : (quad z).Monic ∧ (quad z).natDegree = 2 := by
  have lt : (C (z 0) + C (z 1)*X).natDegree < (X^2 : K[X]).natDegree := by
    rw [natDegree_X_pow]
    exact lt_of_le_of_lt (linear_bound _ _) (by decide)
  constructor
  · unfold quad
    apply Monic.add_of_right (monic_X_pow 2)
    exact degree_le_natDegree.trans_lt (by rw [degree_X_pow]; rw [natDegree_X_pow] at lt; exact_mod_cast lt)
  · exact (natDegree_add_eq_right_of_natDegree_lt lt).trans (natDegree_X_pow 2)

theorem reencode (z : Seven K) (d : Datum c)
    (a : d.a = quad z) (v : d.v = lin z) (w : d.w c = cube c z) : encode c d = z := by
  funext i
  fin_cases i <;> norm_num [encode,a,v,w,quad,cube,lin,coeff_add,coeff_C_mul,
    coeff_C,coeff_X,coeff_X_pow]

theorem affine_equations (z : Seven K) :
    z ∈ Set.range (encode c) ↔ quad z * cube c z + lin z ^ 2 = c.f := by
  constructor
  · rintro ⟨d,rfl⟩
    rw [decode_cube,decode_quad,decode_lin,← Datum.factor,sub_add_cancel]
  · intro h
    have div : quad z ∣ lin z ^ 2 - c.f := ⟨-cube c z,by linear_combination h⟩
    let d : Datum c := ⟨quad z,lin z,(quad_info z).1,(quad_info z).2,linear_bound _ _,div⟩
    refine ⟨d,reencode c z d rfl rfl ?_⟩
    apply mul_left_cancel₀ d.monic.ne_zero
    rw [← d.factor]
    change c.f - lin z ^ 2 = quad z * cube c z
    rw [← h,add_sub_cancel_right]

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.affine_equations
