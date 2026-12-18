import PicardAffine

/-! The chart at infinity. Use x = s², y = v s³ and st = 1.
    Then v² = 1 + a t⁴ + b t⁶ and the chart coordinates solve
    v w = t, v z = t³. No choice of square-root branch is made. -/
namespace ThetaWitness.OrdinaryModel.Cubic
open Lean.Grind
noncomputable section
variable {k : Type} [Field k] {a b x y u v X Z U W t s : k}
variable {A B C D R S : k → k} {f g : k → k → k} {n m : Nat}

/-- On the Y ≠ 0 chart of [X:Y:Z], w = X/Y and z = Z/Y.
    Require w f to be a quotient regular at [0:1:0]. -/
def SimpleAtOrigin (a b : k) (f : k → k → k) : Prop :=
  ∃ P Q, PlanePoly P ∧ PlanePoly Q ∧ Q 0 0 ≠ 0 ∧
    OnCurve (poly a b) (fun x y => ∀ w z, y*w = x → y*z = 1 → w*f x y*Q w z = P w z)

def branch (a b t : k) := 1+a*(t*t*t*t)+b*(t*t*t*t*t*t)

theorem branchZero (a b : k) : branch a b 0 = 1 := by unfold branch; grind

theorem branchPoly (a b : k) : Poly (branch a b) := by
  have X := Top.variableX.isPoly (k:=k)
  have four := ((X.times X).times X).times X
  exact ((Poly.const 1).sum ((Poly.const a).times four)).sum
    ((Poly.const b).times ((four.times X).times X))

theorem branchLive (a b : k) : Almost (fun t => branch a b t ≠ 0) := by
  obtain ⟨_,_,g⟩ := branchPoly a b
  rcases g.either with z|nz
  · exact (Field.zero_ne_one (α:=k) ((z 0).symm.trans (branchZero a b))).elim
  exact nz

theorem branchPoint (h : t*s = 1) (e : v*v = branch a b t) :
    (v*(s*s*s))*(v*(s*s*s)) = poly a b (s*s) := by
  unfold branch at e
  unfold poly
  calc
    _ = (v*v)*(s*s*s)*(s*s*s) := by grind
    _ = _ := by rw [e]; grind

theorem Almost.squarePull {P : k → Prop} (p : Almost P) :
    Almost (fun t => ∀ s, t*s = 1 → P (s*s)) := by
  obtain ⟨l,h⟩ := p
  have away : Almost (fun t => ∀ s : k, t*s = 1 → s*s ∉ l) := by
    clear h
    induction l with
    | nil => exact .all (by simp)
    | cons x l ih =>
      have ok : Almost (fun t => x*(t*t) ≠ 1) := by
        obtain ⟨_,_,q⟩ := ((Poly.const x).times (Top.variableX.isPoly.times
          Top.variableX.isPoly)).sub (Poly.const 1)
        rcases q.either with z|nz
        · have := z 0; exact (Field.zero_ne_one (α:=k) (by grind)).elim
        exact nz.mono fun t e => by grind
      refine (ih.and ok).mono fun t i s e u => ?_
      rcases List.mem_cons.mp u with rfl|v
      · exact i.2 (by grind)
      exact i.1 s e v
  exact away.mono fun t i s e => h _ (i s e)

theorem PlanePoly.atInfinity (p : PlanePoly f) :
    ∃ n : Nat, ∃ g, PlanePoly g ∧ g 0 1 = f 0 0 ∧
      ∀ t v w z, v*w = t → v*z = t*t*t → g t v = v^n*f w z := by
  induction p with
  | const c =>
    exact ⟨0,_,.const c,rfl,fun _ v _ _ _ _ => by rw [Semiring.pow_zero,Semiring.one_mul]⟩
  | left => exact ⟨1,_,.left,rfl,fun _ _ _ _ l _ => by rw [Semiring.pow_one]; exact l.symm⟩
  | right =>
    exact ⟨1,_,(PlanePoly.left.times .left).times .left,by grind,
      fun _ _ _ _ _ r => by rw [Semiring.pow_one]; exact r.symm⟩
  | sum _ _ ih jh =>
    obtain ⟨n,g,p,u,l⟩ := ih
    obtain ⟨m,h,q,v,r⟩ := jh
    refine ⟨n+m,_,(p.times (.power .right m)).sum (q.times (.power .right n)),?_,?_⟩
    · dsimp only; rw [u,v,Semiring.one_pow,Semiring.one_pow]; grind
    intro t y w z i j
    dsimp only
    rw [l t y w z i j,r t y w z i j,Semiring.pow_add]; grind
  | times _ _ ih jh =>
    obtain ⟨n,g,p,u,l⟩ := ih
    obtain ⟨m,h,q,v,r⟩ := jh
    refine ⟨n+m,_,p.times q,by dsimp only; rw [u,v],?_⟩
    intro t y w z i j
    dsimp only
    rw [l t y w z i j,r t y w z i j,Semiring.pow_add]; grind

#print axioms branchZero
#print axioms branchPoly
#print axioms branchLive
#print axioms branchPoint
#print axioms Almost.squarePull
#print axioms PlanePoly.atInfinity
end
end ThetaWitness.OrdinaryModel.Cubic
