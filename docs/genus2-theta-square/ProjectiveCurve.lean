import Vertical
import Mathlib.Algebra.Polynomial.Eval.Degree
import Mathlib.Tactic.FieldSimp

noncomputable section
open Polynomial
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K)

/-- Four homogeneous quadrics in the coordinates [1,X,X²,X³,Y]. -/
def quadrics (a b d e h : K) : Prop :=
  a*d = b^2 ∧ a*e = b*d ∧ b*e = d^2 ∧
  h^2 = c.f.coeff 0*a^2 + c.f.coeff 1*a*b + c.f.coeff 2*a*d +
    c.f.coeff 3*a*e + c.f.coeff 4*b*e + c.f.coeff 5*d*e

theorem finiteChart (s x y : K) (hs : s ≠ 0) :
    quadrics c s (s*x) (s*x^2) (s*x^3) (s*y) ↔ y^2 = c.f.eval x := by
  have t : (s*y)^2 = s^2*y^2 := mul_pow _ _ _
  unfold quadrics
  rw [and_iff_right (by ring),and_iff_right (by ring),and_iff_right (by ring),t]
  have e : c.f.eval x = c.f.coeff 0 + c.f.coeff 1*x + c.f.coeff 2*x^2 +
      c.f.coeff 3*x^3 + c.f.coeff 4*x^4 + c.f.coeff 5*x^5 := by
    rw [eval_eq_sum_range,c.quintic]
    norm_num [Finset.sum_range_succ]
  conv_rhs => rw [← mul_right_inj' (pow_ne_zero 2 hs),e]
  apply iff_of_eq
  apply congrArg (s^2*y^2 = ·)
  ring

/-- Nonzero solutions are exactly the finite chart and one point at infinity,
allowing an arbitrary nonzero scale. This statement is about field points. -/
theorem projectivePoints (a b d e h : K)
    (nz : a ≠ 0 ∨ b ≠ 0 ∨ d ≠ 0 ∨ e ≠ 0 ∨ h ≠ 0) :
    quadrics c a b d e h ↔
      (a = 0 ∧ b = 0 ∧ d = 0 ∧ e ≠ 0 ∧ h = 0) ∨
      (a ≠ 0 ∧ ∃ p : Aff c, b = a*p.val.1 ∧ d = a*p.val.1^2 ∧
        e = a*p.val.1^3 ∧ h = a*p.val.2) := by
  constructor
  · intro q
    by_cases ha : a = 0
    · subst a
      have hb : b = 0 := by simpa using q.1.symm
      subst b
      have hd : d = 0 := by simpa using q.2.2.1.symm
      subst d
      have hh : h = 0 := by simpa using q.2.2.2
      subst h
      exact Or.inl ⟨rfl,rfl,rfl,by simpa using nz,rfl⟩
    · have hb : b = a*(b/a) := by field_simp
      have hd : d = a*(b/a)^2 := by field_simp; simpa [mul_comm] using q.1
      have he : e = a*(b/a)^3 := by
        field_simp
        linear_combination a*q.2.1 + b*q.1
      have hh : h = a*(h/a) := by field_simp
      have t : (h/a)^2 = c.f.eval (b/a) := by
        apply (finiteChart c a _ _ ha).mp
        rw [← hb,← hd,← he,← hh]
        exact q
      exact Or.inr ⟨ha,⟨(b/a,h/a),t⟩,hb,hd,he,hh⟩
  · rintro (⟨rfl,rfl,rfl,_,rfl⟩|⟨ha,p,rfl,rfl,rfl,rfl⟩)
    · simp [quadrics]
    · exact (finiteChart c a _ _ ha).mpr p.property

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.projectivePoints
