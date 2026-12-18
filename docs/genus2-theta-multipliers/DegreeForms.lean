import DegreeTuple

/-! The degree parallelogram for maps presented by reduced abscissas.
    Both triples include their values over infinity via leading terms. -/
namespace ThetaWitness.OrdinaryModel.Cubic
open Lean.Grind
noncomputable section
variable {k : Type} [Field k] {a b x y u v X Z U W t s : k}

variable {n m i j : Nat} {A B C L M N D : k → k} {c : k}
variable {F G : Point a b → Point a b}

def triple (A B C : k → k) : Option Bool → k → k
  | none => A
  | some false => B
  | some true => C

theorem tripleReduced (p : Top n a A) (q : Top n b B) (r : Top n c C)
    (lead : a ≠ 0 ∨ b ≠ 0 ∨ c ≠ 0) (valid : ∀ t, A t ≠ 0 ∨ B t ≠ 0 ∨ C t ≠ 0) :
    Reduced n (triple A B C) := by
  constructor
  · rcases lead with e|e|e
    · exact ⟨none,_,p,e⟩
    · exact ⟨some false,_,q,e⟩
    · exact ⟨some true,_,r,e⟩
  · rintro (_|(_|_))
    · exact ⟨_,p⟩
    · exact ⟨_,q⟩
    · exact ⟨_,r⟩
  · intro t
    rcases valid t with e|e|e
    · exact ⟨none,e⟩
    · exact ⟨some false,e⟩
    · exact ⟨some true,e⟩

theorem compareTriple (H : Closed k) (p : Reduced n (triple A B C))
    (q : Reduced m (triple L M N))
    (eq : Almost (fun t => A t*M t = B t*L t ∧ A t*N t = C t*L t ∧ B t*N t = C t*M t)) :
    n = m := by
  apply p.unique H q
  rintro (_|(_|_)) (_|(_|_)) <;> apply eq.mono <;> intro t e <;> simp only [triple] <;> grind

structure Chart (F : Point a b → Point a b) (n : Nat) where
  num : k → k
  den : k → k
  x : k
  z : k
  left : Top n x num
  right : Top n z den
  lead : x ≠ 0 ∨ z ≠ 0
  valid : ∀ t, num t ≠ 0 ∨ den t ≠ 0
  agrees : Almost (fun t => ∀ y e, At (F (.aff t y e)) (num t) (den t))

theorem Top.null (n : Nat) : Top n (0:k) (fun _ => 0) := by
  cases n with
  | zero => exact Top.constant _
  | succ n => exact (Top.constant _).raise (by omega)

theorem Chart.reduced (p : Chart F n) : Reduced n (triple p.num p.den fun _ => 0) :=
  tripleReduced p.left p.right (Top.null _) (by have := p.lead; grind)
    (fun t => by have := p.valid t; grind)

theorem Chart.unique (H : Closed k) (p : Chart F n) (q : Chart F m) : n = m := by
  apply compareTriple H p.reduced q.reduced
  refine (p.agrees.and q.agrees).mono fun t e => ?_
  obtain ⟨y,s⟩ := H.square (poly a b t)
  exact ⟨(e.1 y s).crossEq (e.2 y s),by grind,by grind⟩

theorem Closed.liftAt (H : Closed k) (a b : k) (nz : X ≠ 0 ∨ Z ≠ 0) :
    ∃ P : Point a b, At P X Z := by
  by_cases zero : Z = 0
  · exact ⟨.origin,zero,nz.resolve_right (by grind)⟩
  obtain ⟨y,e⟩ := H.square (poly a b (Z⁻¹*X))
  exact ⟨.aff _ y e,zero,by have := Field.mul_inv_cancel zero; grind⟩

theorem productValid (p : X ≠ 0 ∨ Z ≠ 0) (q : U ≠ 0 ∨ W ≠ 0) :
    X*U ≠ 0 ∨ X*W+Z*U ≠ 0 ∨ Z*W ≠ 0 := by
  by_cases l : X = 0
  · have z := p.resolve_left (by grind)
    rcases q with u|w
    · exact .inr (.inl (by rw [l,Semiring.zero_mul,AddCommMonoid.zero_add]; exact nzMul z u))
    exact .inr (.inr (nzMul z w))
  by_cases r : U = 0
  · have w := q.resolve_left (by grind)
    exact .inr (.inl (by rw [r,Semiring.mul_zero,AddCommMonoid.add_zero]; exact nzMul l w))
  exact .inl (nzMul l r)

theorem Chart.product (p : Chart F n) (q : Chart G m) :
    Reduced (n+m) (triple (fun t => p.num t*q.num t)
      (fun t => p.num t*q.den t+p.den t*q.num t) (fun t => p.den t*q.den t)) :=
  tripleReduced (p.left.times q.left) ((p.left.times q.right).sum (p.right.times q.left))
    (p.right.times q.right) (productValid p.lead q.lead)
    (fun t => productValid (p.valid t) (q.valid t))

variable (H : Closed k) (h : CurveData a b)
include H h

theorem formsValid (p : X ≠ 0 ∨ Z ≠ 0) (q : U ≠ 0 ∨ W ≠ 0) :
    outer a b X Z U W ≠ 0 ∨ middle a b X Z U W ≠ 0 ∨ jd X Z U W ≠ 0 := by
  obtain ⟨P,l⟩ := H.liftAt a b p
  obtain ⟨Q,r⟩ := H.liftAt a b q
  exact (symmetric h l r).valid

theorem Chart.forms (p : Chart F n) (q : Chart G m) :
    Reduced (n+m+(n+m)) (triple
      (fun t => outer a b (p.num t) (p.den t) (q.num t) (q.den t))
      (fun t => middle a b (p.num t) (p.den t) (q.num t) (q.den t))
      (fun t => jd (p.num t) (p.den t) (q.num t) (q.den t))) := by
  have xu := p.left.times q.left
  have zw := p.right.times q.right
  have xw := p.left.times q.right
  have uz := (q.left.times p.right).adjust (Nat.add_comm m n) rfl
  have l := xu.sub (zw.scale a)
  have r := xu.sum (zw.scale a)
  have s := xw.sum uz
  have d := xw.sub uz
  exact tripleReduced ((l.times l).sub ((zw.scale (4*b)).times s))
    (((r.scale 2).times s).sum ((zw.scale (4*b)).times zw)) (d.times d)
    (formsValid H h p.lead q.lead) (fun t => formsValid H h (p.valid t) (q.valid t))

theorem Chart.parallelogram (p : Chart F n) (q : Chart G m)
    (l : Chart (fun P => plus h (F P) (G P)) i)
    (r : Chart (fun P => plus h (F P) (opp (G P))) j) :
    i+j = 2*n+2*m := by
  rw [show 2*n+2*m = n+m+(n+m) by omega]
  symm
  apply compareTriple H (p.forms H h q) (l.product r)
  refine ((p.agrees.and q.agrees).and (l.agrees.and r.agrees)).mono fun t e => ?_
  obtain ⟨y,s⟩ := H.square (poly a b t)
  exact (symmetric h (e.1.1 y s) (e.1.2 y s)).compare (e.2.1 y s) (e.2.2 y s)

#print axioms tripleReduced
#print axioms compareTriple
#print axioms Top.null
#print axioms Chart.reduced
#print axioms Chart.unique
#print axioms Closed.liftAt
#print axioms productValid
#print axioms Chart.product
#print axioms formsValid
#print axioms Chart.forms
#print axioms Chart.parallelogram
end
end ThetaWitness.OrdinaryModel.Cubic
