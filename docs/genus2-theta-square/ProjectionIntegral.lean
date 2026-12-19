import ScaledCoordinates

noncomputable section
open Polynomial ThetaSquare.Affine
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K)

theorem top_two (d : Datum c) (n : ℕ) : (d.a * d.w c).coeff (n+2) =
    d.a.coeff 0 * (d.w c).coeff (n+2) + d.a.coeff 1 * (d.w c).coeff (n+1) +
      (d.w c).coeff n := by
  have e : d.a = C (d.a.coeff 0) + C (d.a.coeff 1) * X + X^2 := (decode_quad c d).symm
  conv_lhs => rw [e,add_mul,add_mul,mul_assoc,pow_two,mul_assoc]
  rw [coeff_add,coeff_add,coeff_C_mul,coeff_C_mul,coeff_X_mul,coeff_X_mul,coeff_X_mul]

theorem top_v (d : Datum c) (n : ℕ) :
    (d.v^2).coeff (n+2) = if n = 0 then d.v.coeff 1 * d.v.coeff 1 else 0 := by
  by_cases ne : n = 0
  · subst n
    have e : d.v = C (d.v.coeff 0) + C (d.v.coeff 1) * X := (decode_lin c d).symm
    conv_lhs => rw [e,pow_two,mul_add,add_mul,add_mul]
    simp [coeff_add,mul_assoc,coeff_C_mul,coeff_mul_C,coeff_C,coeff_X_mul,coeff_mul_X]
  · rw [ite_eq_right ne]
    exact coeff_eq_zero_of_natDegree_lt (by rw [natDegree_pow]; have := d.small; omega)

theorem coefficient_w (d : Datum c) (n : ℕ) : (d.w c).coeff n =
    (c.f.coeff (n+2) - (if n = 0 then d.v.coeff 1 * d.v.coeff 1 else 0)) -
    (d.a.coeff 0 * (d.w c).coeff (n+2) + d.a.coeff 1 * (d.w c).coeff (n+1)) := by
  rw [← top_v,← coeff_sub,d.factor,top_two,add_sub_cancel_left]

variable [CharZero K] [IsAlgClosed K]

theorem bounded_w (n : ℕ) : Bounded c (fun d => (d.w c).coeff n) := by
  by_cases hn : n ≥ 3
  · by_cases he : n = 3
    · subst n
      have e : (fun d : Datum c => (d.w c).coeff 3) = fun _ => c.f.leadingCoeff := by
        funext d
        rw [← (d.cubic c).1]
        exact (d.cubic c).2
      rw [e]
      exact bounded_constant _ _
    · have e : (fun d : Datum c => (d.w c).coeff n) = fun _ => 0 := by
        funext d
        exact coeff_eq_zero_of_natDegree_lt (by rw [(d.cubic c).1]; omega)
      rw [e]
      exact bounded_constant _ _
  have hv : Bounded c (fun d => if n = 0 then d.v.coeff 1 * d.v.coeff 1 else 0) := by
    by_cases e : n = 0
    · simp only [e,ite_true]
      exact (integral_linear c).2.mul c (integral_linear c).2
    · simp only [e,ite_false]
      exact bounded_constant _ _
  have a := bounded_of_integral c (integral_plane c (horizontal_mem c 0 (by decide)))
  have b := bounded_of_integral c (integral_plane c (horizontal_mem c 1 (by decide)))
  simp_rw [coefficient_w c _ n]
  exact ((bounded_constant c _).sub c hv).sub c
    ((a.mul c (bounded_w (n+2))).add c (b.mul c (bounded_w (n+1))))
termination_by 3-n

theorem bounded_all {f : Datum c → K} (h : f ∈ datumRing c) : Bounded c f := by
  induction h using Algebra.adjoin_induction with
  | mem u e =>
    obtain ⟨i,rfl⟩ := e
    fin_cases i
    · exact bounded_of_integral c (integral_plane c (horizontal_mem c 0 (by decide)))
    · exact bounded_of_integral c (integral_plane c (horizontal_mem c 1 (by decide)))
    · exact (integral_linear c).1
    · exact (integral_linear c).2
    · exact bounded_w c 0
    · exact bounded_w c 1
    · exact bounded_w c 2
  | algebraMap k => exact bounded_constant c k
  | add _ _ _ _ a b => exact a.add c b
  | mul _ _ _ _ a b => exact a.mul c b

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.bounded_all
