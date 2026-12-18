import DegreeResult

/-! Polynomial functions on the two affine charts of the cubic.
    Reducing modulo Y² − R(X) is faithful in the two remaining
    coefficients when R is generically nonzero. -/
namespace ThetaWitness.OrdinaryModel.Cubic
open Lean.Grind
noncomputable section
variable {k : Type} [Field k] {a b x y u v X Z U W t s : k}
variable {A B C D R S : k → k} {f g : k → k → k} {n m : Nat}

theorem Poly.sum (p : Poly A) (q : Poly B) : Poly (fun t => A t+B t) := by
  obtain ⟨_,_,_,u,v⟩ := p.align q
  exact (u.sum v).isPoly

theorem Poly.const (c : k) : Poly (fun _ => c) := (Top.constant c).isPoly

theorem Poly.power (p : Poly A) (n : Nat) : Poly (fun t => (A t)^n) := by
  obtain ⟨_,_,s⟩ := p
  exact (s.power n).isPoly

theorem Poly.exactTop (p : Poly A) :
    (∀ x, A x = 0) ∨ ∃ n a, Top n a A ∧ a ≠ 0 := by
  obtain ⟨n,a,q⟩ := p
  induction n generalizing a with
  | zero =>
    cases q
    by_cases e : a = 0
    · exact .inl (fun _ => e)
    exact .inr ⟨_,_,.constant _,e⟩
  | succ n ih =>
    by_cases e : a = 0
    · subst a
      obtain ⟨_,r⟩ := q.drop
      exact ih _ r
    exact .inr ⟨_,_,q,e⟩

inductive PlanePoly : (k → k → k) → Prop
  | const (c : k) : PlanePoly (fun _ _ => c)
  | left : PlanePoly (fun x _ => x)
  | right : PlanePoly (fun _ y => y)
  | sum {f g : k → k → k} : PlanePoly f → PlanePoly g → PlanePoly (fun x y => f x y+g x y)
  | times {f g : k → k → k} : PlanePoly f → PlanePoly g → PlanePoly (fun x y => f x y*g x y)

theorem PlanePoly.power (p : PlanePoly f) (n : Nat) : PlanePoly (fun x y => (f x y)^n) := by
  induction n with
  | zero => simp only [Semiring.pow_zero]; exact .const _
  | succ n ih => simp only [Semiring.pow_succ]; exact ih.times p

theorem PlanePoly.unary (p : Poly A) : PlanePoly (fun x _ => A x) := by
  obtain ⟨_,_,q⟩ := p
  induction q with
  | constant c => exact .const _
  | step _ d ih => exact (ih.times .left).sum (.const _)

theorem PlanePoly.reduce (r : Poly R) (p : PlanePoly f) :
    ∃ A B, Poly A ∧ Poly B ∧ ∀ x y, y*y = R x → f x y = A x+y*B x := by
  induction p with
  | const c => exact ⟨_,_,.const c,.const 0,by intros; grind⟩
  | left => exact ⟨_,_,Top.variableX.isPoly,.const 0,by intros; grind⟩
  | right => exact ⟨_,_,.const 0,.const 1,by intros; grind⟩
  | sum _ _ i j =>
    obtain ⟨_,_,l,m,h⟩ := i
    obtain ⟨_,_,u,v,g⟩ := j
    refine ⟨_,_,l.sum u,m.sum v,fun x y e => ?_⟩
    dsimp only
    rw [h x y e,g x y e]; grind
  | times _ _ i j =>
    obtain ⟨_,_,l,m,h⟩ := i
    obtain ⟨_,_,u,v,g⟩ := j
    refine ⟨_,_,(l.times u).sum ((r.times m).times v),(l.times v).sum (m.times u),fun x y e => ?_⟩
    dsimp only
    rw [h x y e,g x y e]; grind

def OnCurve (R : k → k) (P : k → k → Prop) : Prop :=
  Almost (fun x => ∀ y, y*y = R x → P x y)

theorem coefficientEq (H : Closed k) (two : (2:k) ≠ 0) (nz : Almost (fun x => R x ≠ 0))
    (p : Poly A) (q : Poly B) (l : Poly C) (r : Poly D)
    (eq : OnCurve R (fun x y => A x+y*B x = C x+y*D x)) :
    (∀ x, A x = C x) ∧ (∀ x, B x = D x) := by
  have both : Almost (fun x => A x = C x ∧ B x = D x) := by
    refine (Almost.and eq nz).mono fun x i => ?_
    obtain ⟨y,e⟩ := H.square (R x)
    have u := i.1 y e
    have v := i.1 (-y) (by grind)
    have ny : y ≠ 0 := by grind
    have z := (Field.of_mul_eq_zero
      (show 2*y*(B x-D x) = 0 by grind)).resolve_left (nzMul two ny)
    grind
  exact ⟨p.eq H l (both.mono fun _ i => i.1),q.eq H r (both.mono fun _ i => i.2)⟩

theorem PlanePoly.extend (H : Closed k) (two : (2:k) ≠ 0) (r : Poly R)
    (nz : Almost (fun x => R x ≠ 0)) (p : PlanePoly f) (q : PlanePoly g)
    (eq : OnCurve R (fun x y => f x y = g x y)) :
    ∀ x y, y*y = R x → f x y = g x y := by
  obtain ⟨A,B,l,m,h⟩ := p.reduce r
  obtain ⟨C,D,u,v,j⟩ := q.reduce r
  have e := coefficientEq H two nz l m u v (Almost.mono eq fun x i y f =>
    (h x y f).symm.trans ((i y f).trans (j x y f)))
  intro x y s
  rw [h x y s,j x y s,e.1,e.2]

#print axioms Poly.sum
#print axioms Poly.const
#print axioms Poly.power
#print axioms Poly.exactTop
#print axioms PlanePoly.power
#print axioms PlanePoly.unary
#print axioms PlanePoly.reduce
#print axioms coefficientEq
#print axioms PlanePoly.extend
end
end ThetaWitness.OrdinaryModel.Cubic
