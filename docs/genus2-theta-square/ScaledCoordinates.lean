import Projection

/-! Integrality of polynomial coordinates after clearing a power of the discriminant. -/
noncomputable section
open Polynomial ThetaSquare.Affine
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K)

def Bounded (f : Datum c → K) : Prop := ∃ n : ℕ, IsIntegral (planeRing c) (disc c ^ n * f)

theorem bounded_of_integral {f : Datum c → K} (h : IsIntegral (planeRing c) f) :
    Bounded c f := ⟨0,by rwa [pow_zero,one_mul]⟩

theorem bounded_constant (a : K) : Bounded c (fun _ => a) :=
  bounded_of_integral c (integral_constant c a)

variable {f g : Datum c → K}

theorem Bounded.add (h : Bounded c f) (e : Bounded c g) : Bounded c (fun d => f d + g d) := by
  obtain ⟨n,p⟩ := h
  obtain ⟨m,q⟩ := e
  have hd := integral_plane c (disc_mem c)
  refine ⟨n+m,?_⟩
  change IsIntegral _ (disc c ^ (n+m) * (f+g))
  rw [mul_add,pow_add,mul_comm (disc c ^ n),mul_assoc,mul_comm (disc c ^ m) (disc c ^ n),
    mul_assoc]
  exact ((hd.pow _).mul p).add ((hd.pow _).mul q)

theorem Bounded.mul (h : Bounded c f) (e : Bounded c g) : Bounded c (fun d => f d * g d) := by
  obtain ⟨n,p⟩ := h
  obtain ⟨m,q⟩ := e
  refine ⟨n+m,?_⟩
  change IsIntegral _ (disc c ^ (n+m) * (f*g))
  rw [pow_add,mul_mul_mul_comm]
  exact p.mul q

theorem Bounded.sub (h : Bounded c f) (e : Bounded c g) : Bounded c (fun d => f d - g d) := by
  obtain ⟨n,q⟩ := e
  have ne : Bounded c (-g) := ⟨n,by rw [mul_neg]; exact q.neg⟩
  simpa only [sub_eq_add_neg,Pi.neg_apply] using h.add c ne

theorem decode_eval (d : Datum c) (t : K) :
    d.v.eval t = d.v.coeff 0 + d.v.coeff 1 * t := by
  have h := congrArg (Polynomial.eval t) (decode_lin c d).symm
  simp only [lin,eval_add,eval_mul,eval_C,eval_X] at h
  exact h

theorem integral_linear [CharZero K] [IsAlgClosed K] :
    Bounded c (fun d => d.v.coeff 0) ∧ Bounded c (fun d => d.v.coeff 1) := by
  let p := fun d => (find_pair c d).choose
  let q := fun d => (find_pair c d).choose_spec.choose
  have h (d) : Presents c d (p d) (q d) := (find_pair c d).choose_spec.choose_spec
  have : Nonempty (Datum c) := ⟨readChart c 0⟩
  have i := integral_point c p (fun d => by simp [(h d).1,u,base])
  have j := integral_point c q (fun d => by simp [(h d).1,u,base])
  have n : IsIntegral (planeRing c) (disc c * (fun d => d.v.coeff 1)) := by
    convert (j.2.sub i.2).mul (i.1.sub j.1) using 1
    funext d
    simp only [Pi.mul_apply,Pi.sub_apply,(h d).disc c]
    have a := (h d).eval c
    have b := ((h d).swap c).eval c
    rw [decode_eval] at a b
    linear_combination ((p d).val.1 - (q d).val.1) * (a - b)
  refine ⟨⟨1,?_⟩,⟨1,by rwa [pow_one]⟩⟩
  rw [pow_one]
  convert ((integral_plane c (disc_mem c)).mul i.2.neg).sub (n.mul i.1) using 1
  funext d
  simp only [Pi.mul_apply,Pi.sub_apply,Pi.neg_apply]
  have a := (h d).eval c
  rw [decode_eval] at a
  linear_combination disc c d * a

end ThetaSquare.Quintic
