import PicardInfinity

/-! Even pole weights of A(x) and odd weights of y B(x) cannot
    cancel. The conclusion records the leading term at (t,v)=(0,1). -/
namespace ThetaWitness.OrdinaryModel.Cubic
open Lean.Grind
noncomputable section
variable {k : Type} [Field k] {a b x y u v X Z U W t s : k}
variable {A B C D R S : k → k} {f g : k → k → k} {n m : Nat}

theorem Top.reverseSquare (p : Top n a A) :
    ∃ G, Poly G ∧ G 0 = a ∧ ∀ t s, t*s = 1 → G t = A (s*s)*t^(2*n) := by
  obtain ⟨u,⟨l,r⟩,q⟩ := p.homogeneous
  have z := q ((Top.constant 1).raise (m:=2) (by decide)) (Top.variableX.times Top.variableX)
  refine ⟨_,z.isPoly,?_,?_⟩
  · rw [Semiring.mul_zero,l,Semiring.one_pow,Semiring.mul_one]
  intro t s e
  rw [r 1 (t*t) (s*s) (by grind),FrobField.nested,
    show t^2 = t*t by rw [Semiring.pow_succ,Semiring.pow_one]]

def Peak (A B : k → k) : Prop :=
  ∃ n : Nat, ∃ G, PlanePoly G ∧ G 0 1 ≠ 0 ∧
    ∀ t s v, t*s = 1 → G t v = (A (s*s)+v*(s*s*s)*B (s*s))*t^(n+2)

theorem Top.reverseOdd (p : Top n a B) :
    ∃ G, PlanePoly G ∧ G 0 1 = a ∧ ∀ t s v, t*s = 1 →
      G t v = v*(s*s*s)*B (s*s)*t^(2*n+3) := by
  obtain ⟨g,r,l,w⟩ := p.reverseSquare
  refine ⟨_,PlanePoly.right.times (.unary r),by rw [l,Semiring.one_mul],?_⟩
  intro t s v e
  rw [w t s e,Semiring.pow_add,show t^3 = t*t*t by
    rw [Semiring.pow_succ,Semiring.pow_succ,Semiring.pow_one]]
  grind

theorem combinePeak {L M : k → k → k} (p : PlanePoly f) (q : PlanePoly g)
    (l : ∀ t s v, t*s = 1 → f t v = L s v*t^n)
    (r : ∀ t s v, t*s = 1 → g t v = M s v*t^m)
    (nz : f 0 1 ≠ 0) (lt : m < n) (pos : 2 ≤ n)
    (eq : ∀ s v, L s v+M s v = A (s*s)+v*(s*s*s)*B (s*s)) : Peak A B := by
  obtain ⟨d,e⟩ := Nat.exists_eq_add_of_le lt
  refine ⟨n-2,_,p.sum (q.times (PlanePoly.left.power (d+1))),?_,?_⟩
  · rw [Semiring.pow_succ,Semiring.mul_zero,Semiring.mul_zero,AddCommMonoid.add_zero]
    exact nz
  intro t s v h
  rw [l t s v h,r t s v h,← eq s v,show n-2+2=n by omega,
    show n=m+(d+1) by omega,Semiring.pow_add]
  grind

theorem poleAlternative (p : Poly A) (q : Poly B) :
    ((∃ c, ∀ t, A t = c) ∧ (∀ t, B t = 0)) ∨ Peak A B := by
  rcases q.exactTop with z|⟨m,b,q,bn⟩
  · rcases p.exactTop with v|⟨n,a,p,an⟩
    · exact .inl ⟨⟨_,v⟩,z⟩
    cases n with
    | zero => cases p; exact .inl ⟨⟨_,fun _ => rfl⟩,z⟩
    | succ n =>
      obtain ⟨g,h,l,r⟩ := p.reverseSquare
      refine .inr ⟨2*n,_,.unary h,by rw [l]; exact an,?_⟩
      intro t s v e
      rw [r t s e,z,Semiring.mul_zero,AddCommMonoid.add_zero,Nat.mul_succ]
  obtain ⟨g,h,l,r⟩ := q.reverseOdd
  right
  rcases p.exactTop with v|⟨n,a,p,an⟩
  · refine ⟨2*m+1,_,h,by rw [l]; exact bn,?_⟩
    intro t s w e
    rw [r t s w e,v,AddCommMonoid.zero_add]
  obtain ⟨u,i,j,s⟩ := p.reverseSquare
  have left (t x v : k) (e : t*x = 1) :
      (fun t (_ : k) => u t) t v = (fun x (_ : k) => A (x*x)) x v*t^(2*n) := s t x e
  by_cases lt : 2*n < 2*m+3
  · exact combinePeak (L:=fun x v => v*(x*x*x)*B (x*x)) (M:=fun x _ => A (x*x))
      h (.unary i) r left (by rw [l]; exact bn) lt (by omega) (by intros; grind)
  exact combinePeak (L:=fun x _ => A (x*x)) (M:=fun x v => v*(x*x*x)*B (x*x))
    (.unary i) h left r (by rw [j]; exact an) (by omega) (by omega) (fun _ _ => rfl)

#print axioms Top.reverseSquare
#print axioms Top.reverseOdd
#print axioms combinePeak
#print axioms poleAlternative
end
end ThetaWitness.OrdinaryModel.Cubic
