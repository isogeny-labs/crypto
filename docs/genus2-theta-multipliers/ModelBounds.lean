import ModelDivision

/-! Distinct roots give at most two points each. Reserve zero
    for the origin and separate the two ordinates over each root. -/
namespace ThetaWitness.OrdinaryModel.Cubic
open Lean.Grind
noncomputable section
variable {k : Type} [Field k] {a b x y u v X Z U W t s : k}

open Classical

def fibre (f : k → k) : Point a b → Prop
  | .origin => True
  | .aff x _ _ => f x = 0

def pick (a b x : k) := if e : ∃ t, t*t = poly a b x then e.choose else 0

theorem picked (e : y*y = poly a b x) : pick a b x * pick a b x = poly a b x := by
  have p : ∃ t, t*t = poly a b x := ⟨y,e⟩
  rw [pick,dite_eq_left p]
  exact p.choose_spec

def bit (a b x y : k) : Nat := if y = pick a b x then 0 else 1

theorem lowBit (a b x y : k) : bit a b x y < 2 := by
  unfold bit
  split <;> decide

theorem bitInject (p : y*y = poly a b x) (q : v*v = poly a b x)
    (eq : bit a b x y = bit a b x v) : y = v := by
  have i := signs p (picked p)
  have j := signs q (picked p)
  unfold bit at eq
  grind

variable {f : k → k} {n : Nat}

def index (i : {x // f x = 0} → Fin n) :
    (P : Point a b) → fibre f P → Fin (2*n+1)
  | .origin, _ => 0
  | .aff x y _, h =>
    ⟨2*(i ⟨x,h⟩).val+bit a b x y+1,by have := lowBit a b x y; omega⟩

theorem indexInject {i : {x // f x = 0} → Fin n} (inj : Function.Injective i)
    {P Q : Point a b} (p : fibre f P) (q : fibre f Q)
    (eq : index i P p = index i Q q) : P = Q := by
  have e := congrArg Fin.val eq
  cases P <;> cases Q <;> simp only [index,Fin.val_zero] at e
  · rfl
  · omega
  · omega
  case aff.aff x y l u v r =>
    have lx := lowBit a b x y
    have lu := lowBit a b u v
    have ix : i ⟨x,p⟩ = i ⟨u,q⟩ := Fin.ext (by omega)
    have xu := congrArg Subtype.val (inj ix)
    change x = u at xu
    subst u
    have yv := bitInject l r (by omega)
    subst v
    rfl

variable (h : CurveData a b)

theorem bound {r s' : Ratio k} {j : Int}
    (rep : Represents h (Ratio.join a b r s') j)
    (gap : Top n t (r.gap s')) (nz : t ≠ 0) :
    ∃ label : {P : Point a b // multiple h P j = .origin} → Fin (2*n+1),
      Function.Injective label := by
  obtain ⟨i,inj⟩ := gap.roots nz
  have inside (P : Point a b) (e : multiple h P j = .origin) : fibre (r.gap s') P := by
    cases P with
    | origin => exact True.intro
    | aff x y p =>
      have z := (rep x y p).zero.mpr e
      change r.gap s' x * r.gap s' x = 0 at z
      exact (Field.of_mul_eq_zero z).elim id id
  refine ⟨fun P => index i P.val (inside _ P.property),?_⟩
  intro P Q eq
  exact Subtype.ext (indexInject inj (inside _ P.property) (inside _ Q.property) eq)

theorem capThree (nz : (3:k) ≠ 0) :
    ∃ i : {P : Point a b // multiple h P 3 = .origin} → Fin 9, Function.Injective i :=
  bound h (threeRep h) ((Ratio.two a b).gapTop Ratio.initial) (by grind)

theorem capSeven (nz : (7:k) ≠ 0) :
    ∃ i : {P : Point a b // multiple h P 7 = .origin} → Fin 49, Function.Injective i :=
  bound h (sevenRep h) ((Ratio.four a b).gapTop (Ratio.three a b)) (by grind)

#print axioms picked
#print axioms lowBit
#print axioms bitInject
#print axioms indexInject
#print axioms bound
#print axioms capThree
#print axioms capSeven
end
end ThetaWitness.OrdinaryModel.Cubic
