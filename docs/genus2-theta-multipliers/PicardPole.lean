import PicardPeak

/-! Only constants have at most one simple pole at the origin.
    Equality is equality of rational functions on a cofinite open. -/
namespace ThetaWitness.OrdinaryModel.Cubic
open Lean.Grind
noncomputable section
variable {k : Type} [Field k] {a b x y u v X Z U W t s : k}
variable {A B C D R S : k → k} {f g : k → k → k} {n m : Nat}

theorem scaleSimple (t v w F P Q : k) (n i j : Nat) (e : v*w = t)
    (q : w*F*Q = P) :
    F*t^(n+2)*(v^j*Q)*v^i = (v^i*P)*v^j*v*t^(n+1) := by
  rw [Semiring.pow_succ t (n+1)]
  calc
    _ = v^i*(w*F*Q)*v^j*v*t^(n+1) := by grind
    _ = _ := by rw [q]

theorem SimpleAtOrigin.noPeak (H : Closed k) (h : CurveData a b)
    (r : SimpleAtOrigin a b f)
    (eq : OnCurve (poly a b) (fun x y => f x y = A x+y*B x)) : ¬ Peak A B := by
  rintro ⟨n,G,g,nz,peak⟩
  obtain ⟨P,Q,p,q,live,l⟩ := r
  obtain ⟨i,U,u,_,m⟩ := p.atInfinity
  obtain ⟨j,V,d,c,s⟩ := q.atInfinity
  have lhs := (g.times d).times (PlanePoly.right.power i)
  have rhs := ((u.times (PlanePoly.right.power j)).times PlanePoly.right).times
    (PlanePoly.left.power (n+1))
  have form : OnCurve (branch a b) (fun t v =>
      G t v*V t v*v^i = U t v*v^j*v*t^(n+1)) := by
    have openSet := (Almost.and eq l).squarePull
    refine Almost.mono ((openSet.and (.away 0)).and (branchLive a b)) fun t e v bq => ?_
    have inv := Field.mul_inv_cancel e.1.2
    have pt := branchPoint inv bq
    have vn : v ≠ 0 := by grind
    obtain ⟨w,ew⟩ := solve vn t
    obtain ⟨z,ez⟩ := solve vn (t*t*t)
    have good := e.1.1 t⁻¹ inv
    have fg := good.1 _ pt
    have fr := good.2 _ pt w z (by grind) (by grind)
    dsimp only at fg ⊢
    rw [peak t t⁻¹ v inv,s t v w z ew ez,m t v w z ew ez,← fg]
    exact scaleSimple _ _ _ _ _ _ _ _ _ ew fr
  have l0 : (1:k)*1 = branch a b 0 := by rw [branchZero,Semiring.one_mul]
  have e := PlanePoly.extend H h.two (branchPoly a b) (branchLive a b) lhs rhs form 0 1 l0
  rw [c,Semiring.one_pow,Semiring.one_pow,Semiring.pow_succ,Semiring.mul_zero,
    Semiring.mul_zero,Semiring.mul_one] at e
  exact nzMul nz live e

theorem noSimplePole (H : Closed k) (h : CurveData a b) (r : RegularAffine a b f)
    (s : SimpleAtOrigin a b f) :
    ∃ c, OnCurve (poly a b) (fun x y => f x y = c) := by
  obtain ⟨A,B,p,q,eq⟩ := r.polynomial H h
  obtain ⟨⟨c,m⟩,n⟩ := (poleAlternative p q).resolve_right (s.noPeak H h eq)
  refine ⟨c,Almost.mono eq fun x i y e => ?_⟩
  have := i y e
  have := m x
  have := n x
  grind

theorem originCriterion (H : Closed k) (h : CurveData a b) (r : RegularAffine a b f) :
    SimpleAtOrigin a b f ↔ ∃ c, OnCurve (poly a b) (fun x y => f x y = c) := by
  refine ⟨noSimplePole H h r,?_⟩
  rintro ⟨c,eq⟩
  refine ⟨_,_,PlanePoly.left.times (.const c),.const 1,Ne.symm Field.zero_ne_one,
    Almost.mono eq fun x i y e w z _ _ => ?_⟩
  have := i y e
  grind

/-- The value of a local quotient on the finite chart. -/
def LocalValue (a b : k) (f : k → k → k) (x y u : k) : Prop :=
  ∃ P Q, PlanePoly P ∧ PlanePoly Q ∧ Q x y ≠ 0 ∧ P x y = u*Q x y ∧
    OnCurve (poly a b) (fun t v => f t v*Q t v = P t v)

theorem LocalValue.constant (H : Closed k) (h : CurveData a b) (e : y*y = poly a b x)
    (l : LocalValue a b f x y u)
    (q : OnCurve (poly a b) (fun t v => f t v = s)) : u = s := by
  obtain ⟨P,Q,p,r,nz,j,m⟩ := l
  have eq := PlanePoly.extend H h.two (cubicTop a b).isPoly
    ((cubicTop a b).nonzero (Ne.symm Field.zero_ne_one)) p ((PlanePoly.const s).times r)
    (Almost.mono (Almost.and m q) fun t i v w => by
      have := i.1 v w
      have := i.2 v w
      grind) x y e
  have := (Field.of_mul_eq_zero (show (u-s)*Q x y = 0 by grind)).resolve_right nz
  grind

theorem noPointZero (H : Closed k) (h : CurveData a b) (e : y*y = poly a b x)
    (r : RegularAffine a b f) (p : SimpleAtOrigin a b f)
    (nz : OnCurve (poly a b) (fun t v => f t v ≠ 0)) : ¬ LocalValue a b f x y 0 := by
  intro l
  obtain ⟨c,q⟩ := noSimplePole H h r p
  have z := l.constant H h e q
  obtain ⟨t,i,j⟩ := H.witness (Almost.and nz q)
  obtain ⟨v,w⟩ := H.square (poly a b t)
  exact i v w ((j v w).trans z.symm)

#print axioms scaleSimple
#print axioms SimpleAtOrigin.noPeak
#print axioms noSimplePole
#print axioms originCriterion
#print axioms LocalValue.constant
#print axioms noPointZero
end
end ThetaWitness.OrdinaryModel.Cubic
