import DegreeSpan

/-! The degree laws on the actual coordinate action. Chart choices
    disappear by uniqueness. No scalar identity is an input. -/
namespace ThetaWitness.OrdinaryModel.Cubic
open Lean.Grind
noncomputable section
variable {k : Type} [Field k] {a b x y u v X Z U W t s : k}

variable {F G : Point a b → Point a b} (H : Closed k) (h : CurveData a b)

theorem Chart.constantZero : Nonempty (Chart (fun _ : Point a b => .origin) 0) := by
  have nz := Ne.symm (Field.zero_ne_one (α:=k))
  exact ⟨⟨_,_,_,_,Top.constant 1,Top.constant 0,.inl nz,fun _ => .inl nz,
    .all fun _ _ _ => ⟨rfl,nz⟩⟩⟩

theorem Chart.identity : Nonempty (Chart (fun P : Point a b => P) 1) := by
  have nz := Ne.symm (Field.zero_ne_one (α:=k))
  exact ⟨⟨_,_,_,_,Top.variableX,(Top.constant 1).pad,.inl nz,fun _ => .inr nz,
    .all fun _ _ _ => ⟨nz,(Semiring.mul_one _).symm⟩⟩⟩

def Powers (F : Point a b → Point a b) (n : Nat) : Prop :=
  ∀ {x y} (e : y*y = poly a b x), ∃ g, F (.aff x y e) = .aff (x^n) (y^n) g

theorem Powers.chart {n : Nat} (p : Powers F n) (pos : 0 < n) : Nonempty (Chart F n) := by
  have nz := Ne.symm (Field.zero_ne_one (α:=k))
  refine ⟨⟨_,_,_,_,Top.powerX n,(Top.constant 1).raise pos,.inl nz,fun _ => .inr nz,
    .all fun x y e => ?_⟩⟩
  obtain ⟨g,l⟩ := p e
  rw [l]
  exact ⟨nz,(Semiring.mul_one _).symm⟩

theorem Powers.square {n : Nat} (p : Powers F n) :
    Powers (fun P => F (F P)) (n*n) := by
  intro x y e
  obtain ⟨g,l⟩ := p e
  dsimp only
  rw [l,FrobField.nested x,FrobField.nested y]
  exact p g

theorem Powers.regular {n m : Nat} (p : Powers F n) (odd : n = 2*m+1) : RegularMap F := by
  subst n
  refine .inr ⟨_,_,(Top.powerX (2*m+1)).isPoly.fraction,((cubicTop a b).power m).isPoly.fraction,
    .all fun x y e => ?_⟩
  obtain ⟨g,l⟩ := p e
  have eq : y*(poly a b x)^m = y^(2*m+1) := by
    rw [← e,Semiring.pow_succ,FrobField.nested,show y^2 = y*y by
      rw [Semiring.pow_succ,Semiring.pow_succ,Semiring.pow_zero,Semiring.one_mul]]
    grind
  dsimp only
  rw [eq]
  exact ⟨g,l⟩

include H in
theorem RegularMap.natural (f : RegularMap F) (n : Nat) :
    RegularMap (fun P => times h (F P) n) := by
  induction n with
  | zero => exact .origin
  | succ n ih => exact f.add h H ih

include H in
theorem RegularMap.integer (f : RegularMap F) (n : Int) :
    RegularMap (fun P => multiple h (F P) n) := by
  cases n with
  | ofNat n => exact f.natural H h n
  | negSucc n => exact f.neg.natural H h (n+1)

include H in
theorem RegularMap.span (p : Powers F size) (v : Span) :
    letI := group h
    RegularMap (run F v) := by
  have l := p.regular (m:=1342520551660953504) (by decide)
  have r := Powers.regular (n:=size*size) (m:=size*size/2) (F:=fun P => F (F P)) (Powers.square p) (by decide)
  exact ((RegularMap.ident.integer H h v.i).add h H (l.integer H h v.f)).add h H (r.integer H h v.s)

include H in
theorem Chart.fullProduct {n m : Nat} (p : Chart F n) (q : Chart G m)
    (add : ∀ P Q, G (plus h P Q) = plus h (G P) (G Q))
    (fix : F .origin = .origin) : Nonempty (Chart (fun P => F (G P)) (m*n)) := by
  by_cases pos : 0 < m
  · exact p.compose H q pos
  have z : m = 0 := by omega
  subst m
  have eq : (fun P => F (G P)) = fun _ => .origin := by
    funext P; rw [q.zero H h add,fix]
  rw [eq,Nat.zero_mul]
  exact Chart.constantZero

theorem mapOrigin {E : Type} [IntModule E] {f : E → E} (e : ∀ x y, f (x+y) = f x+f y) :
    f 0 = 0 := by
  have g := e 0 0
  rw [AddCommMonoid.add_zero] at g
  grind

include H in
theorem allShifts (power : Powers F size) :
    letI := group h
    ∀ f : Auto F, ∀ n, f.Shift n := by
  letI := group h
  intro f n
  have existsChart (v : Span) := (RegularMap.span H h power v).chart H
  let d (v : Span) := (existsChart v).choose
  let c (v : Span) : Chart (run F v) (d v) := Classical.choice (existsChart v).choose_spec
  apply runShift f (fun v => (d v : Int)) _ _ _ _ _ _ n
  · intro u v
    have l := c (u+v)
    have r := c (u-v)
    rw [show run F (u+v) = (fun x => plus h (run F u x) (run F v x)) from
      funext (runAdd F u v)] at l
    rw [show run F (u-v) = (fun x => plus h (run F u x) (opp (run F v x))) from
      funext (runSub F u v)] at r
    have := (c u).parallelogram H h (c v) l r
    dsimp only
    omega
  · intro v; omega
  · intro v e
    have z : d v = 0 := by omega
    have l := c v
    rw [z] at l
    exact l.zero H h (runLinear f v)
  · intro u v w eq
    have l := c w
    rw [show run F w = (fun P => run F u (run F v P)) from funext eq] at l
    obtain ⟨r⟩ := (c u).fullProduct H h (c v) (runLinear f v) (mapOrigin (runLinear f u))
    rw [l.unique H r,Int.natCast_mul]
  · have l := c unit
    rw [show run F unit = (fun P => P) from funext (runUnit F)] at l
    obtain ⟨r⟩ := Chart.identity (a:=a) (b:=b)
    rw [l.unique H r]; rfl
  · have l := c first
    rw [show run F first = F from funext (runFirst F)] at l
    obtain ⟨r⟩ := power.chart (by decide)
    rw [l.unique H r]; decide

#print axioms Chart.constantZero
#print axioms Chart.identity
#print axioms Powers.chart
#print axioms Powers.square
#print axioms Powers.regular
#print axioms RegularMap.natural
#print axioms RegularMap.integer
#print axioms RegularMap.span
#print axioms Chart.fullProduct
#print axioms mapOrigin
#print axioms allShifts
end
end ThetaWitness.OrdinaryModel.Cubic
